import MapKit
import UIKit

final class PlaceDetailsViewController: UIViewController {
    var onRouteTapped: ((Place) -> Void)?

    private let viewModel: PlaceDetailsViewModel
    private let mapView = MKMapView()

    init(viewModel: PlaceDetailsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = viewModel.place.name
        view.backgroundColor = .systemBackground
        buildUI()
        showPlaceOnMap()
    }

    private func buildUI() {
        mapView.layer.cornerRadius = 18
        mapView.clipsToBounds = true

        let nameLabel = UILabel()
        nameLabel.text = viewModel.place.name
        nameLabel.font = .boldSystemFont(ofSize: 24)
        nameLabel.numberOfLines = 0

        let addressLabel = UILabel()
        addressLabel.text = viewModel.place.address.isEmpty ? "Address unavailable" : viewModel.place.address
        addressLabel.font = .systemFont(ofSize: 16)
        addressLabel.textColor = .secondaryLabel
        addressLabel.numberOfLines = 0

        let routeButton = UIButton(type: .system)
        routeButton.setTitle("Start Route", for: .normal)
        routeButton.titleLabel?.font = .boldSystemFont(ofSize: 17)
        routeButton.backgroundColor = .systemBlue
        routeButton.tintColor = .white
        routeButton.layer.cornerRadius = 14
        routeButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        routeButton.addTarget(self, action: #selector(routeTapped), for: .touchUpInside)

        let saveButton = UIButton(type: .system)
        saveButton.setTitle("Save Place", for: .normal)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)

        let stackView = UIStackView(arrangedSubviews: [
            mapView,
            nameLabel,
            addressLabel,
            routeButton,
            saveButton
        ])
        stackView.axis = .vertical
        stackView.spacing = 16

        view.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            mapView.heightAnchor.constraint(equalToConstant: 260),
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func showPlaceOnMap() {
        let annotation = MKPointAnnotation()
        annotation.title = viewModel.place.name
        annotation.coordinate = viewModel.place.coordinate
        mapView.addAnnotation(annotation)

        let region = MKCoordinateRegion(
            center: viewModel.place.coordinate,
            latitudinalMeters: 1_500,
            longitudinalMeters: 1_500
        )
        mapView.setRegion(region, animated: false)
    }

    @objc private func saveTapped() {
        viewModel.saveToFavorites()

        let alert = UIAlertController(
            title: "Saved",
            message: "Place added to favorites.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func routeTapped() {
        onRouteTapped?(viewModel.place)
    }
}

