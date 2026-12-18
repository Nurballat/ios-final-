//
//  GenreCatalog.swift
//  FilmGuide
//

import Foundation

/// Genre names by id. TMDB sends only `genre_ids` in lists,
/// so the names are loaded once (`/genre/movie/list`) and kept here.
///
/// A class with a shared instance: the list, the favorites, the cells and
/// the sort screen all need the same loaded genres.
final class GenreCatalog {

    static let shared = GenreCatalog()

    /// The dictionary used to turn ids into names.
    private var namesByID: [Int: Genre] = [:]

    /// All genres, sorted by name, for the sort screen menu.
    var genres: [Genre] {
        namesByID.values.sorted { $0.name < $1.name }
    }

    var isLoaded: Bool { !namesByID.isEmpty }

    func update(with genres: [Genre]) {
        namesByID = Dictionary(uniqueKeysWithValues: genres.map { ($0.id, $0) })
    }

    /// "Драма, Комедия", or a placeholder when nothing is known.
    func text(for ids: [Int]) -> String {
        let names = ids.compactMap { namesByID[$0]?.displayName }
        return names.isEmpty ? "Жанр не указан" : names.joined(separator: ", ")
    }
}
