//
//  MovieService.swift
//  FilmGuide
//

import Foundation

/// Where the screens get their data from.
/// View controllers depend on this protocol, not on URLSession.
protocol MovieServicing {
    func fetchMovies(
        from source: MovieListSource,
        page: Int,
        completion: @escaping (Result<MoviePage, NetworkError>) -> Void
    )
    func fetchDetails(movieID: Int, completion: @escaping (Result<MovieDetails, NetworkError>) -> Void)
    func fetchGenres(completion: @escaping (Result<[Genre], NetworkError>) -> Void)
}

// MARK: - Real service

/// Loads movies from TMDB.
struct TMDBMovieService: MovieServicing {

    private let client: APIClient

    init(client: APIClient = APIClient()) {
        self.client = client
    }

    func fetchMovies(
        from source: MovieListSource,
        page: Int,
        completion: @escaping (Result<MoviePage, NetworkError>) -> Void
    ) {
        switch source {
        case .category(let category):
            let parameters = category.parameters.merging(["page": "\(page)"]) { _, new in new }
            request(category.path, parameters: parameters, completion: completion)
        case .search(let query):
            request("/search/movie", parameters: ["query": query, "page": "\(page)"], completion: completion)
        }
    }

    func fetchDetails(movieID: Int, completion: @escaping (Result<MovieDetails, NetworkError>) -> Void) {
        request("/movie/\(movieID)", parameters: ["append_to_response": "credits"], completion: completion)
    }

    func fetchGenres(completion: @escaping (Result<[Genre], NetworkError>) -> Void) {
        request("/genre/movie/list", parameters: [:]) { (result: Result<GenreListResponse, NetworkError>) in
            completion(result.map(\.genres))
        }
    }

    // MARK: - Private

    /// Builds the URL with the API key and the language, then loads and decodes it.
    private func request<T: Decodable>(
        _ path: String,
        parameters: [String: String],
        completion: @escaping (Result<T, NetworkError>) -> Void
    ) {
        guard let apiKey = TMDBConfiguration.apiKey else {
            completion(.failure(.missingAPIKey))
            return
        }
        var components = URLComponents(string: TMDBConfiguration.baseURL + path)
        let allParameters = parameters.merging(
            ["api_key": apiKey, "language": TMDBConfiguration.language]
        ) { current, _ in current }
        components?.queryItems = allParameters
            .sorted { $0.key < $1.key }
            .map { URLQueryItem(name: $0.key, value: $0.value) }

        guard let url = components?.url else {
            completion(.failure(.invalidURL))
            return
        }
        client.get(url, as: T.self, completion: completion)
    }
}

// MARK: - Mock service

/// Answers without the network after a delay, always with the same error
/// (or never, for a long delay). Used to show the loading and error states.
struct MockMovieService: MovieServicing {

    private let error: NetworkError
    private let delay: TimeInterval

    init(error: NetworkError, delay: TimeInterval = 1.5) {
        self.error = error
        self.delay = delay
    }

    func fetchMovies(
        from source: MovieListSource,
        page: Int,
        completion: @escaping (Result<MoviePage, NetworkError>) -> Void
    ) {
        fail(completion)
    }

    func fetchDetails(movieID: Int, completion: @escaping (Result<MovieDetails, NetworkError>) -> Void) {
        fail(completion)
    }

    func fetchGenres(completion: @escaping (Result<[Genre], NetworkError>) -> Void) {
        fail(completion)
    }

    private func fail<T>(_ completion: @escaping (Result<T, NetworkError>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [error] in
            completion(.failure(error))
        }
    }
}

// MARK: - Factory

/// Picks the service from the launch arguments set in the Xcode scheme:
/// `-mockError` shows the error state, `-slowLoading` keeps the spinner on screen.
enum MovieServiceFactory {

    static func makeService(arguments: [String] = ProcessInfo.processInfo.arguments) -> MovieServicing {
        if arguments.contains("-mockError") {
            return MockMovieService(error: .noConnection)
        }
        if arguments.contains("-slowLoading") {
            return MockMovieService(error: .noConnection, delay: 60)
        }
        return TMDBMovieService()
    }
}
