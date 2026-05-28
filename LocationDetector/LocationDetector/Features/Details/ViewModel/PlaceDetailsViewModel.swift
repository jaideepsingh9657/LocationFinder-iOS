import MapKit

final class PlaceDetailsViewModel {
    let place: Place

    private let favoritesStore: FavoritesStore

    init(place: Place, favoritesStore: FavoritesStore) {
        self.place = place
        self.favoritesStore = favoritesStore
    }

    func saveToFavorites() {
        favoritesStore.save(place)
    }

    func routeRequest(from sourceCoordinate: CLLocationCoordinate2D) -> MKDirections.Request {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: sourceCoordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: place.coordinate))
        request.transportType = .automobile
        return request
    }
}

