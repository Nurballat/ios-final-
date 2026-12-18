//
//  SortViewController.swift
//  FilmGuide
//

import UIKit

/// The custom delegate protocol: how the sort screen sends its result back.
/// `AnyObject` so the delegate property can be `weak` (no retain cycle).
protocol SortViewControllerDelegate: AnyObject {
    func sortViewController(_ controller: SortViewController, didApply settings: SortSettings)
    func sortViewControllerDidCancel(_ controller: SortViewController)
}

/// Screen 3: sort and filter settings. Shown modally from the movie list.
final class SortViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var fieldSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var ascendingSwitch: UISwitch!
    @IBOutlet private weak var minimumRatingSlider: UISlider!
    @IBOutlet private weak var minimumRatingLabel: UILabel!
    @IBOutlet private weak var genreButton: UIButton!
    @IBOutlet private weak var previewLabel: UILabel!

    // MARK: - Input / output

    /// Passed forward by the list.
    var initialSettings = SortSettings.standard

    weak var delegate: SortViewControllerDelegate?

    // MARK: - Properties

    /// The settings as the user edits them; sent back only on "Применить".
    private var settings = SortSettings.standard {
        didSet { updatePreview() }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        configureSegments()
        genreButton.showsMenuAsPrimaryAction = true
        settings = initialSettings
        showSettings()
    }

    // MARK: - Setup

    private func configureSegments() {
        fieldSegmentedControl.removeAllSegments()
        for field in SortField.allCases {
            fieldSegmentedControl.insertSegment(
                withTitle: field.displayName,
                at: field.rawValue,
                animated: false
            )
        }
    }

    private func showSettings() {
        fieldSegmentedControl.selectedSegmentIndex = settings.field.rawValue
        ascendingSwitch.isOn = settings.isAscending
        minimumRatingSlider.value = Float(settings.minimumRating)
        updatePreview()
    }

    private func updatePreview() {
        minimumRatingLabel.text = settings.minimumRating > 0 ? String(format: "от %.1f", settings.minimumRating) : "любой"
        previewLabel.text = "Будет применено: \(settings.summary)"
        updateGenreMenu()
    }

    /// The genre button opens a menu: "Все жанры" plus every genre loaded from TMDB.
    /// The current choice is checked and shown as the button title.
    private func updateGenreMenu() {
        let genres = GenreCatalog.shared.genres
        genreButton.isEnabled = !genres.isEmpty
        let allGenresAction = UIAction(
            title: "Все жанры",
            state: settings.genre == nil ? .on : .off
        ) { [weak self] _ in
            self?.settings.genre = nil
        }
        let genreActions = genres.map { genre in
            UIAction(title: genre.displayName, state: settings.genre == genre ? .on : .off) { [weak self] _ in
                self?.settings.genre = genre
            }
        }
        genreButton.menu = UIMenu(children: [allGenresAction] + genreActions)
        genreButton.configuration?.title = settings.genre?.displayName ?? "Все жанры"
    }

    // MARK: - Actions

    @IBAction private func fieldChanged(_ sender: UISegmentedControl) {
        settings.field = SortField(rawValue: sender.selectedSegmentIndex) ?? .popularity
    }

    @IBAction private func ascendingChanged(_ sender: UISwitch) {
        settings.isAscending = sender.isOn
    }

    @IBAction private func minimumRatingChanged(_ sender: UISlider) {
        // Step of 0.5: 0, 0.5, 1.0, ... 10.
        let rounded = (sender.value * 2).rounded() / 2
        sender.value = rounded
        settings.minimumRating = Double(rounded)
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        settings = .standard
        showSettings()
    }

    @IBAction private func applyTapped(_ sender: UIButton) {
        delegate?.sortViewController(self, didApply: settings)
    }

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        delegate?.sortViewControllerDidCancel(self)
    }
}
