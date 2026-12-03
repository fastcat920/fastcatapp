import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late StreamSubscription<HttpRequest> serverSubscription;
  late TokenManager tokenManager;
  late HttpService httpService;
  late String responseCode;

  setUp(() async {
    responseCode = 'DEVICE_KICKED_BY_NEW_LOGIN';
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    serverSubscription = server.listen((request) async {
      request.response
        ..statusCode = HttpStatus.unauthorized
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({
          'success': false,
          'code': responseCode,
          'message': 'device session revoked',
        }));
      await request.response.close();
    });

    tokenManager = TokenManager.memory();
    await tokenManager.saveToken('Bearer test-token');
    httpService = await HttpService.create(
      'http://${server.address.host}:${server.port}',
      tokenManager: tokenManager,
    );
  });

  tearDown(() async {
    httpService.dispose();
    tokenManager.dispose();
    await serverSubscription.cancel();
    await server.close(force: true);
  });

  Future<(AuthFailureEvent, Object)> makeUnauthorizedRequest() async {
    final eventFuture = FCboardAuthEvents.onUnauthorized.first.timeout(
      const Duration(seconds: 2),
    );
    Object? requestError;
    try {
      await httpService.getRequest('/user/devices');
    } catch (error) {
      requestError = error;
    }
    return (await eventFuture, requestError!);
  }

  test('ordinary device and account API 401s retain the current login',
      () async {
    responseCode = 'GATEWAY_UNAVAILABLE';
    final events = <AuthFailureEvent>[];
    final listener = FCboardAuthEvents.onUnauthorized.listen(events.add);
    try {
      await expectLater(
          httpService.getRequest('/user/devices'), throwsA(anything));
      await expectLater(
        httpService.postRequest('/user/devices/heartbeat', <String, dynamic>{}),
        throwsA(anything),
      );
      await expectLater(
          httpService.getRequest('/user/info'), throwsA(anything));
      await Future<void>.delayed(Duration.zero);
      expect(events, isEmpty);
      expect(await tokenManager.getToken(), 'Bearer test-token');
    } finally {
      await listener.cancel();
    }
  });

  test('explicit token expiration still emits a session failure', () async {
    responseCode = 'TOKEN_EXPIRED';
    final (event, _) = await makeUnauthorizedRequest();
    expect(event.reason, AuthFailureReason.tokenExpired);
  });

  test('raw JSON 401 maps a kick_oldest response to the specific event',
      () async {
    final (event, requestError) = await makeUnauthorizedRequest();

    expect(event.reason, AuthFailureReason.deviceKickedByNewLogin);
    expect(event.code, 'DEVICE_KICKED_BY_NEW_LOGIN');
    expect(requestError.toString(), contains('DEVICE_KICKED_BY_NEW_LOGIN'));
  });

  test('raw JSON 401 maps an admin removal to the specific event', () async {
    responseCode = 'DEVICE_REVOKED';

    final (event, requestError) = await makeUnauthorizedRequest();

    expect(event.reason, AuthFailureReason.deviceRevoked);
    expect(event.code, 'DEVICE_REVOKED');
    expect(requestError.toString(), contains('DEVICE_REVOKED'));
  });
}
