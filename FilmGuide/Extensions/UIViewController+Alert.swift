//
//  UIViewController+Alert.swift
//  FilmGuide
//

import UIKit

extension UIViewController {

    /// Shows a simple alert with an OK button (a modal presentation).
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
