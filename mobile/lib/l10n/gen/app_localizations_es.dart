// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Guardian';

  @override
  String get periodHour => 'Última hora';

  @override
  String get periodToday => 'Hoy';

  @override
  String get periodWeek => 'Últimos 7 días';

  @override
  String get periodAll => 'Todo lo guardado';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get agoNever => 'nunca';

  @override
  String get agoJustNow => 'ahora mismo';

  @override
  String agoMinutes(int n) {
    return 'hace $n min';
  }

  @override
  String agoHours(int n) {
    return 'hace $n h';
  }

  @override
  String agoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'hace $n días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int n) {
    return '$n min';
  }

  @override
  String durationHours(int n) {
    return '$n h';
  }

  @override
  String durationDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n días', one: '1 día');
    return '$_temp0';
  }

  @override
  String get appNameEmpty => 'Escriba el nombre de un programa, p. ej. chrome.exe';

  @override
  String atLeastChars(int n) {
    return 'Al menos $n caracteres';
  }

  @override
  String atMostChars(int n) {
    return 'Como máximo $n caracteres';
  }

  @override
  String get appNameChars => 'Solo letras, dígitos, espacio, «.», «_» y «-»';

  @override
  String get loginRules => '3–32 caracteres: minúsculas, dígitos, «.», «_», «-»';

  @override
  String get resultShuttingDown => 'Apagándose';

  @override
  String get resultSent => 'Enviado…';

  @override
  String get resultOffline => 'Sin conexión, omitido';

  @override
  String get resultTooOld => 'Agente demasiado antiguo: actualícelo';

  @override
  String get resultFailed => 'Error';

  @override
  String resultFailedWith(String detail) {
    return 'Error: $detail';
  }

  @override
  String get resultUnknown => 'Desconocido';

  @override
  String get resultUploaded => 'Subido';

  @override
  String get resultUploading => 'Subiendo…';

  @override
  String get resultNobody => 'Nadie ha iniciado sesión';

  @override
  String get resultNothingNew => 'Nada nuevo que subir';

  @override
  String resultFilesUploaded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n archivos subidos',
      one: '1 archivo subido',
    );
    return '$_temp0';
  }

  @override
  String get resultOpened => 'Abierto';

  @override
  String get resultOpening => 'Abriendo…';

  @override
  String get linkEmpty => 'Escriba un enlace';

  @override
  String get linkScheme => 'El enlace debe empezar por http:// o https://';

  @override
  String get linkTooLong => 'El enlace es demasiado largo';

  @override
  String get linkInvalid => 'El enlace no es una dirección web válida';

  @override
  String get errPinMismatch =>
      'El certificado del servidor no coincide con la huella guardada. Si se reinstaló el servidor, conéctese de nuevo para confiar en su nuevo certificado.';

  @override
  String get errSessionEnded => 'Su sesión ha terminado. Inicie sesión de nuevo.';

  @override
  String get errNotAllowed => 'No tiene permiso para hacer eso.';

  @override
  String get errRefused => 'El servidor rechazó la solicitud.';

  @override
  String get errTooMany => 'Demasiados intentos. Espere un minuto y vuelva a intentarlo.';

  @override
  String get errTimeout => 'El servidor tardó demasiado en responder.';

  @override
  String get errCertUntrusted => 'El certificado del servidor no es de confianza.';

  @override
  String get errUnreachable =>
      'No se puede contactar con el servidor. Compruebe la dirección y que el teléfono esté en la red de la escuela.';

  @override
  String errCode(String code) {
    return 'Error $code';
  }

  @override
  String get errNotGuardian =>
      'La dirección respondió, pero no con la conexión segura de Guardian.';

  @override
  String get errClosed => 'El servidor cerró la conexión.';

  @override
  String get none => 'Ninguno';

  @override
  String get notInRoom => 'Sin aula';

  @override
  String profileNumber(String id) {
    return 'Perfil #$id';
  }

  @override
  String roomNumber(String id) {
    return 'Aula #$id';
  }

  @override
  String computerNumber(String id) {
    return 'Ordenador #$id';
  }

  @override
  String programCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n programas',
      one: '1 programa',
    );
    return '$_temp0';
  }

  @override
  String get modeFree => 'Ejecuta cualquier programa';

  @override
  String get modeBlacklist => 'Bloquea los programas de la lista';

  @override
  String get modeWhitelist => 'Permite solo los programas de la lista';

  @override
  String get modeBlacklistShort => 'Lista bloqueada';

  @override
  String get modeWhitelistShort => 'Lista permitida';

  @override
  String get online => 'Conectado';

  @override
  String get neverConnected => 'Nunca se ha conectado';

  @override
  String offlineSince(String ago) {
    return 'Sin conexión · $ago';
  }

  @override
  String reconnecting(int n) {
    return 'Reconectando… (intento $n). Se muestra el último estado.';
  }

  @override
  String connecting(int n) {
    return 'Conectando… (intento $n)';
  }

  @override
  String get retry => 'Reintentar';

  @override
  String get no => 'No';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get copyServerAddress => 'Copiar la dirección del servidor';

  @override
  String get copyCertificate => 'Copiar la huella del certificado';

  @override
  String get navRooms => 'Aulas';

  @override
  String get navStopped => 'Cerrados';

  @override
  String get stoppedPrograms => 'Programas cerrados';

  @override
  String get navComputers => 'Ordenadores';

  @override
  String get navMore => 'Más';

  @override
  String get connectTagline => 'Los programas de los ordenadores de la clase, desde su teléfono';

  @override
  String get connectHttpsOnly => 'Guardian siempre usa https://';

  @override
  String get connectAddressHint =>
      'Escriba la dirección del servidor, p. ej. 192.168.1.10 o https://server:8443';

  @override
  String get connectPinFormat => 'La huella son 64 dígitos hexadecimales (SHA-256).';

  @override
  String connectOtherCert(String pin) {
    return 'El servidor respondió con otro certificado:\n$pin';
  }

  @override
  String get trustTitle => '¿Confiar en este servidor?';

  @override
  String trustOwnCert(String url) {
    return '$url usa su propio certificado. Su huella es:';
  }

  @override
  String get trustCompare =>
      'Compárela con «Certificate SHA-256» en la consola de Guardian (Settings o Connection info…). El teléfono la recuerda y después rechaza cualquier otro certificado.';

  @override
  String get trust => 'Confiar';

  @override
  String get connectTitle => 'Conectar al servidor de la escuela';

  @override
  String get serverAddress => 'Dirección del servidor';

  @override
  String get serverAddressExample => '192.168.1.10 o https://server:8443';

  @override
  String get serverPortDefault => 'Puerto 8443 si no se indica otro';

  @override
  String get havePin => 'Tengo la huella del certificado';

  @override
  String get pinOptional => 'Certificate SHA-256 (opcional)';

  @override
  String get pinOptionalHelp => 'Déjelo vacío para verla y confirmarla al conectar';

  @override
  String get continueButton => 'Continuar';

  @override
  String get typeLogin => 'Escriba su usuario.';

  @override
  String get typePassword => 'Escriba su contraseña.';

  @override
  String get typeBootstrapCode => 'Escriba el código del registro del servidor.';

  @override
  String get passwordsDiffer => 'Las contraseñas no coinciden.';

  @override
  String get bootstrapCodeWrong => 'El código es incorrecto o ya se usó.';

  @override
  String get wrongLogin => 'Usuario o contraseña incorrectos.';

  @override
  String get certTrustedByPhone => 'Certificado de confianza para el teléfono';

  @override
  String fingerprintShort(String start) {
    return 'Huella $start…';
  }

  @override
  String get change => 'Cambiar';

  @override
  String get createAdmin => 'Crear el administrador';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get createAdminHelp =>
      'Solo en un servidor nuevo: el código de un solo uso está en su registro.';

  @override
  String get bootstrapCode => 'Código de arranque';

  @override
  String get login => 'Usuario';

  @override
  String get password => 'Contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get passwordAgain => 'Repita la contraseña';

  @override
  String get createAndSignIn => 'Crear e iniciar sesión';

  @override
  String get haveAccount => 'Ya tengo una cuenta';

  @override
  String get newServer => '¿Servidor nuevo? Cree el administrador';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languagePhone => 'Idioma del teléfono';

  @override
  String get addComputers => 'Añadir ordenadores';

  @override
  String get enrollIntro =>
      'Cree un código y ejecute el comando en cada ordenador de alumno: descarga el agente de GitHub y lo instala.';

  @override
  String get room => 'Aula';

  @override
  String get noRoom => 'Sin aula';

  @override
  String get wholeRoom => 'Toda el aula';

  @override
  String get oneComputer => 'Un ordenador';

  @override
  String codeForRoom(int n, String duration) {
    return 'Hasta $n ordenadores, válido $duration.';
  }

  @override
  String codeForOne(String duration) {
    return 'Un ordenador, válido $duration.';
  }

  @override
  String get createCode => 'Crear código';

  @override
  String get createAnotherCode => 'Crear otro código';

  @override
  String get code => 'Código';

  @override
  String codeSummary(String room, int uses, String until) {
    String _temp0 = intl.Intl.pluralLogic(
      uses,
      locale: localeName,
      other: 'hasta $uses ordenadores',
      one: 'un ordenador',
    );
    return '$room · $_temp0 · hasta $until';
  }

  @override
  String get windowsFolder => 'Windows (carpeta agent-windows)';

  @override
  String get linuxFolder => 'Linux (carpeta agent-linux)';

  @override
  String get certSha256 => 'Certificate SHA-256';

  @override
  String get newRoom => 'Aula nueva';

  @override
  String get noRoomsYet => 'Aún no hay aulas';

  @override
  String get noRoomsAdmin => 'Cree un aula y añada sus ordenadores con un código de aula.';

  @override
  String get noRoomsTeacher => 'Pida a un administrador que le asigne un aula.';

  @override
  String get keptOff => 'Mantener apagados';

  @override
  String get noComputers => 'Sin ordenadores';

  @override
  String onlineOf(int online, int total) {
    return '$online de $total conectados';
  }

  @override
  String get switchProfile => 'Cambiar';

  @override
  String get unassignedHelp =>
      'Siguen el perfil predeterminado de la escuela o su propia excepción.';

  @override
  String profileFor(String room) {
    return 'Perfil para $room';
  }

  @override
  String get freeTitle => '¿Dejar que ejecuten cualquier cosa?';

  @override
  String freeMessage(int n, String room) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Los $n ordenadores de $room ejecutarán cualquier programa. ¿Continuar?',
      one: 'El ordenador de $room ejecutará cualquier programa. ¿Continuar?',
    );
    return '$_temp0';
  }

  @override
  String switchTo(String profile) {
    return 'Cambiar a $profile';
  }

  @override
  String get name => 'Nombre';

  @override
  String get create => 'Crear';

  @override
  String roomCreated(String name) {
    return 'Aula $name creada';
  }

  @override
  String get typeName => 'Escriba un nombre';

  @override
  String get renameRoom => 'Cambiar nombre del aula';

  @override
  String get renamed => 'Nombre cambiado';

  @override
  String deleteNamed(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get deleteRoomMessage =>
      'Sus ordenadores siguen funcionando, sin aula: siguen el perfil predeterminado de la escuela hasta que los ponga en otra aula.';

  @override
  String get delete => 'Eliminar';

  @override
  String deletedNamed(String name) {
    return '$name eliminado';
  }

  @override
  String get rename => 'Cambiar nombre';

  @override
  String get deleteRoom => 'Eliminar aula';

  @override
  String get roomGone => 'Esta aula ya no existe';

  @override
  String get keptOffBanner =>
      'Mantener apagados: un ordenador encendido aquí se apaga en cuanto llega al servidor.';

  @override
  String get letThemStart => 'Dejar que arranquen';

  @override
  String get activeProfile => 'Perfil activo';

  @override
  String get openLink => 'Abrir enlace';

  @override
  String get collectWorks => 'Recoger trabajos';

  @override
  String get shutDownAll => 'Apagar todos';

  @override
  String get noComputersHere => 'Aún no hay ordenadores aquí';

  @override
  String get noComputersHereHelp =>
      'Los ordenadores se unen con un código de aula de «Añadir ordenadores».';

  @override
  String profileException(String profile) {
    return '$profile (excepción)';
  }

  @override
  String get allRooms => 'Todas las aulas';

  @override
  String get computer => 'Ordenador';

  @override
  String get allComputers => 'Todos los ordenadores';

  @override
  String get period => 'Periodo';

  @override
  String get unknownUser => 'usuario desconocido';

  @override
  String closedTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'cerrado $n veces',
      one: 'cerrado una vez',
    );
    return '$_temp0';
  }

  @override
  String inWhitelistOf(String computer) {
    return 'En la lista blanca de $computer';
  }

  @override
  String allowOn(String computer) {
    return 'Permitir en $computer';
  }

  @override
  String get allowOnHelp =>
      'Lo añade a la lista blanca local de este ordenador. Solo sirve mientras use un perfil que permite los programas de la lista.';

  @override
  String inProfile(String profile) {
    return 'En el perfil $profile';
  }

  @override
  String allowInProfile(String profile) {
    return 'Permitir en el perfil $profile';
  }

  @override
  String get stoppedByBlacklist =>
      'Se cerró porque está en la lista bloqueada. Quítelo del perfil para permitirlo.';

  @override
  String get profileRunsAnything => 'Este perfil ejecuta cualquier cosa.';

  @override
  String onlyComputer(String computer) {
    return 'Solo $computer';
  }

  @override
  String profileUse(String profile) {
    return 'Lo recibe cada ordenador que usa $profile.';
  }

  @override
  String profileUseNow(String profile, String rooms) {
    return 'Lo recibe cada ordenador que usa $profile (ahora: $rooms).';
  }

  @override
  String badWhitelistName(String program) {
    return '«$program» no es un nombre válido para una lista blanca.';
  }

  @override
  String whitelistNotReported(String computer) {
    return '$computer aún no ha informado de su lista blanca (agente antiguo o nunca conectado), así que no se puede cambiar con seguridad.';
  }

  @override
  String alreadyInWhitelist(String program, String computer) {
    return '$program ya está en la lista blanca de $computer';
  }

  @override
  String allowedOn(String program, String computer) {
    return '$program permitido en $computer';
  }

  @override
  String allowedOnLater(String program, String computer) {
    return '$program permitido en $computer; se aplica cuando el ordenador se conecte';
  }

  @override
  String get profileGone => 'El perfil ya no existe.';

  @override
  String badProfileName(String program) {
    return '«$program» no es un nombre válido para un perfil.';
  }

  @override
  String profileNotWhitelist(String profile) {
    return '$profile ya no permite solo los programas de la lista.';
  }

  @override
  String alreadyInProfile(String program, String profile) {
    return '$program ya está en $profile';
  }

  @override
  String allowedIn(String program, String profile) {
    return '$program permitido en $profile';
  }

  @override
  String stoppedOn(String computer) {
    return 'Cerrados en $computer';
  }

  @override
  String stoppedIn(String room) {
    return 'Cerrados · $room';
  }

  @override
  String get refresh => 'Actualizar';

  @override
  String get loadFailed => 'No se pudo cargar la lista';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get nothingStopped => 'No se cerró nada';

  @override
  String nothingStoppedIn(String period) {
    return '$period: aquí no se cerró ningún programa.';
  }

  @override
  String newestRowsOnly(int n) {
    return 'Solo se muestran las $n filas más recientes.';
  }

  @override
  String get allowedMark => 'permitido';

  @override
  String get startsClosedHelp =>
      'Inicios cerrados (los cierres con menos de 3 s de diferencia cuentan como uno)';

  @override
  String get searchComputers => 'Buscar por nombre o dirección';

  @override
  String get clear => 'Borrar';

  @override
  String onlineCount(int online, int total) {
    return 'Conectados ($online/$total)';
  }

  @override
  String get noComputersYet => 'Aún no hay ordenadores';

  @override
  String get noComputersYetHelp =>
      'Instale el agente en un ordenador de alumno con un código de «Añadir ordenadores».';

  @override
  String get noComputerMatches => 'Ningún ordenador coincide';

  @override
  String get renameComputer => 'Cambiar nombre del ordenador';

  @override
  String roomOf(String computer) {
    return 'Aula de $computer';
  }

  @override
  String movedTo(String room) {
    return 'Movido a $room';
  }

  @override
  String get exceptionProfile => 'Perfil de excepción';

  @override
  String get exceptionHelp => 'Este ordenador lo sigue, use lo que use su aula.';

  @override
  String get noException => 'Sin excepción (seguir el aula)';

  @override
  String get exceptionRemoved => 'Excepción quitada';

  @override
  String exceptionSet(String profile) {
    return 'Excepción: $profile';
  }

  @override
  String revokeTitle(String computer) {
    return '¿Revocar $computer?';
  }

  @override
  String get revokeMessage =>
      'El servidor olvida este ordenador y rechaza su clave. Para recuperarlo, inscríbalo de nuevo con un código nuevo.';

  @override
  String get revoke => 'Revocar';

  @override
  String revoked(String computer) {
    return '$computer revocado';
  }

  @override
  String get computerGone => 'Este ordenador ya no está aquí';

  @override
  String get revokeMenu => 'Revocar…';

  @override
  String get localWhitelist => 'Lista blanca local';

  @override
  String get policy => 'Reglas';

  @override
  String get noExceptionShort => 'Ninguno — sigue el aula';

  @override
  String get runsNow => 'Se aplica ahora';

  @override
  String get details => 'Detalles';

  @override
  String get hostname => 'Nombre en el ordenador';

  @override
  String get system => 'Sistema';

  @override
  String get agentVersion => 'Versión del agente';

  @override
  String get addresses => 'Direcciones';

  @override
  String get lastSeen => 'Visto por última vez';

  @override
  String get now => 'Ahora';

  @override
  String get id => 'Id';

  @override
  String get schoolDefault => 'predeterminado de la escuela';

  @override
  String exceptionCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n excepciones',
      one: '1 excepción',
    );
    return '$_temp0';
  }

  @override
  String get profiles => 'Perfiles';

  @override
  String get newProfile => 'Perfil nuevo';

  @override
  String get notUsed => 'Sin usar';

  @override
  String usedBy(String uses) {
    return 'Lo usa: $uses';
  }

  @override
  String profileCreated(String name) {
    return 'Perfil $name creado';
  }

  @override
  String get profileSaved => 'Guardado; los ordenadores que lo usan lo reciben ahora';

  @override
  String get deleteProfileMessage =>
      'No se puede eliminar un perfil que usa un aula, un ordenador o la escuela como predeterminado.';

  @override
  String get discardTitle => '¿Descartar los cambios?';

  @override
  String get discardProfile => 'El perfil no se ha guardado.';

  @override
  String get discard => 'Descartar';

  @override
  String get whatItDoes => 'Qué hace';

  @override
  String get modeBlacklistHelp => 'Se ejecuta todo menos los programas de abajo.';

  @override
  String get modeWhitelistHelp => 'Solo se ejecutan los programas de abajo (y el sistema).';

  @override
  String get modeFreeHelp => 'No se cierra nada.';

  @override
  String get programsTitle => 'Programas';

  @override
  String get emptyWhitelist => 'Vacía: solo se ejecutarán los programas del sistema.';

  @override
  String get emptyBlacklist => 'Vacía: aún no se bloquea nada.';

  @override
  String keptWhileFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Los $n programas de la lista se conservan, pero no se usan mientras el perfil sea libre.',
      one: 'El programa de la lista se conserva, pero no se usa mientras el perfil sea libre.',
    );
    return '$_temp0';
  }

  @override
  String get addPrograms => 'Añadir programas';

  @override
  String get addProgramsHelp => 'Nombres de ejecutables; varios separados por comas';

  @override
  String get add => 'Añadir';

  @override
  String get searchList => 'Buscar en la lista';

  @override
  String get noProgramsYet => 'Aún no hay programas.';

  @override
  String removeNamed(String name) {
    return 'Quitar $name';
  }

  @override
  String get users => 'Usuarios';

  @override
  String get newUser => 'Usuario nuevo';

  @override
  String get usersLoadFailed => 'No se pudieron cargar los usuarios';

  @override
  String you(String login) {
    return '$login (usted)';
  }

  @override
  String get administrator => 'Administrador';

  @override
  String get teacher => 'Profesor';

  @override
  String get admin => 'Admin';

  @override
  String get disabledMark => 'desactivado';

  @override
  String get noRoomsMark => 'sin aulas';

  @override
  String userCreated(String login) {
    return 'Usuario $login creado';
  }

  @override
  String disableTitle(String login) {
    return '¿Desactivar $login?';
  }

  @override
  String get disableMessage =>
      'Se cierran todas sus sesiones y no podrá entrar hasta que se active de nuevo.';

  @override
  String get disable => 'Desactivar';

  @override
  String get disabled => 'Desactivado';

  @override
  String get enabled => 'Activado';

  @override
  String newPasswordFor(String login) {
    return 'Contraseña nueva para $login';
  }

  @override
  String get newPassword => 'Contraseña nueva';

  @override
  String get setPassword => 'Establecer contraseña';

  @override
  String get passwordChanged => 'Contraseña cambiada';

  @override
  String get role => 'Rol';

  @override
  String get roleChanged => 'Rol cambiado';

  @override
  String get adminHelp => 'Los administradores ven y cambian todo.';

  @override
  String get teacherHelp => 'Los profesores solo ven sus aulas y pueden cambiar su perfil.';

  @override
  String get noRoomsYetDot => 'Aún no hay aulas.';

  @override
  String get account => 'Cuenta';

  @override
  String get canSignIn => 'Puede iniciar sesión';

  @override
  String get active => 'Activo';

  @override
  String get resetPassword => 'Restablecer contraseña';

  @override
  String get resetPasswordSelf => 'Para la suya use «Cambiar contraseña» en Más';

  @override
  String get resetPasswordHelp => 'Cierra todas sus sesiones';

  @override
  String get replaceUnseenTitle => '¿Reemplazar una lista no vista?';

  @override
  String get replaceUnseenMessage =>
      'Este ordenador aún no ha informado de su lista blanca. Guardar reemplaza lo que contenga ahora su whitelist.txt.';

  @override
  String get replace => 'Reemplazar';

  @override
  String get saved => 'Guardado';

  @override
  String get discardWhitelist => 'La lista blanca no se ha guardado.';

  @override
  String whitelistOf(String computer) {
    return 'Lista blanca · $computer';
  }

  @override
  String get undoChanges => 'Deshacer cambios';

  @override
  String get whitelistLoadFailed => 'No se pudo cargar la lista blanca';

  @override
  String get whitelistIntro =>
      'Programas permitidos en este ordenador además de la lista de su perfil, mientras use un perfil que permite solo los programas de la lista. Un programa de la lista bloqueada se cierra igualmente.';

  @override
  String get whitelistEmpty => 'La lista blanca está vacía.';

  @override
  String whitelistReported(int n, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'El ordenador informó de $n programas $ago.',
      one: 'El ordenador informó de 1 programa $ago.',
    );
    return '$_temp0';
  }

  @override
  String get whitelistNotReportedYet => 'El ordenador aún no ha informado de su lista blanca.';

  @override
  String get whitelistWaiting => 'Esperando a que el ordenador aplique el cambio…';

  @override
  String get whitelistAgentOldLater =>
      'Su agente es demasiado antiguo para cambiar la lista blanca; se aplica tras una actualización.';

  @override
  String get whitelistOffline =>
      'El ordenador está sin conexión; aplica el cambio cuando se conecte.';

  @override
  String get whitelistAgentOld =>
      'Su agente es demasiado antiguo para cambiar la lista blanca desde aquí.';

  @override
  String whitelistError(String error) {
    return 'El ordenador no pudo aplicar el último cambio: $error';
  }

  @override
  String get passwordChangedOthers => 'Contraseña cambiada; se cerraron sus otras sesiones';

  @override
  String get signOutTitle => '¿Cerrar sesión?';

  @override
  String get signOutMessage => 'Necesitará su contraseña para volver a entrar.';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get changeServerTitle => '¿Cambiar de servidor?';

  @override
  String get changeServerMessage => 'Se cerrará su sesión en este servidor.';

  @override
  String get changeServer => 'Cambiar de servidor';

  @override
  String get administration => 'Administración';

  @override
  String get profilesHelp => 'Qué bloquea o permite cada perfil';

  @override
  String get usersHelp => 'Profesores, administradores y sus aulas';

  @override
  String get addComputersHelp => 'Códigos de inscripción y comandos de instalación';

  @override
  String get consoles => 'Consolas';

  @override
  String get consolesHelp => 'Consolas que pueden trabajar sin el servidor';

  @override
  String get serverSettings => 'Ajustes del servidor';

  @override
  String get serverSettingsHelp =>
      'Perfil predeterminado de la escuela, historial guardado, actualización de agentes';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get app => 'Aplicación';

  @override
  String get connection => 'Conexión';

  @override
  String get aboutApp => 'Guardian para Android';

  @override
  String version(String version) {
    return 'Versión $version';
  }

  @override
  String get newPasswordsDiffer => 'Las contraseñas nuevas no coinciden.';

  @override
  String get typeCurrentPassword => 'Escriba su contraseña actual.';

  @override
  String get currentPasswordWrong => 'La contraseña actual es incorrecta.';

  @override
  String get currentPassword => 'Contraseña actual';

  @override
  String get newPasswordAgain => 'Repita la contraseña nueva';

  @override
  String get daysRange => '1–3650 días';

  @override
  String get updatesStopped => 'Ya no se pide a los agentes que se actualicen';

  @override
  String updatingTo(String version) {
    return 'Los agentes se actualizan a $version';
  }

  @override
  String get serverCard => 'Servidor';

  @override
  String serverVersion(String version) {
    return 'Versión $version';
  }

  @override
  String serverAvailable(String version) {
    return 'Disponible: $version';
  }

  @override
  String get serverNewest => 'Es la versión más reciente.';

  @override
  String get serverManual =>
      'Este servidor aún no se puede actualizar desde la aplicación. Ejecuta esto una vez en el servidor (Linux); a partir de la versión 3.0.7 el botón aparece aquí.';

  @override
  String get serverCommand => 'Comando para el servidor';

  @override
  String updateServerTo(String version) {
    return 'Actualizar el servidor a $version';
  }

  @override
  String get updateServerMessage =>
      'El servidor se reinicia y no responde por un momento; los ordenadores conservan su perfil mientras tanto. Si la nueva versión no arranca, la anterior vuelve sola.';

  @override
  String get updateAction => 'Actualizar';

  @override
  String serverUpdateRequested(String version) {
    return 'Actualización a $version: solicitada…';
  }

  @override
  String serverUpdateDownloading(String version) {
    return 'Actualización a $version: descargando…';
  }

  @override
  String serverUpdateStarting(String version) {
    return 'Actualización a $version: reiniciando el servidor…';
  }

  @override
  String serverUpdateDone(String version) {
    return 'Actualizado a $version.';
  }

  @override
  String serverUpdateFailed(String version, String error) {
    return 'La actualización a $version falló: $error';
  }

  @override
  String serverUpdateRolledBack(String version, String error) {
    return 'La versión $version no funcionó y volvió la anterior: $error';
  }

  @override
  String get agentUpdates => 'Actualización de agentes';

  @override
  String agentsVersions(String versions) {
    return 'Agentes: $versions';
  }

  @override
  String versionOn(String version, int n) {
    return '$version en $n';
  }

  @override
  String get newestReleaseNone =>
      'Versión más reciente en GitHub: aún ninguna con archivos de agente firmados';

  @override
  String newestRelease(String version) {
    return 'Versión más reciente en GitHub: $version';
  }

  @override
  String agentsAskedToRun(String version) {
    return 'Se pide a los agentes que usen $version: los conectados se actualizan ahora, los demás cuando se conecten.';
  }

  @override
  String updateAllTo(String version) {
    return 'Actualizar todos los agentes a $version';
  }

  @override
  String get checkNow => 'Comprobar ahora';

  @override
  String get stopUpdating => 'Dejar de actualizar';

  @override
  String get settingsLoadFailed => 'No se pudieron cargar los ajustes';

  @override
  String get schoolDefaultProfile => 'Perfil predeterminado de la escuela';

  @override
  String get schoolDefaultHelp => 'Para ordenadores sin aula y aulas sin perfil.';

  @override
  String get keepHistory => 'Guardar historial (días)';

  @override
  String get keepHistoryHelp =>
      'Se eliminan los programas cerrados, los comandos y el registro de auditoría más antiguos';

  @override
  String get revokeConsoleMessage =>
      'Esta consola ya no podrá cambiar las aulas mientras el servidor no funcione.';

  @override
  String get consolesIntro =>
      'Una consola de Guardian inscrita puede cambiar los perfiles de las aulas por la red de la escuela aunque el servidor no funcione (modo local). Inscríbala desde la ventana «Local fallback…» de la consola con un código de consola.';

  @override
  String get createConsoleCode => 'Crear código de consola';

  @override
  String consoleCodeUntil(String until) {
    return 'Código de consola · hasta $until';
  }

  @override
  String get enrolled => 'Inscritas';

  @override
  String get noConsoles => 'No hay ninguna consola inscrita.';

  @override
  String consoleNumber(String id) {
    return 'Consola #$id';
  }

  @override
  String enrolledAgo(String ago) {
    return 'Inscrita $ago';
  }

  @override
  String openLinkOn(String room) {
    return 'Abrir un enlace en $room';
  }

  @override
  String get openLinkHelp =>
      'Se abre en el navegador predeterminado de cada ordenador con alguien conectado.';

  @override
  String get link => 'Enlace';

  @override
  String get open => 'Abrir';

  @override
  String linkOn(String room) {
    return 'Enlace en $room';
  }

  @override
  String openedOnOf(int ok, int total) {
    return 'Abierto en $ok de $total.';
  }

  @override
  String get close => 'Cerrar';

  @override
  String canStart(String room) {
    return '$room: los ordenadores pueden arrancar';
  }

  @override
  String shutDownTitle(String room) {
    return '¿Apagar $room?';
  }

  @override
  String shutDownNow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ordenadores conectados se apagarán ahora. Se pierde el trabajo sin guardar.',
      one: '1 ordenador conectado se apagará ahora. Se pierde el trabajo sin guardar.',
    );
    return '$_temp0';
  }

  @override
  String offlineSkipped(int n) {
    return '$n sin conexión: omitidos.';
  }

  @override
  String get keepOff => 'Mantenerlos apagados';

  @override
  String get keepOffHelp =>
      'Un ordenador encendido más tarde se vuelve a apagar en cuanto llega al servidor, hasta que deje que arranquen. Sin internet funciona.';

  @override
  String get shutDown => 'Apagar';

  @override
  String shuttingDownRoom(String room) {
    return 'Apagando $room';
  }

  @override
  String shuttingDownOf(int ok, int total) {
    return '$ok de $total apagándose.';
  }

  @override
  String worksOf(String room) {
    return 'Trabajos de $room';
  }

  @override
  String uploadedOf(int ok, int total, int files) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files archivos',
      one: '1 archivo',
    );
    return '$ok de $total subidos ($_temp0).';
  }

  @override
  String get windowsOnline =>
      'Windows: símbolo del sistema o PowerShell abiertos como administrador';

  @override
  String get linuxOnline => 'Linux: en un terminal';

  @override
  String get fromArchive => 'Sin internet: desde el paquete de la versión descomprimido';
}
