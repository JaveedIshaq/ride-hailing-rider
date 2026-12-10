import 'package:rider_app/features/ride/data/model/lat_lng.dart';
import 'package:rider_app/features/ride/data/model/place.dart';

/// Places in and around Bahria Town, Rawalpindi/Islamabad, for the picker.
/// A real app would use a places/geocoding API.
const mockPlaces = <Place>[
  Place(id: 'p1', name: 'Bahria Town Phase 7', address: 'Spring North, Bahria Town', location: LatLng(lat: 33.5267, lng: 73.1061)),
  Place(id: 'p2', name: 'Giga Mall', address: 'DHA Phase 2, GT Road', location: LatLng(lat: 33.5260, lng: 73.1590)),
  Place(id: 'p3', name: 'Centaurus Mall', address: 'F-8, Jinnah Avenue, Islamabad', location: LatLng(lat: 33.7077, lng: 73.0498)),
  Place(id: 'p4', name: 'Islamabad Airport', address: 'New Islamabad International Airport', location: LatLng(lat: 33.5491, lng: 72.8251)),
  Place(id: 'p5', name: 'Saddar', address: 'Saddar, Rawalpindi', location: LatLng(lat: 33.5973, lng: 73.0479)),
  Place(id: 'p6', name: 'Faisal Mosque', address: 'Shah Faisal Avenue, E-8, Islamabad', location: LatLng(lat: 33.7295, lng: 73.0372)),
  Place(id: 'p7', name: 'Bahria Town Phase 4', address: 'Civic Centre, Bahria Town', location: LatLng(lat: 33.5296, lng: 73.0905)),
  Place(id: 'p8', name: 'Blue Area', address: 'Jinnah Avenue, Blue Area, Islamabad', location: LatLng(lat: 33.7104, lng: 73.0590)),
];

/// The rider's mock current location (Phase 7).
final mockCurrentPlace = mockPlaces.first;
