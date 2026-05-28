import CoreLocation
import MapKit

protocol PlaceSearchServicing {
    func searchPlaces(
        query: String,
        near coordinate: CLLocationCoordinate2D,
        completion: @escaping (Result<[Place], Error>) -> Void
    )
}

final class PlaceSearchService: PlaceSearchServicing {
    func searchPlaces(
        query: String,
        near coordinate: CLLocationCoordinate2D,
        completion: @escaping (Result<[Place], Error>) -> Void
    ) {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 8_000,
            longitudinalMeters: 8_000
        )

        MKLocalSearch(request: request).start { response, error in
            if let error {
                completion(.failure(error))
                return
            }

            let places: [Place] = response?.mapItems.map { item in
                let placemark = item.placemark
                return Place(
                    name: item.name ?? "Unknown Place",
                    address: [placemark.thoroughfare, placemark.locality]
                        .compactMap { $0 }
                        .joined(separator: ", "),
                    latitude: placemark.coordinate.latitude,
                    longitude: placemark.coordinate.longitude,
                    category: query
                )
            } ?? []

            completion(.success(places))
        }
    }
}

