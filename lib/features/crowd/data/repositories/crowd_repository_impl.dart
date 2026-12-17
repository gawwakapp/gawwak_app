import '../../domain/entities/crowd_now.dart';
import '../../domain/repositories/crowd_repository.dart';
import '../data_sources/crowd_remote_data_source.dart';

class CrowdRepositoryImpl implements CrowdRepository {
  CrowdRepositoryImpl(this.remoteDataSource);

  final CrowdRemoteDataSource remoteDataSource;

  @override
  Future<Map<String, CrowdNow>> getCrowdNow() async {
    final rows = await remoteDataSource.fetchCrowdNow();

    final byVenue = <String, CrowdNow>{};
    for (final row in rows) {
      final venueId = row['venue_id'] as String?;
      if (venueId == null) continue;

      final lastSignal = row['last_signal_at']?.toString();
      byVenue[venueId] = CrowdNow(
        venueId: venueId,
        signals: (row['signals'] as num?)?.toInt() ?? 0,
        capacity: (row['capacity'] as num?)?.toInt() ?? 0,
        occupancy: (row['occupancy'] as num?)?.toDouble() ?? 0,
        lastSignalAt: lastSignal == null
            ? null
            : DateTime.tryParse(lastSignal)?.toLocal(),
      );
    }
    return byVenue;
  }
}
