import CoreLocation
import UIKit

final class AppCoordinator: Coordinator {
    let navigationController: UINavigationController

    private let locationService = LocationService()
    private let placeSearchService = PlaceSearchService()
    private let favoritesStore = FavoritesStore()

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func start() {
        let viewController = SplashViewController()
        viewController.onFinish = { [weak self] in
            self?.showPermission()
        }
        navigationController.setViewControllers([viewController], animated: false)
    }

    private func showPermission() {
        let viewController = PermissionViewController(locationService: locationService)
        viewController.onContinue = { [weak self] in
            self?.showHome()
        }
        navigationController.setViewControllers([viewController], animated: true)
    }

    private func showHome() {
        let viewModel = HomeViewModel(
            locationService: locationService,
            placeSearchService: placeSearchService
        )
        let viewController = HomeViewController(viewModel: viewModel)

        viewController.onPlaceSelected = { [weak self] place in
            self?.showDetails(for: place)
        }
        viewController.onSearchTapped = { [weak self] coordinate in
            self?.showSearch(near: coordinate)
        }
        viewController.onFavoritesTapped = { [weak self] in
            self?.showFavorites()
        }

        navigationController.setViewControllers([viewController], animated: true)
    }

    private func showSearch(near coordinate: CLLocationCoordinate2D?) {
        let viewModel = SearchViewModel(
            coordinate: coordinate,
            placeSearchService: placeSearchService
        )
        let viewController = SearchViewController(viewModel: viewModel)
        viewController.onPlaceSelected = { [weak self] place in
            self?.navigationController.popViewController(animated: true)
            self?.showDetails(for: place)
        }
        navigationController.pushViewController(viewController, animated: true)
    }

    private func showDetails(for place: Place) {
        let viewModel = PlaceDetailsViewModel(place: place, favoritesStore: favoritesStore)
        let viewController = PlaceDetailsViewController(viewModel: viewModel)
        viewController.onRouteTapped = { [weak self] destination in
            self?.showRoute(to: destination)
        }
        navigationController.pushViewController(viewController, animated: true)
    }

    private func showRoute(to destination: Place) {
        let viewModel = RouteViewModel(
            destination: destination,
            sourceCoordinate: locationService.currentLocation?.coordinate
        )
        let viewController = RouteViewController(viewModel: viewModel)
        navigationController.pushViewController(viewController, animated: true)
    }

    private func showFavorites() {
        let viewModel = FavoritesViewModel(favoritesStore: favoritesStore)
        let viewController = FavoritesViewController(viewModel: viewModel)
        viewController.onPlaceSelected = { [weak self] place in
            self?.showDetails(for: place)
        }
        navigationController.pushViewController(viewController, animated: true)
    }
}

