//
//  TMDBConfiguration.swift
//  FilmGuide
//

import Foundation

/// Addresses and the API key for TMDB (https://developer.themoviedb.org/docs).
enum TMDBConfiguration {

    static let baseURL = "https://api.themoviedb.org/3"
    static let language = "ru-RU"

    private static let imageBaseURL = "https://image.tmdb.org/t/p/"

    /// Image widths offered by TMDB that the app uses.
    enum ImageSize: String {
        case poster = "w342"
        case backdrop = "w780"
    }

    /// The key is not in the code: Config/Secrets.xcconfig → build setting
    /// TMDB_API_KEY → Info.plist key "TMDBAPIKey" → read here at run time.
    static var apiKey: String? {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "TMDBAPIKey") as? String else {
            return nil
        }
        let trimmed = key.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? nil : trimmed
    }

    static func imageURL(path: String?, size: ImageSize) -> URL? {
        guard let path = path else { return nil }
        return URL(string: imageBaseURL + size.rawValue + path)
    }
}
