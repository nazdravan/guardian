import 'dart:async';
import 'dart:io';

import 'package:grpc/grpc.dart';

import '../gen/guardian/v1/api.pbgrpc.dart';
import '../l10n/l10n.dart';
import '../logic/rules.dart';
import 'tls.dart';

export '../gen/guardian/v1/api.pbgrpc.dart';
export '../gen/guardian/v1/common.pb.dart';
export 'package:fixnum/fixnum.dart' show Int64;
export 'package:grpc/grpc.dart' show CallOptions, GrpcError, StatusCode;

/// One gRPC channel to guardian-server and its four services. The session
/// token goes into `authorization: Bearer …` of every call.
class GuardianApi {
  GuardianApi(this.address, this.pin, {this.token}) {
    channel = ClientChannel(
      address.host,
      port: address.port,
      options: ChannelOptions(
        credentials: pin == null
            ? const ChannelCredentials.secure()
            : PinnedCredentials(pin!, onMismatch: (got) => pinMismatch = got),
        connectTimeout: const Duration(seconds: 10),
        idleTimeout: const Duration(minutes: 5),
        keepAlive: const ClientKeepAliveOptions(
          pingInterval: Duration(seconds: 30),
          timeout: Duration(seconds: 15),
          permitWithoutCalls: false,
        ),
        userAgent: 'guardian-mobile',
      ),
    );
    final auth = [_TokenInterceptor(this)];
    this.auth = AuthClient(channel, interceptors: auth);
    admin = AdminClient(channel, interceptors: auth);
    control = ControlClient(channel, interceptors: auth);
    watch = WatchClient(channel, interceptors: auth);
  }

  final ServerAddress address;

  /// `null` = the certificate is checked against the system's authorities.
  final String? pin;
  late final ClientChannel channel;

  /// The certificate hash the server presented when it did not match [pin].
  String? pinMismatch;

  /// The session token, sent as `authorization: Bearer …` on every call.
  String? token;

  // Settable so tests can answer from memory.
  late AuthClient auth;
  late AdminClient admin;
  late ControlClient control;
  late WatchClient watch;

  /// Per-call deadline for unary calls.
  static CallOptions get unary => CallOptions(timeout: const Duration(seconds: 15));

  Future<void> close() => channel.shutdown();
}

/// Whether [e] means the session is gone (expired, signed out elsewhere,
/// disabled user).
bool isUnauthenticated(Object e) => e is GrpcError && e.code == StatusCode.unauthenticated;

/// Words for the user, never a stack trace, in the language on screen. The
/// server's own explanations (refused requests) stay as the server wrote them.
String describeError(Object e, {GuardianApi? api}) {
  final l = currentL10n;
  if (api?.pinMismatch != null) return l.errPinMismatch;
  if (e is GrpcError) {
    final msg = (e.message ?? '').trim();
    switch (e.code) {
      case StatusCode.unauthenticated:
        return msg.isEmpty || msg.toLowerCase().contains('session') ? l.errSessionEnded : msg;
      case StatusCode.permissionDenied:
        return l.errNotAllowed;
      case StatusCode.invalidArgument:
      case StatusCode.failedPrecondition:
      case StatusCode.alreadyExists:
      case StatusCode.notFound:
        return msg.isEmpty ? l.errRefused : _cap(msg);
      case StatusCode.resourceExhausted:
        return l.errTooMany;
      case StatusCode.deadlineExceeded:
        return l.errTimeout;
      case StatusCode.unavailable:
        if (msg.contains('CERTIFICATE_VERIFY_FAILED') || msg.contains('HandshakeException')) {
          return l.errCertUntrusted;
        }
        return l.errUnreachable;
      default:
        return msg.isEmpty ? l.errCode(e.codeName) : _cap(msg);
    }
  }
  if (e is SocketException || e is TimeoutException) return l.errUnreachable;
  if (e is HandshakeException || e is TlsException) return l.errNotGuardian;
  return e.toString();
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

class _TokenInterceptor extends ClientInterceptor {
  _TokenInterceptor(this.api);
  final GuardianApi api;

  CallOptions _with(CallOptions o) {
    final t = api.token;
    if (t == null) return o;
    return o.mergedWith(CallOptions(metadata: {'authorization': 'Bearer $t'}));
  }

  @override
  ResponseFuture<R> interceptUnary<Q, R>(
    ClientMethod<Q, R> method,
    Q request,
    CallOptions options,
    ClientUnaryInvoker<Q, R> invoker,
  ) => invoker(method, request, _with(options));

  @override
  ResponseStream<R> interceptStreaming<Q, R>(
    ClientMethod<Q, R> method,
    Stream<Q> requests,
    CallOptions options,
    ClientStreamingInvoker<Q, R> invoker,
  ) => invoker(method, requests, _with(options));
}
