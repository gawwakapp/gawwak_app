import '../../domain/entities/new_venue.dart';
import '../../domain/repositories/add_place_repository.dart';
import '../data_sources/add_place_remote_data_source.dart';

class AddPlaceRepositoryImpl implements AddPlaceRepository {
  final AddPlaceRemoteDataSource remoteDataSource;

  AddPlaceRepositoryImpl(this.remoteDataSource);

  @override
  Future<bool> isCurrentUserAdmin() => remoteDataSource.isCurrentUserAdmin();

  @override
  Future<void> addVenue(NewVenueDraft draft) => remoteDataSource.addVenue(draft);
}
