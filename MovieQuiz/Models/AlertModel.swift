//
//  AlertModel.swift
//  MovieQuiz
//
//  Created by Дмитрий Пахомов on 29.11.2025.
//

struct AlertModel {
    var title: String
    var message: String
    var buttonText: String
    var completion: () -> Void
}
