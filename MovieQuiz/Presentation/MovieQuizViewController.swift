import UIKit

final class MovieQuizViewController: UIViewController, QuestionFactoryDelegate {
    
    private var isAnswering = false
    private var statisticService: StatisticServiceProtocol = StatisticService()
    private var alertPresenter = AlertPresenter()
    private var currentQuestionIndex = 0
    private var correctAnswers = 0
    private let definingBorderColor: (Bool) -> CGColor = {
        $0 ? UIColor.ypGreen.cgColor : UIColor.ypRed.cgColor
    }
    
    private let questionsAmount: Int = 10
    private var questionFactory: QuestionFactoryProtocol?
    private var currentQuestion: QuizQuestion?
    
    private func convert(model: QuizQuestion) -> QuizStepViewModel {
        return QuizStepViewModel(
            image: UIImage(named: model.image) ?? UIImage(),
            text: model.text,
            questionNumber: "\(currentQuestionIndex + 1)/\(questionsAmount)"
        )
    }
    
    private func show(quiz: QuizStepViewModel) {
        filmImage.image = quiz.image
        questionRating.text = quiz.text
        indexOfQuestion.text = quiz.questionNumber
        filmImage.layer.cornerRadius = 20
        filmImage.layer.masksToBounds = true
        filmImage.layer.borderWidth = 0
        filmImage.layer.borderColor = UIColor.clear.cgColor
    }
    
    private func showAnswerResult(isCorrect: Bool) {
        filmImage.layer.borderWidth = 8
        filmImage.layer.cornerRadius = 20
        filmImage.layer.borderColor = definingBorderColor(isCorrect)
        if isCorrect { correctAnswers += 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.showNextQuestionOrResults()
            self?.isAnswering = false
        }
    }
    
    private func makeResultsMessage() -> String {
        return """
        Ваш результат: \(correctAnswers)/\(questionsAmount)
        Количество сыгранных квизов: \(statisticService.gamesCount)
        Рекорд: \(statisticService.bestGame.correct)/\(statisticService.bestGame.total) (\(statisticService.bestGame.date.dateTimeString))
        Средняя точность: \(String(format: "%.2f", statisticService.totalAccuracy))%
        """
    }
    
    private func restartGame() {
        currentQuestionIndex = 0
        correctAnswers = 0
        filmImage.layer.borderWidth = 0
        questionFactory?.requestNextQuestion()
    }
    
    private func showResult(result: QuizResultsViewModel) {
        statisticService.store(correct: correctAnswers, total: questionsAmount)
        let message = makeResultsMessage()
        let model = AlertModel(title: result.title, message: message, buttonText: result.buttonText) { [weak self] in
            self?.restartGame()
        }
        
        alertPresenter.show(in: self, model: model)
        
    }
    
    private func showNextQuestionOrResults() {
        if currentQuestionIndex == questionsAmount - 1 {
            let text = correctAnswers == questionsAmount ?
                        "Поздравляем, вы ответили на 10 из 10!" :
                        "Вы ответили на \(correctAnswers) из \(questionsAmount), попробуйте ещё раз!"
            let viewModel = QuizResultsViewModel(
                title: "Этот раунд окончен!",
                text: text,
                buttonText: "Сыграть ещё раз")
            showResult(result: viewModel)
        } else {
            currentQuestionIndex += 1
            questionFactory?.requestNextQuestion()
        }
    }
    // MARK: - Outlets
    
    @IBOutlet private var questionLabel: UILabel!
    @IBOutlet private var indexOfQuestion: UILabel!
    @IBOutlet private var questionRating: UILabel!
    @IBOutlet private var filmImage: UIImageView!
    
    // MARK: - viewDidLoad
    
    override func viewDidLoad() {
        super.viewDidLoad()
        statisticService = StatisticService()
        let factory = QuestionFactory()
        factory.delegate = self
        questionFactory = factory
        questionFactory?.requestNextQuestion()
    }
    // MARK: - QuestionFactoryDelegate

    func didReceiveNextQuestion(question: QuizQuestion?) {
        guard let question else { return }

        currentQuestion = question
        let viewModel = convert(model: question)
        DispatchQueue.main.async { [weak self] in
            self?.show(quiz: viewModel)
        }
    }
        
    // MARK: - Buttons
    
    @IBAction private func positiveAnswer(_ sender: Any) {
        guard let currentQuestion, !isAnswering else { return }
        isAnswering = true
        showAnswerResult(isCorrect: currentQuestion.correctAnswer == true)
    }
    @IBAction private func negativeAnswer(_ sender: Any) {
        guard let currentQuestion, !isAnswering else { return }
        isAnswering = true
        showAnswerResult(isCorrect: currentQuestion.correctAnswer == false)
    }
}
