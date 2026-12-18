//
//  FavoritesStore.swift
//  FilmGuide
//

import Foundation

/// Keeps the user's favorite movies in UserDefaults.
///
/// A class, not a struct: every screen must see the same favorites,
/// so there is one shared instance with its own identity (`shared`).
final class FavoritesStore {

    // MARK: - Shared instance

    static let shared = FavoritesStore()

    // MARK: - Properties

    private let defaults: UserDefaults
    private let storageKey = "favoriteMovies"

    /// Favorites in the order they were added.
    private(set) var movies: [Movie] = []

    // MARK: - Init

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        movies = loadMovies()
    }

    // MARK: - Public API

    func isFavorite(_ movie: Movie) -> Bool {
        movies.contains { $0.id == movie.id }
    }

    /// Adds the movie, or removes it if it is already a favorite.
    /// Returns `true` when the movie is a favorite after the call.
    @discardableResult
    func toggle(_ movie: Movie) -> Bool {
        if isFavorite(movie) {
            remove(movie)
            return false
        }
        movies.append(movie)
        save()
        return true
    }

    func remove(_ movie: Movie) {
        movies.removeAll { $0.id == movie.id }
        save()
    }

    // MARK: - Persistence

    private func loadMovies() -> [Movie] {
        guard let data = defaults.data(forKey: storageKey) else { return [] }
        return (try? JSONDecoder().decode([Movie].self, from: data)) ?? []
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(movies) else { return }
        defaults.set(data, forKey: storageKey)
    }
}
