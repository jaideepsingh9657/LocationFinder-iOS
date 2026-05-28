import Foundation

final class FavoritesViewModel {
    private let favoritesStore: FavoritesStore

    private(set) var favorites: [Place] = []

    init(favoritesStore: FavoritesStore) {
        self.favoritesStore = favoritesStore
    }

    func loadFavorites() {
        favorites = favoritesStore.loadFavorites()
    }

    func deleteFavorite(at index: Int) {
        let place = favorites[index]
        favoritesStore.delete(place)
        favorites.remove(at: index)
    }
}

