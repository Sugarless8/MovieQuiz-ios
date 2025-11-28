import UIKit

final class MovieQuizViewController: UIViewController, QuestionFactoryDelegate {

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
        if isCorrect {correctAnswers += 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {[weak self] in
            self?.showNextQuestionOrResults()
        }
    }
    
    private func showResult(result: QuizResultsViewModel) {
        let alert = UIAlertController(
            title: result.title,
            message: result.text,
            preferredStyle: .alert)
        
        let action = UIAlertAction(title: result.buttonText, style: .default) {[weak self] _ in
            guard let self else { return }
            self.currentQuestionIndex = 0
            self.correctAnswers = 0
            self.questionFactory?.requestNextQuestion()
        }
        alert.addAction(action)
        present(alert, animated: true)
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
    
    @IBOutlet private var questionLabel: UILabel!
    @IBOutlet private var indexOfQuestion: UILabel!
    @IBOutlet private var questionRating: UILabel!
    @IBOutlet private var filmImage: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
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
        
    @IBAction private func positiveAnswer(_ sender: Any) {
        guard let currentQuestion else { return }
        showAnswerResult(isCorrect: currentQuestion.correctAnswer == true)
    }
    @IBAction private func negativeAnswer(_ sender: Any) {
        guard let currentQuestion = currentQuestion else { return }
        showAnswerResult(isCorrect: currentQuestion.correctAnswer == false)
    }
}

