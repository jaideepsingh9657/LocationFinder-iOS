import CoreLocation
import Foundation

final class SearchViewModel {
    var onResultsUpdated: (([Place]) -> Void)?
    var onLoadingChanged: ((Bool) -> Void)?
    var onError: ((String) -> Void)?

    private let coordinate: CLLocationCoordinate2D?
    private let placeSearchService: PlaceSearchServicing
    private let debouncer = Debouncer(delay: 0.4)

    private(set) var results: [Place] = []
    private(set) var recentSearches: [String] = ["Coffee", "Hospital", "Airport"]
    private(set) var currentQuery = ""

    var isShowingRecentSearches: Bool {
        currentQuery.isEmpty && results.isEmpty
    }

    init(coordinate: CLLocationCoordinate2D?, placeSearchService: PlaceSearchServicing) {
        self.coordinate = coordinate
        self.placeSearchService = placeSearchService
    }

    func search(query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        currentQuery = trimmedQuery

        guard trimmedQuery.isEmpty == false else {
            results = []
            onResultsUpdated?([])
            return
        }

        onLoadingChanged?(true)
        debouncer.schedule { [weak self] in
            self?.performSearch(query: trimmedQuery)
        }
    }

    private func performSearch(query: String) {
        guard let coordinate else {
            onLoadingChanged?(false)
            onError?("Current location is not available yet. Allow location access and set a simulator location.")
            return
        }

        placeSearchService.searchPlaces(query: query, near: coordinate) { [weak self] result in
            DispatchQueue.main.async {
                self?.onLoadingChanged?(false)

                switch result {
                case .success(let places):
                    self?.results = places
                    self?.saveRecentSearch(query)
                    self?.onResultsUpdated?(places)
                case .failure(let error):
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }

    private func saveRecentSearch(_ query: String) {
        guard recentSearches.contains(query) == false else { return }
        recentSearches.insert(query, at: 0)
        recentSearches = Array(recentSearches.prefix(5))
    }
}

