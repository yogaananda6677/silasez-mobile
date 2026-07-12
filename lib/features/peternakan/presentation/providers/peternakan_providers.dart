import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/peternakan_remote_datasource.dart';
import '../../data/repositories/peternakan_repository_impl.dart';
import '../../domain/repositories/peternakan_repository.dart';

/// Dependency wiring untuk fitur Peternakan dikumpulkan di sini supaya
/// tidak ada widget yang membuat instance Dio/Repository sendiri.
///
/// Reuse [dioProvider] dari fitur Auth (bukan bikin Dio baru) supaya
/// interceptor token & base URL tetap konsisten satu instance di seluruh
/// aplikasi.

final peternakanRemoteDataSourceProvider = Provider<PeternakanRemoteDataSource>(
  (ref) {
    final dio = ref.watch(dioProvider);
    return PeternakanRemoteDataSource(dio);
  },
);

final peternakanRepositoryProvider = Provider<PeternakanRepository>((ref) {
  final remoteDataSource = ref.watch(peternakanRemoteDataSourceProvider);
  return PeternakanRepositoryImpl(remoteDataSource);
});
