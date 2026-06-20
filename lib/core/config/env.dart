import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(
    varName: 'API_BASE_URL',
    defaultValue: 'https://jsonplaceholder.typicode.com',
  )
  static const String apiBaseUrl = _Env.apiBaseUrl;

  @EnviedField(varName: 'API_TOKEN', defaultValue: 'demo-token-placeholder')
  static const String apiToken = _Env.apiToken;
}
