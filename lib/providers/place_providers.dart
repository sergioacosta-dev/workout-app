import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/daos/place_dao.dart';
import '../data/database.dart';
import 'database_provider.dart';

/// A drift stream: edits show up without any invalidate calls.
final placesProvider = StreamProvider<List<PlacesTableData>>(
  (ref) => ref.watch(databaseProvider).placeDao.watchPlaces(),
);

/// The last used place; null when there are none.
final currentPlaceProvider = Provider<AsyncValue<PlacesTableData?>>(
  (ref) => ref.watch(placesProvider).whenData(currentOf),
);
