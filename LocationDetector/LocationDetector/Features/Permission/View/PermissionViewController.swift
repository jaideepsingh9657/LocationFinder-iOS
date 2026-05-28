import CoreLocation
import UIKit

final class PermissionViewController: UIViewController {
    var onContinue: (() -> Void)?

    private let locationService: LocationService
    private let statusLabel = UILabel()

    init(locationService: LocationService) {
        self.locationService = locationService
        super.init(nibName: nil, bundle: nil)
        self.locationService.delegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        buildUI()
    }

    private func buildUI() {
        let iconLabel = UILabel()
        iconLabel.text = "Location"
        iconLabel.font = .boldSystemFont(ofSize: 44)
        iconLabel.textColor = .systemBlue
        iconLabel.textAlignment = .center

        let titleLabel = UILabel()
        titleLabel.text = "Enable Location Access"
        titleLabel.font = .boldSystemFont(ofSize: 24)
        titleLabel.textAlignment = .center

        let messageLabel = UILabel()
        messageLabel.text = "We use your location to find nearby places and draw routes on the map."
        messageLabel.font = .systemFont(ofSize: 16)
        messageLabel.textColor = .secondaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        statusLabel.text = "Permission not requested"
        statusLabel.font = .systemFont(ofSize: 14)
        statusLabel.textColor = .secondaryLabel
        statusLabel.textAlignment = .center

        let allowButton = UIButton(type: .system)
        allowButton.setTitle("Allow Location", for: .normal)
        allowButton.titleLabel?.font = .boldSystemFont(ofSize: 17)
        allowButton.backgroundColor = .systemBlue
        allowButton.tintColor = .white
        allowButton.layer.cornerRadius = 14
        allowButton.heightAnchor.constraint(equalToConstant: 52).isActive = true
        allowButton.addTarget(self, action: #selector(allowLocationTapped), for: .touchUpInside)

        let continueButton = UIButton(type: .system)
        continueButton.setTitle("Continue", for: .normal)
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)

        let stackView = UIStackView(arrangedSubviews: [
            iconLabel,
            titleLabel,
            messageLabel,
            statusLabel,
            allowButton,
            continueButton
        ])
        stackView.axis = .vertical
        stackView.spacing = 18

        view.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc private func allowLocationTapped() {
        locationService.requestPermission()
    }

    @objc private func continueTapped() {
        onContinue?()
    }

    private func updateStatus(_ status: CLAuthorizationStatus) {
        switch status {
        case .authorizedAlways, .authorizedWhenInUse:
            statusLabel.text = "Location access enabled"
        case .denied:
            statusLabel.text = "Location access denied. You can still search manually."
        case .restricted:
            statusLabel.text = "Location access is restricted on this device."
        case .notDetermined:
            statusLabel.text = "Permission not requested"
        @unknown default:
            statusLabel.text = "Unknown permission state"
        }
    }
}

extension PermissionViewController: LocationServiceDelegate {
    func locationServiceDidUpdateAuthorization(_ service: LocationService) {
        updateStatus(service.authorizationStatus)
    }

    func locationService(_ service: LocationService, didUpdate location: CLLocation) {}
}

