import Foundation

final class FavoritesStore {
    private enum Constants {
        static let favoritesKey = "locationDetector.favorite.places"
    }

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func loadFavorites() -> [Place] {
        guard let data = userDefaults.data(forKey: Constants.favoritesKey) else {
            return []
        }

        return (try? JSONDecoder().decode([Place].self, from: data)) ?? []
    }

    func save(_ place: Place) {
        var favorites = loadFavorites()

        guard favorites.contains(place) == false else { return }
        favorites.append(place)
        persist(favorites)
    }

    func delete(_ place: Place) {
        let favorites = loadFavorites().filter { $0.id != place.id }
        persist(favorites)
    }

    private func persist(_ favorites: [Place]) {
        guard let data = try? JSONEncoder().encode(favorites) else { return }
        userDefaults.set(data, forKey: Constants.favoritesKey)
    }
}

