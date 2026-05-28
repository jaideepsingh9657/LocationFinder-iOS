import CoreLocation
import MapKit

final class RouteViewModel {
    let destination: Place

    var onRouteCalculated: ((MKRoute) -> Void)?
    var onError: ((String) -> Void)?

    private let sourceCoordinate: CLLocationCoordinate2D?

    init(destination: Place, sourceCoordinate: CLLocationCoordinate2D?) {
        self.destination = destination
        self.sourceCoordinate = sourceCoordinate
    }

    func calculateRoute() {
        guard let sourceCoordinate else {
            onError?("Current location is unavailable.")
            return
        }

        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: sourceCoordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: destination.coordinate))
        request.transportType = .automobile

        MKDirections(request: request).calculate { [weak self] response, error in
            DispatchQueue.main.async {
                if let error {
                    self?.onError?(error.localizedDescription)
                    return
                }

                guard let route = response?.routes.first else {
                    self?.onError?("Route not found.")
                    return
                }

                self?.onRouteCalculated?(route)
            }
        }
    }
}

