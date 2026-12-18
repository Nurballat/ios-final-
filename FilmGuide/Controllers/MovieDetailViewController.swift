//
//  MovieDetailViewController.swift
//  FilmGuide
//

import UIKit

/// Screen 2: everything about one movie. Opened with a push from a list.
/// Shows the list data at once, then loads runtime, director and tagline.
final class MovieDetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var bannerImageView: UIImageView!
    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var originalTitleLabel: UILabel!
    @IBOutlet private weak var genresLabel: UILabel!
    @IBOutlet private weak var yearAndRuntimeLabel: UILabel!
    @IBOutlet private weak var scoreLabel: UILabel!
    @IBOutlet private weak var detailsActivityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var directorLabel: UILabel!
    @IBOutlet private weak var taglineLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!

    // MARK: - Input / output

    /// Passed forward by the list before the push.
    var movie: Movie?

    /// Passed back to the list when the favorite state changes.
    var onFavoriteChanged: ((Movie) -> Void)?

    // MARK: - Properties

    private let favoritesStore = FavoritesStore.shared
    private let movieService: MovieServicing = MovieServiceFactory.makeService()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        posterImageView.layer.cornerRadius = 8
        showMovie()
        loadDetails()
    }

    // MARK: - UI

    private func showMovie() {
        guard let movie = movie else {
            titleLabel.text = "Фильм не найден"
            favoriteButton.isEnabled = false
            return
        }
        navigationItem.title = movie.title
        titleLabel.text = movie.title
        originalTitleLabel.text = movie.originalTitleIfDifferent
        originalTitleLabel.isHidden = movie.originalTitleIfDifferent == nil
        genresLabel.text = GenreCatalog.shared.text(for: movie.genreIDs)
        yearAndRuntimeLabel.text = movie.yearText
        scoreLabel.text = "TMDB: \(movie.ratingWithVotesText)"
        scoreLabel.textColor = UIColor.ratingColor(for: movie.voteAverage)
        directorLabel.isHidden = true
        taglineLabel.isHidden = true
        descriptionLabel.text = movie.overviewText
        bannerImageView.setPoster(from: movie.backdropURL ?? movie.posterURL)
        posterImageView.setPoster(from: movie.posterURL)
        updateFavoriteButton(isFavorite: favoritesStore.isFavorite(movie))
    }

    private func loadDetails() {
        guard let movie = movie else { return }
        detailsActivityIndicator.startAnimating()

        movieService.fetchDetails(movieID: movie.id) { [weak self] result in
            guard let self = self else { return }
            self.detailsActivityIndicator.stopAnimating()

            switch result {
            case .success(let details):
                self.show(details, for: movie)
            case .failure:
                // The main data is already on screen; just say the extras are missing.
                self.directorLabel.text = "Не удалось загрузить подробности."
                self.directorLabel.isHidden = false
            }
        }
    }

    private func show(_ details: MovieDetails, for movie: Movie) {
        if let runtime = details.formattedRuntime {
            yearAndRuntimeLabel.text = "\(movie.yearText) · \(runtime)"
        }
        if !details.genres.isEmpty {
            genresLabel.text = details.genres.map(\.displayName).joined(separator: ", ")
        }
        if let director = details.director {
            directorLabel.text = "Режиссёр: \(director)"
            directorLabel.isHidden = false
        }
        if let tagline = details.taglineText {
            taglineLabel.text = tagline
            taglineLabel.isHidden = false
        }
    }

    private func updateFavoriteButton(isFavorite: Bool) {
        let title = isFavorite ? "В избранном" : "Добавить в избранное"
        let iconName = isFavorite ? "heart.fill" : "heart"
        favoriteButton.setTitle(title, for: .normal)
        favoriteButton.setImage(UIImage(systemName: iconName), for: .normal)
    }

    // MARK: - Actions

    @IBAction private func favoriteTapped(_ sender: UIButton) {
        guard let movie = movie else { return }
        let isFavorite = favoritesStore.toggle(movie)
        updateFavoriteButton(isFavorite: isFavorite)
        onFavoriteChanged?(movie)
    }

    @IBAction private func shareTapped(_ sender: UIBarButtonItem) {
        guard let movie = movie else { return }
        let text = "\(movie.title) (\(movie.yearText)), \(movie.ratingText) на TMDB"
        let activityController = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        activityController.popoverPresentationController?.barButtonItem = sender
        present(activityController, animated: true)
    }
}
