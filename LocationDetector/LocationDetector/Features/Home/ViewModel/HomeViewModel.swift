import CoreLocation
import MapKit

final class HomeViewModel: NSObject {
    var onLocationUpdated: ((CLLocation) -> Void)?
    var onPlacesUpdated: (([Place]) -> Void)?
    var onError: ((String) -> Void)?

    private let locationService: LocationService
    private let placeSearchService: PlaceSearchServicing

    private(set) var currentLocation: CLLocation?
    private(set) var nearbyPlaces: [Place] = []

    init(locationService: LocationService, placeSearchService: PlaceSearchServicing) {
        self.locationService = locationService
        self.placeSearchService = placeSearchService
        super.init()
        self.locationService.delegate = self
    }

    func start() {
        locationService.startUpdatingLocation()

        if let location = locationService.currentLocation {
            currentLocation = location
            onLocationUpdated?(location)
            loadNearbyPlaces(category: .cafes)
        }
    }

    func loadNearbyPlaces(category: SearchCategory) {
        guard let coordinate = currentLocation?.coordinate else { return }

        placeSearchService.searchPlaces(query: category.query, near: coordinate) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let places):
                    self?.nearbyPlaces = places
                    self?.onPlacesUpdated?(places)
                case .failure(let error):
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }
}

extension HomeViewModel: LocationServiceDelegate {
    func locationServiceDidUpdateAuthorization(_ service: LocationService) {}

    func locationService(_ service: LocationService, didUpdate location: CLLocation) {
        currentLocation = location
        onLocationUpdated?(location)

        if nearbyPlaces.isEmpty {
            loadNearbyPlaces(category: .cafes)
        }
    }
}

