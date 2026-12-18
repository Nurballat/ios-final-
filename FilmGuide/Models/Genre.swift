//
//  Genre.swift
//  FilmGuide
//

import Foundation

/// A TMDB genre: `{ "id": 28, "name": "боевик" }`.
struct Genre: Codable, Hashable {
    let id: Int
    let name: String

    /// TMDB sends Russian genre names in lower case ("боевик"); show "Боевик".
    var displayName: String {
        name.prefix(1).uppercased() + name.dropFirst()
    }
}

/// Response of `GET /genre/movie/list`.
struct GenreListResponse: Decodable {
    let genres: [Genre]
}
