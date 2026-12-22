//! `guardian-console`: the teacher's window.

#![forbid(unsafe_code)]
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::path::PathBuf;
use std::process::ExitCode;

use clap::Parser;
use guardian_console::VERSION;
use guardian_console::backend::{Action, Backend, RealBackend};
use guardian_console::instance::{InstanceError, InstanceLock};
use guardian_console::settings::{self, ConsoleSettings, Mode};
use guardian_console::ui::ConsoleApp;

/// Guardian Console: rooms, profiles and computers of a Guardian server.
#[derive(Debug, Parser)]
#[command(name = "guardian-console", version = VERSION)]
struct Args {
    /// Settings file (development and tests).
    #[arg(long)]
    settings: Option<PathBuf>,
}

fn dialog(text: &str) {
    rfd::MessageDialog::new()
        .set_title("Guardian Console")
        .set_description(text)
        .set_level(rfd::MessageLevel::Error)
        .show();
}

/// The renderer to try first and the fallback. `GUARDIAN_RENDERER=gl|wgpu` picks the first one; by default
/// OpenGL on Linux (wgpu on Vulkan garbled the window on a laptop with an NVIDIA GPU under NVK) and wgpu
/// elsewhere (on Windows it can fall back to WARP on a PC without a GPU driver, where OpenGL does not start).
fn renderers() -> (eframe::Renderer, eframe::Renderer) {
    let gl_first = match std::env::var("GUARDIAN_RENDERER") {
        Ok(v) if v.eq_ignore_ascii_case("gl") => true,
        Ok(v) if v.eq_ignore_ascii_case("wgpu") => false,
        _ => cfg!(target_os = "linux"),
    };
    if gl_first {
        (eframe::Renderer::Glow, eframe::Renderer::Wgpu)
    } else {
        (eframe::Renderer::Wgpu, eframe::Renderer::Glow)
    }
}

/// wgpu options that ask for the integrated GPU. egui-wgpu asks for the discrete one by default; a
/// console has no use for it, and on laptops with a discrete GPU its driver can lose the device
/// (seen: NVIDIA MX150 + NVK, `VK_ERROR_DEVICE_LOST` and a garbled window). `WGPU_POWER_PREF`
/// (`low`/`high`/`none`) still overrides.
fn wgpu_options() -> eframe::egui_wgpu::WgpuConfiguration {
    let mut options = eframe::egui_wgpu::WgpuConfiguration::default();
    if let eframe::egui_wgpu::WgpuSetup::CreateNew(setup) = &mut options.wgpu_setup {
        setup.power_preference = eframe::wgpu::PowerPreference::from_env()
            .unwrap_or(eframe::wgpu::PowerPreference::LowPower);
    }
    options
}

fn native_options(renderer: eframe::Renderer) -> eframe::NativeOptions {
    let mut viewport = egui::ViewportBuilder::default()
        .with_title("Guardian Console")
        // The Wayland app id / X11 class: matches StartupWMClass in
        // packaging/console-linux/guardian-console.desktop.
        .with_app_id("guardian-console")
        .with_inner_size([1100.0, 720.0])
        .with_min_inner_size([800.0, 520.0]);
    if let Ok(icon) =
        eframe::icon_data::from_png_bytes(include_bytes!("../assets/guardian-mark.png"))
    {
        viewport = viewport.with_icon(icon);
    }
    eframe::NativeOptions {
        viewport,
        renderer,
        wgpu_options: wgpu_options(),
        ..Default::default()
    }
}

fn run(
    renderer: eframe::Renderer,
    settings_path: PathBuf,
    settings: ConsoleSettings,
) -> Result<(), eframe::Error> {
    eframe::run_native(
        "Guardian Console",
        native_options(renderer),
        Box::new(move |cc| {
            let ctx = cc.egui_ctx.clone();
            let backend =
                RealBackend::start(settings_path, Box::new(move || ctx.request_repaint()));
            match &settings.mode {
                Some(Mode::Embedded { port }) => backend.send(Action::StartEmbedded {
                    data_dir: None,
                    port: *port,
                }),
                Some(Mode::Remote {
                    server,
                    cert_sha256,
                }) => backend.send(Action::Connect {
                    server: server.clone(),
                    cert_sha256: cert_sha256.clone(),
                }),
                None => {}
            }
            Ok(Box::new(ConsoleApp::new(backend, settings)))
        }),
    )
}

fn main() -> ExitCode {
    let args = Args::parse();
    let settings_path = args.settings.unwrap_or_else(settings::settings_path);
    let lock_dir = settings_path
        .parent()
        .map(PathBuf::from)
        .unwrap_or_else(|| PathBuf::from("."));
    let _lock = match InstanceLock::acquire(&lock_dir) {
        Ok(l) => l,
        Err(InstanceError::AlreadyRunning) => {
            rfd::MessageDialog::new()
                .set_title("Guardian Console")
                .set_description("Guardian Console is already running.")
                .set_level(rfd::MessageLevel::Info)
                .show();
            return ExitCode::SUCCESS;
        }
        Err(e) => {
            dialog(&format!("Guardian Console cannot start: {e}"));
            return ExitCode::FAILURE;
        }
    };
    let log = settings::log_path();
    guardian_applog::init_logging(&log);
    guardian_applog::log_panics();
    tracing::info!("guardian-console {VERSION} starting");
    let settings = match ConsoleSettings::load(&settings_path) {
        Ok(s) => s,
        Err(e) => {
            tracing::warn!("{e}; starting with empty settings");
            ConsoleSettings::default()
        }
    };
    let (first, second) = renderers();
    let result = match run(first, settings_path.clone(), settings.clone()) {
        Err(e) => {
            tracing::warn!("the {first} renderer failed ({e}); trying {second}");
            run(second, settings_path, settings)
        }
        ok => ok,
    };
    match result {
        Ok(()) => {
            tracing::info!("guardian-console closed");
            ExitCode::SUCCESS
        }
        Err(e) => {
            tracing::error!("cannot open the window: {e}");
            dialog(&format!(
                "Guardian Console cannot open its window: {e}\n\nLog: {}",
                log.display()
            ));
            ExitCode::FAILURE
        }
    }
}
