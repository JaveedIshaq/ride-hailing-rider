import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';

part 'place.freezed.dart';
part 'place.g.dart';

/// A named location the rider can pick (pickup or destination).
@freezed
abstract class Place with _$Place {
  const factory Place({
    required String id,
    required String name,
    required String address,
    required LatLng location,
  }) = _Place;

  factory Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);
}
