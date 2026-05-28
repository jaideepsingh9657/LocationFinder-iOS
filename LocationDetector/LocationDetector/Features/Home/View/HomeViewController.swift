import CoreLocation
import MapKit
import UIKit

final class HomeViewController: UIViewController {
    var onPlaceSelected: ((Place) -> Void)?
    var onSearchTapped: ((CLLocationCoordinate2D?) -> Void)?
    var onFavoritesTapped: (() -> Void)?

    private let viewModel: HomeViewModel
    private let mapView = MKMapView()
    private var places: [Place] = []

    init(viewModel: HomeViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "LocationDetector"
        buildUI()
        bindViewModel()
        viewModel.start()
    }

    private func buildUI() {
        view.backgroundColor = .systemBackground
        mapView.delegate = self
        mapView.showsUserLocation = true

        view.addSubview(mapView)
        mapView.pinToSuperviewEdges()

        let searchButton = UIButton(type: .system)
        searchButton.setTitle("Search places...", for: .normal)
        searchButton.contentHorizontalAlignment = .left
        searchButton.backgroundColor = .systemBackground
        searchButton.layer.cornerRadius = 16
        searchButton.layer.shadowColor = UIColor.black.cgColor
        searchButton.layer.shadowOpacity = 0.12
        searchButton.layer.shadowRadius = 10
        searchButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        searchButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 18, bottom: 0, right: 18)
        searchButton.addTarget(self, action: #selector(searchTapped), for: .touchUpInside)

        let favoritesButton = UIButton(type: .system)
        favoritesButton.setTitle("Favorites", for: .normal)
        favoritesButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
        favoritesButton.backgroundColor = .systemBlue
        favoritesButton.tintColor = .white
        favoritesButton.layer.cornerRadius = 16
        favoritesButton.addTarget(self, action: #selector(favoritesTapped), for: .touchUpInside)

        view.addSubview(searchButton)
        view.addSubview(favoritesButton)

        searchButton.translatesAutoresizingMaskIntoConstraints = false
        favoritesButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            searchButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            searchButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchButton.heightAnchor.constraint(equalToConstant: 54),

            favoritesButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            favoritesButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            favoritesButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            favoritesButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    private func bindViewModel() {
        viewModel.onLocationUpdated = { [weak self] location in
            let region = MKCoordinateRegion(
                center: location.coordinate,
                latitudinalMeters: 5_000,
                longitudinalMeters: 5_000
            )
            self?.mapView.setRegion(region, animated: true)
        }

        viewModel.onPlacesUpdated = { [weak self] places in
            self?.places = places
            self?.renderAnnotations(for: places)
        }
    }

    private func renderAnnotations(for places: [Place]) {
        mapView.removeAnnotations(mapView.annotations.filter { $0 !== mapView.userLocation })

        places.forEach { place in
            let annotation = MKPointAnnotation()
            annotation.title = place.name
            annotation.subtitle = place.address
            annotation.coordinate = place.coordinate
            mapView.addAnnotation(annotation)
        }
    }

    @objc private func searchTapped() {
        onSearchTapped?(viewModel.currentLocation?.coordinate)
    }

    @objc private func favoritesTapped() {
        onFavoritesTapped?()
    }
}

extension HomeViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, didSelect annotation: MKAnnotation) {
        guard annotation !== mapView.userLocation else { return }

        if let place = places.first(where: {
            $0.latitude == annotation.coordinate.latitude &&
                $0.longitude == annotation.coordinate.longitude
        }) {
            onPlaceSelected?(place)
        }
    }
}

