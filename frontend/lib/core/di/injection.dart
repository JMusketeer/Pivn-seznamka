import '../../data/datasources/api_client.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/user_remote_datasource.dart';
import '../../data/datasources/request_remote_datasource.dart';
import '../../data/datasources/group_remote_datasource.dart';
import '../../data/datasources/pub_remote_datasource.dart';
import '../../data/datasources/report_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../data/repositories/request_repository_impl.dart';
import '../../data/repositories/group_repository_impl.dart';
import '../../data/repositories/pub_repository_impl.dart';
import '../../data/repositories/report_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/repositories/request_repository.dart';
import '../../domain/repositories/group_repository.dart';
import '../../domain/repositories/pub_repository.dart';
import '../../domain/repositories/report_repository.dart';
import '../../application/auth/auth_bloc.dart';
import '../../application/user/user_bloc.dart';
import '../../application/request/request_bloc.dart';
import '../../application/group/group_bloc.dart';
import '../../application/group/group_history_bloc.dart';
import '../../application/pub/pub_bloc.dart';
import '../../application/report/report_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Injection {
  static final ApiClient _apiClient = ApiClient();
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Data Sources
  static AuthRemoteDataSource get authRemoteDataSource {
    return AuthRemoteDataSourceImpl(dio: _apiClient.dio);
  }

  static UserRemoteDataSource get userRemoteDataSource {
    return UserRemoteDataSourceImpl(dio: _apiClient.dio);
  }

  static RequestRemoteDataSource get requestRemoteDataSource {
    return RequestRemoteDataSourceImpl(dio: _apiClient.dio);
  }

  static GroupRemoteDataSource get groupRemoteDataSource {
    return GroupRemoteDataSourceImpl(dio: _apiClient.dio);
  }

  static PubRemoteDataSource get pubRemoteDataSource {
    return PubRemoteDataSourceImpl(dio: _apiClient.dio);
  }

  static ReportRemoteDataSource get reportRemoteDataSource {
    return ReportRemoteDataSourceImpl(dio: _apiClient.dio);
  }

  // Repositories
  static AuthRepository get authRepository {
    return AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      storage: _storage,
    );
  }

  static UserRepository get userRepository {
    return UserRepositoryImpl(
      remoteDataSource: userRemoteDataSource,
    );
  }

  static RequestRepository get requestRepository {
    return RequestRepositoryImpl(
      remoteDataSource: requestRemoteDataSource,
    );
  }

  static GroupRepository get groupRepository {
    return GroupRepositoryImpl(
      remoteDataSource: groupRemoteDataSource,
    );
  }

  static PubRepository get pubRepository {
    return PubRepositoryImpl(
      remoteDataSource: pubRemoteDataSource,
    );
  }

  static ReportRepository get reportRepository {
    return ReportRepositoryImpl(
      remoteDataSource: reportRemoteDataSource,
    );
  }

  // Blocs
  static AuthBloc get authBloc {
    return AuthBloc(authRepository: authRepository);
  }

  static UserBloc get userBloc {
    return UserBloc(userRepository: userRepository);
  }

  static RequestBloc get requestBloc {
    return RequestBloc(requestRepository: requestRepository);
  }

  static GroupBloc get groupBloc {
    return GroupBloc(groupRepository: groupRepository);
  }

  static GroupHistoryBloc get groupHistoryBloc {
    return GroupHistoryBloc(groupRepository: groupRepository);
  }

  static PubBloc get pubBloc {
    return PubBloc(pubRepository: pubRepository);
  }

  static ReportBloc get reportBloc {
    return ReportBloc(reportRepository: reportRepository);
  }
}

