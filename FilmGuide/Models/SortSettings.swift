//
//  SortSettings.swift
//  FilmGuide
//

import Foundation

/// What the list is sorted by. Raw values match the segment indexes
/// of the segmented control on the sort screen.
enum SortField: Int, CaseIterable {
    case popularity
    case rating
    case year
    case title

    var displayName: String {
        switch self {
        case .popularity: return "Популярность"
        case .rating: return "Рейтинг"
        case .year: return "Год"
        case .title: return "Название"
        }
    }
}

/// The choice made on the sort screen and sent back to the list.
struct SortSettings: Equatable {

    var field: SortField = .popularity
    var isAscending = false
    /// Minimum TMDB rating, 0...10 with a step of 0.5.
    var minimumRating = 0.0
    /// `nil` means "all genres".
    var genre: Genre?

    static let standard = SortSettings()

    var isStandard: Bool { self == .standard }

    /// "Рейтинг ↓, от 7.5, Драма"
    var summary: String {
        let arrow = isAscending ? "↑" : "↓"
        var parts = ["\(field.displayName) \(arrow)"]
        if minimumRating > 0 {
            parts.append(String(format: "от %.1f", minimumRating))
        }
        if let genre = genre {
            parts.append(genre.displayName)
        }
        return parts.joined(separator: ", ")
    }

    // MARK: - Applying

    func apply(to movies: [Movie]) -> [Movie] {
        let filtered = movies.filter { movie in
            let matchesGenre = genre.map { movie.genreIDs.contains($0.id) } ?? true
            return movie.voteAverage >= minimumRating && matchesGenre
        }
        return filtered.sorted { lhs, rhs in
            // Descending order is the same rule with the arguments swapped.
            isAscending
                ? Self.isOrderedBefore(lhs, rhs, by: field)
                : Self.isOrderedBefore(rhs, lhs, by: field)
        }
    }

    private static func isOrderedBefore(_ lhs: Movie, _ rhs: Movie, by field: SortField) -> Bool {
        switch field {
        case .popularity:
            return lhs.popularity < rhs.popularity
        case .rating:
            return lhs.voteAverage < rhs.voteAverage
        case .year:
            return (lhs.year ?? 0) < (rhs.year ?? 0)
        case .title:
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
        }
    }
}
