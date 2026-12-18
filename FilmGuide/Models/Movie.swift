//
//  Movie.swift
//  FilmGuide
//

import Foundation

/// One movie as TMDB returns it in lists (`/movie/popular`, `/search/movie`, ...).
///
/// A struct: a movie is plain data with no identity of its own,
/// so it is copied by value and compared by its fields.
struct Movie: Codable, Hashable {

    // MARK: - Stored properties (as the API sends them)

    let id: Int
    let title: String
    let originalTitle: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    /// "2014-11-05", or an empty string when unknown.
    let releaseDate: String?
    /// Average user rating, 0...10.
    let voteAverage: Double
    let voteCount: Int
    let popularity: Double
    let genreIDs: [Int]

    // MARK: - CodingKeys (API uses snake_case and other names)

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case overview
        case popularity
        case originalTitle = "original_title"
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case genreIDs = "genre_ids"
    }
}

// MARK: - Computed properties

extension Movie {

    /// 2014, or nil when the release date is unknown.
    var year: Int? {
        guard let releaseDate = releaseDate, releaseDate.count >= 4 else { return nil }
        return Int(releaseDate.prefix(4))
    }

    var yearText: String {
        year.map(String.init) ?? "Год неизвестен"
    }

    /// The original title only when it differs from the localized one.
    var originalTitleIfDifferent: String? {
        originalTitle == title ? nil : originalTitle
    }

    var ratingText: String {
        String(format: "★ %.1f", voteAverage)
    }

    /// "★ 8.4 · 35 412 голосов"
    var ratingWithVotesText: String {
        "\(ratingText) · \(voteCount.formatted()) голосов"
    }

    var overviewText: String {
        overview.isEmpty ? "Описание пока отсутствует." : overview
    }

    var posterURL: URL? { TMDBConfiguration.imageURL(path: posterPath, size: .poster) }
    var backdropURL: URL? { TMDBConfiguration.imageURL(path: backdropPath, size: .backdrop) }
}
