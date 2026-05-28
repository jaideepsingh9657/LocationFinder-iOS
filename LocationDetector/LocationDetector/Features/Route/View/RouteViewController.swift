import MapKit
import UIKit

final class RouteViewController: UIViewController {
    private let viewModel: RouteViewModel
    private let mapView = MKMapView()
    private let detailsLabel = UILabel()

    init(viewModel: RouteViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Route"
        view.backgroundColor = .systemBackground
        buildUI()
        bindViewModel()
        viewModel.calculateRoute()
    }

    private func buildUI() {
        mapView.delegate = self

        detailsLabel.text = "Calculating route to \(viewModel.destination.name)..."
        detailsLabel.font = .boldSystemFont(ofSize: 16)
        detailsLabel.numberOfLines = 0
        detailsLabel.backgroundColor = .systemBackground
        detailsLabel.layer.cornerRadius = 16
        detailsLabel.clipsToBounds = true
        detailsLabel.textAlignment = .center

        view.addSubview(mapView)
        view.addSubview(detailsLabel)

        mapView.pinToSuperviewEdges()
        detailsLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            detailsLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            detailsLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            detailsLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            detailsLabel.heightAnchor.constraint(equalToConstant: 72)
        ])
    }

    private func bindViewModel() {
        viewModel.onRouteCalculated = { [weak self] route in
            self?.render(route)
        }

        viewModel.onError = { [weak self] message in
            self?.detailsLabel.text = message
        }
    }

    private func render(_ route: MKRoute) {
        mapView.addOverlay(route.polyline)
        mapView.setVisibleMapRect(
            route.polyline.boundingMapRect,
            edgePadding: UIEdgeInsets(top: 80, left: 40, bottom: 140, right: 40),
            animated: true
        )

        let distance = String(format: "%.1f km", route.distance / 1_000)
        let eta = Int(route.expectedTravelTime / 60)
        detailsLabel.text = "ETA: \(eta) mins\nDistance: \(distance)"
    }
}

extension RouteViewController: MKMapViewDelegate {
    func mapView(
        _ mapView: MKMapView,
        rendererFor overlay: MKOverlay
    ) -> MKOverlayRenderer {
        let renderer = MKPolylineRenderer(overlay: overlay)
        renderer.strokeColor = .systemBlue
        renderer.lineWidth = 5
        return renderer
    }
}

