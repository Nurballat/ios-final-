//
//  NetworkError.swift
//  FilmGuide
//

import Foundation

/// Everything that can go wrong while loading data, with a message for the user.
enum NetworkError: Error {
    case missingAPIKey
    case invalidURL
    case noConnection
    case transport(Error)
    case badStatus(code: Int)
    case noData
    case decoding(Error)

    var userMessage: String {
        switch self {
        case .missingAPIKey:
            return "Не найден API-ключ TMDB. Вставьте его в Config/Secrets.xcconfig и пересоберите приложение."
        case .invalidURL:
            return "Неверный адрес запроса."
        case .noConnection:
            return "Нет подключения к интернету. Проверьте сеть и попробуйте снова."
        case .transport(let error):
            return "Не удалось загрузить данные: \(error.localizedDescription)"
        case .badStatus(let code) where code == 401:
            return "TMDB не принял API-ключ. Проверьте ключ в Config/Secrets.xcconfig."
        case .badStatus(let code):
            return "Сервер ответил с ошибкой (код \(code))."
        case .noData:
            return "Сервер не вернул данные."
        case .decoding:
            return "Не удалось прочитать ответ сервера."
        }
    }
}
