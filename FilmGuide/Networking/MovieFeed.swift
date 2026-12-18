//
//  MovieFeed.swift
//  FilmGuide
//

import Foundation

/// The movies of the main list, page by page (TMDB gives 20 movies a page).
/// Keeps the paging state out of the view controller.
///
/// A class: it holds changing state (pages, loading flag) that the
/// view controller and the network callbacks must share.
final class MovieFeed {

    // MARK: - Properties

    private let service: MovieServicing

    private(set) var source: MovieListSource = .category(.popular)
    private(set) var movies: [Movie] = []

    private var currentPage = 0
    private var totalPages = 1
    private(set) var isLoading = false

    /// Grows with every new request, so an answer to an old request
    /// (for example, a previous category) is ignored.
    private var requestToken = 0

    var canLoadMore: Bool { !isLoading && currentPage < totalPages }

    // MARK: - Init

    init(service: MovieServicing) {
        self.service = service
    }

    // MARK: - Loading

    /// Starts again from page 1 of `source`.
    func reload(source: MovieListSource, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        self.source = source
        movies = []
        currentPage = 0
        totalPages = 1
        loadPage(1, completion: completion)
    }

    /// Loads the next page and appends it to `movies`.
    func loadNextPage(completion: @escaping (Result<Void, NetworkError>) -> Void) {
        guard canLoadMore else { return }
        loadPage(currentPage + 1, completion: completion)
    }

    private func loadPage(_ page: Int, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        isLoading = true
        requestToken += 1
        let token = requestToken

        service.fetchMovies(from: source, page: page) { [weak self] result in
            guard let self = self, token == self.requestToken else { return }
            self.isLoading = false

            switch result {
            case .success(let moviePage):
                self.currentPage = moviePage.page
                self.totalPages = moviePage.totalPages
                // The same movie can move between pages while paging; skip repeats.
                let knownIDs = Set(self.movies.map(\.id))
                self.movies += moviePage.results.filter { !knownIDs.contains($0.id) }
                completion(.success(()))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
