//
//  MovieDetails.swift
//  FilmGuide
//

import Foundation

/// Extra data for the detail screen: `GET /movie/{id}?append_to_response=credits`.
/// Lists do not contain runtime, tagline or the director, so they are loaded separately.
struct MovieDetails: Decodable {

    let runtime: Int?
    let tagline: String?
    let genres: [Genre]
    let credits: Credits?

    struct Credits: Decodable {
        let crew: [CrewMember]
    }

    struct CrewMember: Decodable {
        let name: String
        let job: String
    }
}

// MARK: - Computed properties

extension MovieDetails {

    var director: String? {
        credits?.crew.first { $0.job == "Director" }?.name
    }

    /// "2 ч 49 мин", or nil when the runtime is unknown.
    var formattedRuntime: String? {
        guard let runtime = runtime, runtime > 0 else { return nil }
        let hours = runtime / 60
        let minutes = runtime % 60
        return hours > 0 ? "\(hours) ч \(minutes) мин" : "\(minutes) мин"
    }

    /// TMDB already puts Russian taglines in «quotes», so the text is shown as is.
    var taglineText: String? {
        guard let tagline = tagline, !tagline.isEmpty else { return nil }
        return tagline
    }
}
