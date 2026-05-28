import CoreLocation
import Foundation

protocol LocationServiceDelegate: AnyObject {
    func locationServiceDidUpdateAuthorization(_ service: LocationService)
    func locationService(_ service: LocationService, didUpdate location: CLLocation)
}

final class LocationService: NSObject {
    weak var delegate: LocationServiceDelegate?

    private let manager = CLLocationManager()

    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    var currentLocation: CLLocation? {
        manager.location
    }

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func startUpdatingLocation() {
        manager.startUpdatingLocation()
    }
}

extension LocationService: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        delegate?.locationServiceDidUpdateAuthorization(self)

        if manager.authorizationStatus == .authorizedAlways ||
            manager.authorizationStatus == .authorizedWhenInUse {
            manager.startUpdatingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        delegate?.locationService(self, didUpdate: location)
    }
}

