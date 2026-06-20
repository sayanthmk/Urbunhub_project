// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:workspace_engine/core/analytics/analytics_service.dart'
    as _i260;
import 'package:workspace_engine/core/analytics/no_op_analytics_service.dart'
    as _i1068;
import 'package:workspace_engine/core/network/auth_interceptor.dart' as _i533;
import 'package:workspace_engine/core/network/dio_client.dart' as _i9;
import 'package:workspace_engine/core/storage/secure_token_store.dart' as _i530;
import 'package:workspace_engine/features/events/data/events_api_service.dart'
    as _i112;
import 'package:workspace_engine/features/events/data/events_repository_impl.dart'
    as _i641;
import 'package:workspace_engine/features/events/domain/events_repository.dart'
    as _i974;
import 'package:workspace_engine/features/todos/data/hive_todo_repository.dart'
    as _i645;
import 'package:workspace_engine/features/todos/domain/todo_repository.dart'
    as _i341;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final networkModule = _$NetworkModule();
    gh.lazySingleton<_i530.SecureTokenStore>(() => _i530.SecureTokenStore());
    gh.lazySingleton<_i341.TodoRepository>(() => _i645.HiveTodoRepository());
    gh.lazySingleton<_i260.AnalyticsService>(
        () => _i1068.NoOpAnalyticsService());
    gh.lazySingleton<_i533.AuthInterceptor>(
        () => _i533.AuthInterceptor(gh<_i530.SecureTokenStore>()));
    gh.lazySingleton<_i361.Dio>(
        () => networkModule.dio(gh<_i533.AuthInterceptor>()));
    gh.lazySingleton<_i112.EventsApiService>(
        () => _i112.EventsApiService(gh<_i361.Dio>()));
    gh.lazySingleton<_i974.EventsRepository>(
        () => _i641.EventsRepositoryImpl(gh<_i112.EventsApiService>()));
    return this;
  }
}

class _$NetworkModule extends _i9.NetworkModule {}
