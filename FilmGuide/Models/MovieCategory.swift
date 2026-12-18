//
//  MovieCategory.swift
//  FilmGuide
//

import Foundation

/// The lists on the main screen. Raw values match the segment indexes
/// of the segmented control under the search bar.
enum MovieCategory: Int, CaseIterable {
    case popular
    case topRated
    case nowPlaying
    case upcoming

    var displayName: String {
        switch self {
        case .popular: return "Популярные"
        case .topRated: return "Классика"
        case .nowPlaying: return "В кино"
        case .upcoming: return "Скоро"
        }
    }

    /// The TMDB endpoint path for this list.
    var path: String {
        switch self {
        case .popular: return "/movie/popular"
        case .topRated: return "/discover/movie"
        case .nowPlaying: return "/movie/now_playing"
        case .upcoming: return "/movie/upcoming"
        }
    }

    /// Extra query parameters. "Классика": the best-rated films up to 2005
    /// with at least 5000 votes (`/movie/top_rated` mixes in little-known new films).
    var parameters: [String: String] {
        switch self {
        case .topRated:
            return [
                "sort_by": "vote_average.desc",
                "vote_count.gte": "5000",
                "primary_release_date.lte": "2005-12-31"
            ]
        case .popular, .nowPlaying, .upcoming:
            return [:]
        }
    }
}

/// What a page of movies is requested for: a category or a search query.
enum MovieListSource: Equatable {
    case category(MovieCategory)
    case search(query: String)
}

/// One page of a TMDB list response.
struct MoviePage: Decodable {
    let page: Int
    let results: [Movie]
    let totalPages: Int

    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
    }
}
