//
//  StatisticService.swift
//  MovieQuiz
//
//  Created by Дмитрий Пахомов on 05.12.2025.
//

import Foundation

final class StatisticService: StatisticServiceProtocol {

    private enum Keys: String {
        case gamesCount
        case bestGameCorrect
        case bestGameTotal
        case bestGameDate
        case totalCorrectAnswers
        case totalQuestionsAsked
        case totalAccuracy
    }

    private let storage: UserDefaults = .standard

    // MARK: - Простой счётчик игр
    var gamesCount: Int {
        get { storage.integer(forKey: Keys.gamesCount.rawValue) }
        set { storage.set(newValue, forKey: Keys.gamesCount.rawValue) }
    }

    // MARK: - Лучший результат
    var bestGame: GameResult {
        get {
            let correct = storage.integer(forKey: Keys.bestGameCorrect.rawValue)
            let total = storage.integer(forKey: Keys.bestGameTotal.rawValue)
            let date = storage.object(forKey: Keys.bestGameDate.rawValue) as? Date ?? Date()

            return GameResult(correct: correct, total: total, date: date)
        }
        set {
            storage.set(newValue.correct, forKey: Keys.bestGameCorrect.rawValue)
            storage.set(newValue.total, forKey: Keys.bestGameTotal.rawValue)
            storage.set(newValue.date, forKey: Keys.bestGameDate.rawValue)
        }
    }

    // MARK: - Средняя точность
    var totalAccuracy: Double {
        get { storage.double(forKey: Keys.totalAccuracy.rawValue) }
        set { storage.set(newValue, forKey: Keys.totalAccuracy.rawValue) }
    }

    // MARK: - Промежуточные значения
    private var totalCorrectAnswers: Int {
        get { storage.integer(forKey: Keys.totalCorrectAnswers.rawValue) }
        set { storage.set(newValue, forKey: Keys.totalCorrectAnswers.rawValue) }
    }

    private var totalQuestionsAsked: Int {
        get { storage.integer(forKey: Keys.totalQuestionsAsked.rawValue) }
        set { storage.set(newValue, forKey: Keys.totalQuestionsAsked.rawValue) }
    }

    // MARK: - Сохранение результатов
    func store(correct count: Int, total amount: Int) {

        gamesCount += 1

        // сохраняем лучший результат
        let newGame = GameResult(correct: count, total: amount, date: Date())
        if newGame.correct > bestGame.correct {
            bestGame = newGame
        }

        // обновляем суммы по всем играм
        totalCorrectAnswers += count
        totalQuestionsAsked += amount

        // пересчитываем точность в процентах
        totalAccuracy = totalQuestionsAsked == 0
            ? 0
            : (Double(totalCorrectAnswers) / Double(totalQuestionsAsked)) * 100
    }
}
