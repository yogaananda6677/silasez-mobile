import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../peternakan/presentation/providers/peternakan_providers.dart';
import '../../../silo/presentation/providers/silo_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/dashboard_dummy_datasource.dart';
import '../../data/datasources/dashboard_remote_datasource.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/repositories/dashboard_repository.dart';

final dashboardDummyDataSourceProvider = Provider<DashboardDummyDataSource>((
  ref,
) {
  return const DashboardDummyDataSource();
});

final dashboardRemoteDataSourceProvider = Provider<DashboardRemoteDataSource>((
  ref,
) {
  return DashboardRemoteDataSource(ref.watch(dioProvider));
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  // Reuse PeternakanRepository & SiloRepository (bukan bikin datasource
  // duplikat) untuk bagian nama peternakan & progres fermentasi di
  // Dashboard. Lihat DashboardRepositoryImpl.
  final peternakanRepository = ref.watch(peternakanRepositoryProvider);
  final siloRepository = ref.watch(siloRepositoryProvider);
  final dummyDataSource = ref.watch(dashboardDummyDataSourceProvider);
  final remoteDataSource = ref.watch(dashboardRemoteDataSourceProvider);
  return DashboardRepositoryImpl(
    peternakanRepository,
    siloRepository,
    dummyDataSource,
    remoteDataSource,
  );
});
