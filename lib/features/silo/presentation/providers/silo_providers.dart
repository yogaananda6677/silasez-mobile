import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/silo_remote_datasource.dart';
import '../../data/repositories/silo_repository_impl.dart';
import '../../domain/repositories/silo_repository.dart';

/// Dependency wiring untuk fitur Silo & Fermentasi, sama pola dengan
/// `peternakan_providers.dart` — reuse [dioProvider] dari fitur Auth
/// supaya interceptor token & base URL tetap 1 instance di seluruh app.

final siloRemoteDataSourceProvider = Provider<SiloRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return SiloRemoteDataSource(dio);
});

final siloRepositoryProvider = Provider<SiloRepository>((ref) {
  final remoteDataSource = ref.watch(siloRemoteDataSourceProvider);
  return SiloRepositoryImpl(remoteDataSource);
});
