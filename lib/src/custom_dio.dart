import 'package:dio/dio.dart';
import 'package:solid_flutter/solid_flutter.dart';

/// Create a new Dio client, with the required interceptors.
///
/// [cclientBuildNumber] can be used to send the build number
/// of the client to the server as a header.
///
/// [dynamicBaseUrl] can be used to fetch a new base url for each request. This
/// is useful for example when the base url is different depending on the user.
/// [dynamicBaseUrl] overrides [baseUrl] if both are provided.
Dio initializeDio({
  String? baseUrl,
  String Function()? dynamicBaseUrl,
  required Future<String?> Function() accessToken,
  required UuidRepository uuidRepository,
  String? clientBuildNumber,
  List<Interceptor> interceptors = const [],
}) {
  final logger = getLogger('Dio');

  logger.d('Creating dio client');

  final dio = Dio();

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) async {
        // Base url must be set before anything else to avoid errors.
        options.baseUrl = dynamicBaseUrl?.call() ?? baseUrl!;

        String? token;
        try {
          token = await accessToken();
        } catch (e) {
          logger.d('Could not get access token', error: e);
        }

        options.headers.addAll({
          'X-Request-ID': uuidRepository.v4(),
          'authorization': 'Bearer $token',
          if (clientBuildNumber != null) 'Client-Build-Number': clientBuildNumber,
        });

        // The server should always respond with JSON.
        options.responseType = ResponseType.json;

        logger.t(_requestLogString(options));

        return handler.next(options);
      },
      onError: (DioException error, ErrorInterceptorHandler handler) async {
        logger.t(_errorLogString(error));

        return handler.next(error);
      },
      onResponse: (Response<dynamic> response, ResponseInterceptorHandler handler) {
        logger.t(_responseLogString(response));

        return handler.next(response);
      },
    ),
  );

  dio.interceptors.addAll(interceptors);

  return dio;
}

/// Returns string for logging error in interceptor.
_errorLogString(DioException error) {
  return '''got error response: uri: ${error.requestOptions.uri} | method: ${error.requestOptions.method}
status code: ${error.response?.statusCode}
headers: ${error.response?.headers.toString()}
body: ${error.response?.data}
''';
}

/// Returns string for logging request in interceptor.
_requestLogString(RequestOptions options) {
  return '''sending request: uri: ${options.uri} | method: ${options.method}
headers: ${options.headers.toString()}
body: ${options.data is Map ? options.data?.keys : options.data}
''';
}

/// Returns string for logging response in interceptor.
_responseLogString(Response<dynamic> response) {
  var body = response.data.toString();

  // Truncate the string to avoid the app freezing during development.
  if (body.length > 1000) {
    body = '${body.substring(0, 1000)}... (truncated)';
  }

  return '''got response: uri: ${response.requestOptions.uri} | method: ${response.requestOptions.method}
status code: ${response.statusCode}
headers: ${response.headers.toString()}
body: $body
''';
}
