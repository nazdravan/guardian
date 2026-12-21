import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:grpc/grpc.dart';

/// SHA-256 of a certificate's DER, lowercase hex: the pin the console shows.
String certSha256(X509Certificate cert) => sha256.convert(cert.der).toString();

/// TLS that accepts exactly one certificate, identified by the SHA-256 of its
/// DER, whatever its chain or names (like guardian-client's `PinVerifier`).
/// The system roots are not trusted at all, so every certificate goes through
/// [onBadCertificate] and a CA-signed certificate with another hash is refused.
class PinnedCredentials extends ChannelCredentials {
  PinnedCredentials(this.pin, {void Function(String got)? onMismatch})
    : super.secure(
        onBadCertificate: (cert, host) {
          final got = certSha256(cert);
          if (got == pin) return true;
          onMismatch?.call(got);
          return false;
        },
      );

  final String pin;

  @override
  SecurityContext get securityContext =>
      SecurityContext(withTrustedRoots: false)..setAlpnProtocols(supportedAlpnProtocols, false);
}

/// What the server's certificate looks like before the user trusts it.
class ProbeResult {
  const ProbeResult({required this.sha256, required this.trustedBySystem});

  /// Its pin.
  final String sha256;

  /// Signed by an authority the phone trusts (a real certificate, not the
  /// server's self-signed one).
  final bool trustedBySystem;
}

/// Opens a TLS connection to read the server's certificate. Throws
/// [SocketException] / [TimeoutException] / [HandshakeException] when the
/// server cannot be reached or does not speak TLS.
Future<ProbeResult> probeCertificate(String host, int port) async {
  X509Certificate? seen;
  final ctx = SecurityContext(withTrustedRoots: true)
    ..setAlpnProtocols(supportedAlpnProtocols, false);
  try {
    final s = await SecureSocket.connect(
      host,
      port,
      context: ctx,
      timeout: const Duration(seconds: 8),
      onBadCertificate: (c) {
        seen = c;
        return false;
      },
    );
    final cert = s.peerCertificate;
    s.destroy();
    if (cert == null) {
      throw const HandshakeException('The server sent no certificate');
    }
    return ProbeResult(sha256: certSha256(cert), trustedBySystem: true);
  } on HandshakeException {
    final c = seen;
    if (c == null) rethrow;
    return ProbeResult(sha256: certSha256(c), trustedBySystem: false);
  }
}
