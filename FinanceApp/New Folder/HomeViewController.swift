import UIKit

// MARK: - Card Model (Financial Layer)

struct Card: Codable {
    let id: UUID
    var name: String
    var balance: Double
    var currency: String
    var type: CardType
    var cashbackRate: Double?
    var monthlyLimit: Double?
    var isMain: Bool
    var bank: BankType = .tbank
}

enum CardType: String, Codable {
    case debit
    case credit
    case savings

    var displayName: String {
        switch self {
        case .debit:
            return "Дебетовая"
        case .credit:
            return "Кредитная"
        case .savings:
            return "Накопительная"
        }
    }
}

enum BankType: String, Codable {
    case tbank = "Т-Банк"
    case alfa = "Альфа-Банк"
    case sber = "Сбербанк"
    case other = "Другое"

    var iconName: String {
        switch self {
        case .tbank: return "tbank"
        case .alfa: return "alfa"
        case .sber: return "sber"
        case .other: return "xbank"
        }
    }
}

// MARK: - Card Storage (Persistent Layer)


class HomeViewController: UIViewController, UITextFieldDelegate, UIPickerViewDelegate, UIPickerViewDataSource, UIGestureRecognizerDelegate {
    var username: String?
    
    private let categories = ["Еда", "Транспорт", "Развлечения", "Жилье", "Покупки", "Подарки", "Здоровье", "Другое"]
    private let incomeCategories = ["Зарплата", "Бонус", "Инвестиции", "Подарки", "Другое"]
    private var selectedCategory: String = "Еда"
    private let categoryPicker = UIPickerView()
    private var categoryTextField: UITextField?
    private var isCategoryChanged: Bool = false
    private var isPickingIncome: Bool = false
    
    private var isExpenseMenuOpen = false
    private var isIncomeMenuOpen = false
    
    private var userNameLabel: UILabel!
    private var avatarImageView: UIImageView!
    private var addExpenseButton: UIButton!
    private var addIncomeButton: UIButton!
    private var historyContainerView: UIView!
    private var historyLabel: UILabel!
    private var historyScrollView: UIScrollView!
    private var historyStackView: UIStackView!
    private var cardsContainerView: UIView!
    private var cardsStack: UIStackView!
    private var cardsCollectionView: UICollectionView!
    private var cardsFadeView: UIView?
    private var creditDebtView: UIView!
    private var creditBalanceLabel: UILabel!
    private var creditMinPaymentLabel: UILabel!
    private var creditProgressView: UIProgressView!
    private var creditDebtBaseline: Double?
    private func setupCardsFadeIfNeeded() {
        guard cardsFadeView == nil else { return }

        let fadeView = UIView()
        fadeView.isUserInteractionEnabled = false
        fadeView.backgroundColor = .clear
        fadeView.translatesAutoresizingMaskIntoConstraints = false

        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.35).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)

        fadeView.layer.addSublayer(gradient)

        cardsCollectionView.addSubview(fadeView)
        cardsFadeView = fadeView

        NSLayoutConstraint.activate([
            fadeView.topAnchor.constraint(equalTo: cardsCollectionView.topAnchor),
            fadeView.bottomAnchor.constraint(equalTo: cardsCollectionView.bottomAnchor),
            fadeView.trailingAnchor.constraint(equalTo: cardsCollectionView.trailingAnchor),
            fadeView.widthAnchor.constraint(equalToConstant: 50)
        ])

        DispatchQueue.main.async {
            fadeView.layoutIfNeeded()
            gradient.frame = fadeView.bounds
        }
    }
    private func rebuildCardBalances() {
        let transactions = TransactionStore.shared.get(for: todayKey())

        for i in cards.indices {
            let id = cards[i].id

            let income = transactions
                .filter { $0.cardId == id && $0.type == "income" }
                .reduce(0) { $0 + $1.amount }

            let expense = transactions
                .filter { $0.cardId == id && $0.type == "expense" }
                .reduce(0) { $0 + $1.amount }

            cards[i].balance = income - expense
        }

        saveCards()
    }
    private var cardsSubtitleLabel: UILabel!
    private let creditGradient = CAGradientLayer()
    
    private let cardsKey = "savedCards"
    private var cards: [Card] = []
    private var selectedCardId: UUID?
    private var allCardsDataSource: AllCardsDataSource?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "backgroundColor")
        userNameLabel = UILabel()
        userNameLabel.font = UIFont.boldSystemFont(ofSize: 21)
        userNameLabel.textColor = UIColor(named: "lime")
        userNameLabel.text = "Пользователь"
        let addExpenseButton = UIButton(type: .system)
        self.addExpenseButton = addExpenseButton
        
        addExpenseButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 22)
        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.filled()
            var container = AttributeContainer()
            container.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
            container.foregroundColor = .black
            
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .center
            
            var attributed = AttributedString("Добавить\nрасход")
            attributed.mergeAttributes(container)
            attributed.paragraphStyle = paragraphStyle
            
            config.attributedTitle = attributed
            config.titleAlignment = .center
            addExpenseButton.titleLabel?.numberOfLines = 2
            addExpenseButton.titleLabel?.textAlignment = .center
            config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
            config.baseBackgroundColor = UIColor(named: "lime")
            config.baseForegroundColor = .black
            config.background.cornerRadius = 27
            addExpenseButton.configuration = config
        } else {
            addExpenseButton.contentEdgeInsets  = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        }
        // cornerRadius управляется через configuration на iOS 15+
        addExpenseButton.translatesAutoresizingMaskIntoConstraints = false
        addExpenseButton.addTarget(self, action: #selector(addExpenseTapped), for: .touchUpInside)
        
        let addIncomeButton = UIButton(type: .system)
        self.addIncomeButton = addIncomeButton
        
        addIncomeButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 22)
        
        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.filled()
            var container = AttributeContainer()
            container.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
            container.foregroundColor = .black
            
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .center
            
            var attributed = AttributedString("Добавить\nдоход")
            attributed.mergeAttributes(container)
            attributed.paragraphStyle = paragraphStyle
            
            config.attributedTitle = attributed
            config.titleAlignment = .center
            addIncomeButton.titleLabel?.numberOfLines = 2
            addIncomeButton.titleLabel?.textAlignment = .center
            config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
            config.baseBackgroundColor = UIColor(named: "lime")
            config.baseForegroundColor = .black
            config.background.cornerRadius = 27
            addIncomeButton.configuration = config
        } else {
            addIncomeButton.contentEdgeInsets  = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        }
        
        addIncomeButton.translatesAutoresizingMaskIntoConstraints = false
        addIncomeButton.addTarget(self, action: #selector(addIncomeTapped), for: .touchUpInside)
        
        // Сокращение имени, если больше 12 символов
        let displayName = username ?? ""
        
        // Уменьшение шрифта, если больше 10 символов
        if displayName.count > 10 {
            userNameLabel.font = UIFont.boldSystemFont(ofSize: 26)
        }
        
        let welcomeLabel = UILabel()
        welcomeLabel.text = "Добро пожаловать"
        welcomeLabel.font = UIFont.boldSystemFont(ofSize: 21)
        welcomeLabel.textColor = .white
        
        avatarImageView = UIImageView()
        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 36 // половина размера для круга (72/2)
        avatarImageView.backgroundColor = UIColor.systemGray5
        
        avatarImageView.heightAnchor.constraint(equalToConstant: 72).isActive = true
        avatarImageView.widthAnchor.constraint(equalToConstant: 72).isActive = true
        
        // Вертикальный стек для имени и приветствия
        let textStack = UIStackView(arrangedSubviews: [userNameLabel, welcomeLabel])
        textStack.axis = .vertical
        textStack.spacing = 3
        textStack.alignment = .leading
        
        // Горизонтальный стек с аватаром и текстом
        let horizontalStack = UIStackView(arrangedSubviews: [avatarImageView, textStack])
        horizontalStack.axis = .horizontal
        horizontalStack.spacing = 10
        horizontalStack.alignment = .center
        horizontalStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(horizontalStack)
        // MARK: - Cards Section (updated UI)
        cardsContainerView = UIView()
        cardsContainerView.translatesAutoresizingMaskIntoConstraints = false
        cardsContainerView.backgroundColor = UIColor(named: "specGray")
        cardsContainerView.layer.cornerRadius = 20
        view.addSubview(cardsContainerView)

        // Header (title + subtitle + button)
        let cardsTitleLabel = UILabel()
        cardsTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        cardsTitleLabel.text = "Карты"
        cardsTitleLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        cardsTitleLabel.textColor = .white

        cardsSubtitleLabel = UILabel()
        cardsSubtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        cardsSubtitleLabel.text = "0 карт"
        cardsSubtitleLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        cardsSubtitleLabel.textColor = UIColor.white.withAlphaComponent(0.7)

        let headerLeftStack = UIStackView(arrangedSubviews: [cardsTitleLabel, self.cardsSubtitleLabel])
        headerLeftStack.axis = .vertical
        headerLeftStack.spacing = 2
        headerLeftStack.translatesAutoresizingMaskIntoConstraints = false

        let addCardButton = UIButton(type: .system)
        let allCardsButton = UIButton(type: .system)
        allCardsButton.translatesAutoresizingMaskIntoConstraints = false
        allCardsButton.setTitle("Все карты", for: .normal)
        allCardsButton.setTitleColor(.black, for: .normal)
        allCardsButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        allCardsButton.backgroundColor = UIColor(named: "lime")
        allCardsButton.layer.cornerRadius = 12
        allCardsButton.contentEdgeInsets = UIEdgeInsets(top: 6, left: 16, bottom: 6, right: 16)
        allCardsButton.isHidden = false
        allCardsButton.addTarget(self, action: #selector(showAllCards), for: .touchUpInside)
        addCardButton.translatesAutoresizingMaskIntoConstraints = false
        addCardButton.setTitle("+ Добавить", for: .normal)
        addCardButton.setTitleColor(.black, for: .normal)
        addCardButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        addCardButton.backgroundColor = UIColor(named: "lime")
        addCardButton.layer.cornerRadius = 12
        addCardButton.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        addCardButton.addTarget(self, action: #selector(addCardTapped), for: .touchUpInside)

        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let headerStack = UIStackView(arrangedSubviews: [headerLeftStack, spacer, allCardsButton, addCardButton])
        headerStack.spacing = 8
        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.translatesAutoresizingMaskIntoConstraints = false

        cardsContainerView.addSubview(headerStack)

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 12
        let width = (UIScreen.main.bounds.width - 72) / 3
        layout.itemSize = CGSize(width: width, height: 80)

        cardsCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        setupCardsFadeIfNeeded()
        cardsCollectionView.translatesAutoresizingMaskIntoConstraints = false
        cardsCollectionView.backgroundColor = .clear
        cardsCollectionView.showsHorizontalScrollIndicator = false
        cardsCollectionView.decelerationRate = .fast
        cardsCollectionView.dataSource = self
        cardsCollectionView.delegate = self

        cardsCollectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cardCell")

        cardsContainerView.addSubview(cardsCollectionView)

        NSLayoutConstraint.activate([
            cardsContainerView.topAnchor.constraint(equalTo: horizontalStack.bottomAnchor, constant: 15),
            cardsContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cardsContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            headerStack.topAnchor.constraint(equalTo: cardsContainerView.topAnchor, constant: 14),
            headerStack.leadingAnchor.constraint(equalTo: cardsContainerView.leadingAnchor, constant: 14),
            headerStack.trailingAnchor.constraint(equalTo: cardsContainerView.trailingAnchor, constant: -14),

            cardsCollectionView.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 12),
            cardsCollectionView.leadingAnchor.constraint(equalTo: cardsContainerView.leadingAnchor, constant: 14),
            cardsCollectionView.trailingAnchor.constraint(equalTo: cardsContainerView.trailingAnchor, constant: -14),
            cardsCollectionView.bottomAnchor.constraint(equalTo: cardsContainerView.bottomAnchor, constant: -14),
            cardsCollectionView.heightAnchor.constraint(equalToConstant: 90)
        ])
        view.addSubview(addExpenseButton)
        view.addSubview(addIncomeButton)
        
        historyContainerView = UIView()
        historyContainerView.translatesAutoresizingMaskIntoConstraints = false
        historyContainerView.backgroundColor = UIColor(named: "specGray")
        historyContainerView.layer.cornerRadius = 20

        historyLabel = UILabel()
        historyLabel.translatesAutoresizingMaskIntoConstraints = false
        historyLabel.text = "История"
        historyLabel.font = UIFont.systemFont(ofSize: 22, weight: .heavy)
        historyLabel.textColor = .white

        historyContainerView.addSubview(historyLabel)
        view.addSubview(historyContainerView)

        // MARK: - Credit Debt Frame (redesigned UI)
        creditDebtView = UIView()
        creditDebtView.translatesAutoresizingMaskIntoConstraints = false
        creditDebtView.layer.cornerRadius = 22
        creditDebtView.clipsToBounds = true

        // gradient background
        creditGradient.colors = [
            UIColor(red: 0.25, green: 0.05, blue: 0.05, alpha: 1).cgColor,
            UIColor(red: 0.15, green: 0.02, blue: 0.02, alpha: 1).cgColor
        ]
        creditGradient.startPoint = CGPoint(x: 0, y: 0)
        creditGradient.endPoint = CGPoint(x: 1, y: 1)

        creditDebtView.layer.insertSublayer(creditGradient, at: 0)

        // shadow
        creditDebtView.layer.shadowColor = UIColor.black.cgColor
        creditDebtView.layer.shadowOpacity = 0.25
        creditDebtView.layer.shadowOffset = CGSize(width: 0, height: 8)
        creditDebtView.layer.shadowRadius = 14

        // icon
        let creditIcon = UIImageView()
        creditIcon.translatesAutoresizingMaskIntoConstraints = false
        creditIcon.image = UIImage(systemName: "exclamationmark.triangle.fill")
        creditIcon.tintColor = .systemRed

        // title
        let creditTitleLabel = UILabel()
        creditTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        creditTitleLabel.text = "Кредитная задолженность"
        creditTitleLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        creditTitleLabel.textColor = UIColor.white.withAlphaComponent(0.8)

        // status pill
        let statusLabel = UILabel()
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.text = "АКТИВНО"
        statusLabel.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        statusLabel.textColor = .white
        statusLabel.backgroundColor = UIColor.systemRed.withAlphaComponent(0.8)
        statusLabel.layer.cornerRadius = 8
        statusLabel.clipsToBounds = true
        statusLabel.textAlignment = .center

        // balance
        creditBalanceLabel = UILabel()
        creditBalanceLabel.translatesAutoresizingMaskIntoConstraints = false
        creditBalanceLabel.text = "22 000 ₽"
        creditBalanceLabel.font = UIFont.boldSystemFont(ofSize: 26)
        creditBalanceLabel.textColor = .white

        // progress
        creditProgressView = UIProgressView(progressViewStyle: .bar)
        creditProgressView.translatesAutoresizingMaskIntoConstraints = false
        creditProgressView.progress = 1.0
        creditProgressView.trackTintColor = UIColor.white.withAlphaComponent(0.15)
        creditProgressView.progressTintColor = .systemRed
        creditProgressView.layer.cornerRadius = 4
        creditProgressView.clipsToBounds = true


        // min payment
        creditMinPaymentLabel = UILabel()
        creditMinPaymentLabel.translatesAutoresizingMaskIntoConstraints = false
        creditMinPaymentLabel.text = "Мин. платеж: 1 000 ₽ до 25 апреля"
        creditMinPaymentLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        creditMinPaymentLabel.textColor = UIColor.white.withAlphaComponent(0.7)

        // stacks
        let topRow = UIStackView(arrangedSubviews: [creditIcon, creditTitleLabel, UIView(), statusLabel])
        topRow.axis = .horizontal
        topRow.spacing = 8
        topRow.alignment = .center
        topRow.translatesAutoresizingMaskIntoConstraints = false
        let mainStack = UIStackView(arrangedSubviews: [topRow, creditBalanceLabel, creditProgressView, creditMinPaymentLabel])
        mainStack.axis = .vertical
        mainStack.spacing = 10
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        creditDebtView.addSubview(mainStack)
        view.addSubview(creditDebtView)

        NSLayoutConstraint.activate([
            creditDebtView.topAnchor.constraint(equalTo: cardsContainerView.bottomAnchor, constant: 15),
            creditDebtView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            creditDebtView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            creditDebtView.heightAnchor.constraint(equalToConstant: 140),

            creditIcon.widthAnchor.constraint(equalToConstant: 18),
            creditIcon.heightAnchor.constraint(equalToConstant: 18),

            statusLabel.widthAnchor.constraint(equalToConstant: 70),
            statusLabel.heightAnchor.constraint(equalToConstant: 20),

            creditProgressView.heightAnchor.constraint(equalToConstant: 6),

            mainStack.topAnchor.constraint(equalTo: creditDebtView.topAnchor, constant: 14),
            mainStack.bottomAnchor.constraint(equalTo: creditDebtView.bottomAnchor, constant: -14),
            mainStack.leadingAnchor.constraint(equalTo: creditDebtView.leadingAnchor, constant: 14),
            mainStack.trailingAnchor.constraint(equalTo: creditDebtView.trailingAnchor, constant: -14)
        ])
        // Update gradient frame after layout
        DispatchQueue.main.async {
            self.creditGradient.frame = self.creditDebtView.bounds
        }
        
        historyScrollView = UIScrollView()
        historyScrollView.translatesAutoresizingMaskIntoConstraints = false
        historyScrollView.delaysContentTouches = false
        historyScrollView.canCancelContentTouches = true
        
        historyStackView = UIStackView()
        historyStackView.translatesAutoresizingMaskIntoConstraints = false
        historyStackView.axis = .vertical
        historyStackView.spacing = 10
        historyStackView.alignment = .fill
        historyStackView.isLayoutMarginsRelativeArrangement = true
        historyStackView.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 12, right: 16)
        
        historyContainerView.addSubview(historyScrollView)
        historyScrollView.addSubview(historyStackView)
        
        categoryPicker.delegate = self
        categoryPicker.dataSource = self
        loadExpenses()
        loadIncomes()
        loadCards()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleCurrencyChange),
            name: .currencyChanged,
            object: nil
        )
        
        NSLayoutConstraint.activate([
            horizontalStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 25),
            horizontalStack.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -25),
            horizontalStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 6),
            addExpenseButton.heightAnchor.constraint(equalToConstant: 60),
            addExpenseButton.widthAnchor.constraint(equalToConstant: 160),
            addExpenseButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addExpenseButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),

            addIncomeButton.heightAnchor.constraint(equalToConstant: 60),
            addIncomeButton.widthAnchor.constraint(equalToConstant: 160),
            addIncomeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addIncomeButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),

            // Place historyContainerView below creditDebtView
            historyContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            historyContainerView.topAnchor.constraint(equalTo: creditDebtView.bottomAnchor, constant: 15),
            historyContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            historyContainerView.bottomAnchor.constraint(equalTo: addExpenseButton.topAnchor, constant: -20),

            historyLabel.topAnchor.constraint(equalTo: historyContainerView.topAnchor, constant: 15),
            historyLabel.leadingAnchor.constraint(equalTo: historyContainerView.leadingAnchor, constant: 15),
            historyScrollView.topAnchor.constraint(equalTo: historyLabel.bottomAnchor, constant: 10),
            historyScrollView.leadingAnchor.constraint(equalTo: historyContainerView.leadingAnchor),
            historyScrollView.trailingAnchor.constraint(equalTo: historyContainerView.trailingAnchor),
            historyScrollView.bottomAnchor.constraint(equalTo: historyContainerView.bottomAnchor),

            historyStackView.topAnchor.constraint(equalTo: historyScrollView.contentLayoutGuide.topAnchor),
            historyStackView.leadingAnchor.constraint(equalTo: historyScrollView.contentLayoutGuide.leadingAnchor),
            historyStackView.trailingAnchor.constraint(equalTo: historyScrollView.contentLayoutGuide.trailingAnchor),
            historyStackView.bottomAnchor.constraint(equalTo: historyScrollView.contentLayoutGuide.bottomAnchor),
            historyStackView.widthAnchor.constraint(equalTo: historyScrollView.frameLayoutGuide.widthAnchor)
        ])
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        var displayName = UserDefaults.standard.string(forKey: "userName") ?? "Пользователь"
        
        // Преобразуем первую букву в заглавную
        if !displayName.isEmpty {
            displayName = displayName.prefix(1).uppercased() + displayName.dropFirst()
        }
        
        // Сокращение имени, если больше 12 символов
        if displayName.count > 12 {
            let prefix = displayName.prefix(12)
            displayName = "\(prefix)..."
        }
        
        // Меняем размер шрифта в зависимости от длины
        if displayName.count > 10 {
            userNameLabel.font = UIFont.boldSystemFont(ofSize: 22)
        } else {
            userNameLabel.font = UIFont.boldSystemFont(ofSize: 24)
        }
        
        userNameLabel.text = displayName + ","
        
        // Обновление аватара
        if let imageData = UserDefaults.standard.data(forKey: "profileImage"),
           let image = UIImage(data: imageData) {
            avatarImageView.image = image
        } else {
            avatarImageView.image = UIImage(systemName: "person.circle") // fallback
        }
        applyExpenseButtonStyle()
        applyIncomeButtonStyle()
        updateCreditDebtVisibility()
    }
    
    @objc private func addExpenseTapped() {
        isExpenseMenuOpen = true
        isIncomeMenuOpen = false
        applyExpenseButtonStyle()
        applyIncomeButtonStyle()
        updateExpenseButtonColor()
        if let button = self.addExpenseButton {
            UIView.animate(withDuration: 0.25, animations: {
                button.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                button.alpha = 0.8
                
                UIView.transition(with: button, duration: 0.25, options: .transitionCrossDissolve) {
                    button.configuration?.baseBackgroundColor = UIColor(named: "specGray")
                }
            }) { _ in
                UIView.animate(withDuration: 0.25) {
                    button.transform = .identity
                    button.alpha = 1.0
                }
                self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
            }
        }
        let alert = UIAlertController(title: "Новая трата", message: "Добавьте сумму и категорию", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Сумма"
            textField.keyboardType = .decimalPad
            textField.tag = 1
            textField.delegate = self
        }
        alert.addTextField { textField in
            textField.placeholder = "Категория"
            textField.tag = 2
            textField.delegate = self
            textField.inputView = self.categoryPicker
            
            // initial empty state (placeholder style)
            textField.text = ""
            textField.textColor = UIColor(named: "darkLime")?.withAlphaComponent(0.6)
            
            self.categoryTextField = textField
        }
        
        let saveAction = UIAlertAction(title: "Сохранить", style: .default) { _ in
            let amount = alert.textFields?[0].text ?? ""
            let category = self.selectedCategory
            
            let isAmountEmpty = amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            let isCategoryEmpty = !self.isCategoryChanged
            
            if isAmountEmpty && isCategoryEmpty {
                self.isExpenseMenuOpen = false
                self.updateExpenseButtonColor()
                self.addExpenseButton.isSelected = false
                UIView.transition(with: self.addExpenseButton, duration: 0.25, options: .transitionCrossDissolve) {
                    self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                }
                let errorAlert = UIAlertController(
                    title: "Ошибка",
                    message: "Заполните поля",
                    preferredStyle: .alert
                )
                errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                self.present(errorAlert, animated: true)
                return
            } else if isAmountEmpty {
                self.isExpenseMenuOpen = false
                self.updateExpenseButtonColor()
                self.addExpenseButton.isSelected = false
                UIView.transition(with: self.addExpenseButton, duration: 0.25, options: .transitionCrossDissolve) {
                    self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                }
                let errorAlert = UIAlertController(
                    title: "Ошибка",
                    message: "Введите сумму",
                    preferredStyle: .alert
                )
                errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                self.present(errorAlert, animated: true)
                return
            } else if isCategoryEmpty {
                self.isExpenseMenuOpen = false
                self.updateExpenseButtonColor()
                self.addExpenseButton.isSelected = false
                UIView.transition(with: self.addExpenseButton, duration: 0.25, options: .transitionCrossDissolve) {
                    self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                }
                let errorAlert = UIAlertController(
                    title: "Ошибка",
                    message: "Выберите категорию",
                    preferredStyle: .alert
                )
                errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                self.present(errorAlert, animated: true)
                return
            }
            
            // Validation: amount must not start with invalid characters
            if let firstChar = amount.first {
                if firstChar == "0" {
                    self.isExpenseMenuOpen = false
                    self.updateExpenseButtonColor()
                    self.addExpenseButton.isSelected = false
                    UIView.transition(with: self.addExpenseButton, duration: 0.25, options: .transitionCrossDissolve) {
                        self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                    }
                    let errorAlert = UIAlertController(
                        title: "Ошибка",
                        message: "Сумма не может начинаться с 0",
                        preferredStyle: .alert
                    )
                    errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                    self.present(errorAlert, animated: true)
                    return
                }
                
                if firstChar == "," || firstChar == "." {
                    self.isExpenseMenuOpen = false
                    self.updateExpenseButtonColor()
                    self.addExpenseButton.isSelected = false
                    UIView.transition(with: self.addExpenseButton, duration: 0.2, options: .transitionCrossDissolve) {
                        self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                    }
                    let errorAlert = UIAlertController(
                        title: "Ошибка",
                        message: "Сумма не может начинаться с запятой или точки",
                        preferredStyle: .alert
                    )
                    errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                    self.present(errorAlert, animated: true)
                    return
                }
            }
            
            let value = Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0
            let converted = CurrencyConverter.format(value)
            let expenseText = "- \(converted) - \(category)"
            print("Добавлена трата: \(expenseText)")

            // REPLACEMENT BLOCK: Card selection sheet
            let sheet = UIAlertController(
                title: "С какой карты списать?",
                message: nil,
                preferredStyle: .actionSheet
            )

            for card in self.cards {
                let title = "\(card.bank.rawValue) | \(card.type.displayName) • \(CurrencyConverter.format(card.balance))"
                sheet.addAction(UIAlertAction(title: title, style: .default, handler: { _ in
                    
                    self.selectedCardId = card.id

                    self.saveExpense(amount: value, category: category)

                    let expenseText = "- \(CurrencyConverter.format(value)) - \(category)"
                    let cardView = self.makeHistoryCard(text: expenseText)
                    self.historyStackView.insertArrangedSubview(cardView, at: 0)

                    self.isExpenseMenuOpen = false
                    self.updateExpenseButtonColor()

                    UIView.transition(with: self.addExpenseButton,
                                      duration: 0.25,
                                      options: .transitionCrossDissolve) {
                        self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                    }

                    self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                }))
            }

            sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel, handler: { _ in
                self.isExpenseMenuOpen = false
                self.updateExpenseButtonColor()
                self.applyExpenseButtonStyle()

                UIView.transition(with: self.addExpenseButton,
                                  duration: 0.25,
                                  options: .transitionCrossDissolve) {
                    self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                }

                self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
            }))

            self.present(sheet, animated: true)
        }
        
        let cancelAction = UIAlertAction(title: "Отмена", style: .cancel) { _ in
            self.isExpenseMenuOpen = false
            self.updateExpenseButtonColor()
            UIView.transition(with: self.addExpenseButton, duration: 0.25, options: .transitionCrossDissolve) {
                self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
            }
            self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
        }
        
        alert.addAction(saveAction)
        alert.addAction(cancelAction)
        
        isPickingIncome = false
        categoryPicker.reloadAllComponents()
        categoryPicker.selectRow(0, inComponent: 0, animated: false)
        selectedCategory = categories[0]
        isCategoryChanged = false
        present(alert, animated: true)
    }
    
    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        additionalSafeAreaInsets.bottom = 80
    }

    // Layout fix for creditDebtView gradient
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        creditGradient.frame = creditDebtView.bounds
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if textField.tag == 1 {
            // Only numbers + decimal separator
            let allowedCharacters = CharacterSet(charactersIn: "0123456789.,")
            let characterSet = CharacterSet(charactersIn: string)
            return allowedCharacters.isSuperset(of: characterSet)
        }
        
        if textField.tag == 2 {
            // Disable manual input - category must be selected only
            return false
        }
        
        return true
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return isPickingIncome ? incomeCategories.count : categories.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return isPickingIncome ? incomeCategories[row] : categories[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedCategory = isPickingIncome ? incomeCategories[row] : categories[row]
        categoryTextField?.text = selectedCategory
        categoryTextField?.textColor = UIColor(named: "darkLime")?.withAlphaComponent(1.0)
        isCategoryChanged = true
    }
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField.tag == 2 {
            categoryPicker.selectRow(0, inComponent: 0, animated: false)
            
            selectedCategory = isPickingIncome ? incomeCategories[0] : categories[0]
            
            isCategoryChanged = true
            
            categoryTextField?.text = selectedCategory
            categoryTextField?.textColor = UIColor(named: "darkLime")?.withAlphaComponent(1.0)
        }
    }
    // Helper to standardize date keys for transactions
    private func todayKey() -> Date {
        return Calendar.current.startOfDay(for: Date())
    }


    private func saveExpense(amount: Double, category: String) {
        let resolvedCardId = selectedCardId ?? cards.first(where: { $0.isMain })?.id ?? cards.first?.id
        guard let cardId = resolvedCardId else { return }
        let transaction = Transaction(amount: amount, category: category, type: "expense", cardId: cardId)

        var list = TransactionStore.shared.get(for: self.todayKey())
        list.insert(transaction, at: 0)

        TransactionStore.shared.save(list, for: self.todayKey())
        rebuildCardBalances()
        // Update card balance
        
    }
    private func saveIncome(amount: Double, category: String) {
        let resolvedCardId = selectedCardId ?? cards.first(where: { $0.isMain })?.id ?? cards.first?.id
        guard let cardId = resolvedCardId else { return }
        let transaction = Transaction(amount: amount, category: category, type: "income", cardId: cardId)

        var list = TransactionStore.shared.get(for: self.todayKey())
        list.insert(transaction, at: 0)

        TransactionStore.shared.save(list, for: self.todayKey())
        rebuildCardBalances()
        // Update card balance
        
    }
    
    private func loadExpenses() {
        let transactions = TransactionStore.shared.get(for: self.todayKey())
            .filter { $0.type == "expense" }

        print("EXPENSES COUNT:", transactions.count)

        for t in transactions {
            let value = CurrencyConverter.format(t.amount)
            let text = "- \(value) - \(t.category)"
            let card = self.makeHistoryCard(text: text)
            historyStackView.addArrangedSubview(card)
        }
    }
    
    private func loadIncomes() {
        let transactions = TransactionStore.shared.get(for: self.todayKey())
            .filter { $0.type == "income" }

        print("INCOMES COUNT:", transactions.count)

        for t in transactions {
            let value = CurrencyConverter.format(t.amount)
            let text = "+ \(value) - \(t.category)"
            let card = self.makeHistoryCard(text: text)
            historyStackView.addArrangedSubview(card)
        }
    }

    private func refreshHistoryUI() {
        let views = historyStackView.arrangedSubviews
        for v in views {
            historyStackView.removeArrangedSubview(v)
            v.removeFromSuperview()
        }

        loadExpenses()
        loadIncomes()
    }

private func saveCards() {
    cards.sort { ($0.isMain ? 0 : 1) < ($1.isMain ? 0 : 1) }
    if let data = try? JSONEncoder().encode(cards) {
        UserDefaults.standard.set(data, forKey: cardsKey)
    }
    self.cardsCollectionView?.reloadData()
    self.updateCardsCount()
    self.updateCreditDebtVisibility()
}

private func loadCards() {
    guard let data = UserDefaults.standard.data(forKey: cardsKey),
          let saved = try? JSONDecoder().decode([Card].self, from: data) else { return }

    cards = saved
    cards.sort { ($0.isMain ? 0 : 1) < ($1.isMain ? 0 : 1) }
    cardsCollectionView?.reloadData()
    updateCardsCount()
    updateCreditDebtVisibility()
}

private func updateCardsCount() {
    cardsSubtitleLabel.text = "\(cards.count) карт"
}

// MARK: - Credit Debt Visibility
private func updateCreditDebtVisibility() {
    DispatchQueue.main.async {
        // calculate total credit debt (sum of negative balances)
        let totalDebt = self.cards
            .filter { $0.type == .credit && $0.balance < 0 }
            .reduce(0.0) { $0 + abs($1.balance) }

        // update label always
        self.creditBalanceLabel.text = "\(CurrencyConverter.format(totalDebt))"

        // show/hide block
        let hasDebt = totalDebt > 0
        self.creditDebtView.isHidden = !hasDebt

        // --- Layout fix: update history position depending on credit debt visibility ---
        if let existingTopConstraint = self.view.constraints.first(where: { constraint in
            return constraint.firstItem as AnyObject === self.historyContainerView &&
                   constraint.firstAttribute == .top
        }) {
            self.view.removeConstraint(existingTopConstraint)
        }

        if hasDebt {
            self.historyContainerView.topAnchor.constraint(equalTo: self.creditDebtView.bottomAnchor, constant: 15).isActive = true
        } else {
            self.historyContainerView.topAnchor.constraint(equalTo: self.cardsContainerView.bottomAnchor, constant: 15).isActive = true
        }

        // reset baseline if no debt
        if !hasDebt {
            self.creditDebtBaseline = nil
            self.creditProgressView.progress = 0
            self.view.layoutIfNeeded()
            return
        }

        // initialize / update baseline
        if self.creditDebtBaseline == nil {
            self.creditDebtBaseline = totalDebt
        } else {
            self.creditDebtBaseline = max(self.creditDebtBaseline ?? 0, totalDebt)
        }

        let baseline = self.creditDebtBaseline ?? totalDebt
        let progress = baseline > 0 ? (totalDebt / baseline) : 0

        self.creditProgressView.progress = Float(min(max(progress, 0), 1))

        // layout update
        self.view.layoutIfNeeded()
    }
}
    @objc private func addIncomeTapped() {
        isIncomeMenuOpen = true
        isExpenseMenuOpen = false
        applyIncomeButtonStyle()
        applyExpenseButtonStyle()
        updateIncomeButtonColor()
        if let button = self.addIncomeButton {
            UIView.animate(withDuration: 0.25, animations: {
                button.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                button.alpha = 0.8
                
                UIView.transition(with: button, duration: 0.25, options: .transitionCrossDissolve) {
                    button.configuration?.baseBackgroundColor = UIColor(named: "specGray")
                }
            }) { _ in
                UIView.animate(withDuration: 0.25) {
                    button.transform = .identity
                    button.alpha = 1.0
                }
            }
        }
        self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
        let alert = UIAlertController(title: "Новый доход", message: "Добавьте сумму и категорию", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Сумма"
            textField.keyboardType = .decimalPad
            textField.tag = 1
            textField.delegate = self
        }
        
        alert.addTextField { textField in
            textField.placeholder = "Категория"
            textField.tag = 2
            textField.delegate = self
            textField.inputView = self.categoryPicker
            
            // initial empty state
            textField.text = ""
            textField.textColor = UIColor(named: "darkLime")?.withAlphaComponent(0.6)
            
            self.categoryTextField = textField
        }
        
        let saveAction = UIAlertAction(title: "Сохранить", style: .default) { _ in
            let amount = alert.textFields?[0].text ?? ""
            let category = self.selectedCategory
            let isCategoryEmpty = !self.isCategoryChanged
            
            if amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && isCategoryEmpty {
                self.isIncomeMenuOpen = false
                self.updateIncomeButtonColor()
                self.addIncomeButton.isSelected = false
                UIView.transition(with: self.addIncomeButton, duration: 0.25, options: .transitionCrossDissolve) {
                    self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                }
                let errorAlert = UIAlertController(title: "Ошибка", message: "Заполните поля", preferredStyle: .alert)
                errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                self.present(errorAlert, animated: true)
                return
            } else if amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                self.isIncomeMenuOpen = false
                self.updateIncomeButtonColor()
                self.addIncomeButton.isSelected = false
                UIView.transition(with: self.addIncomeButton, duration: 0.25, options: .transitionCrossDissolve) {
                    self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                }
                let errorAlert = UIAlertController(title: "Ошибка", message: "Введите сумму", preferredStyle: .alert)
                errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                self.present(errorAlert, animated: true)
                return
            } else if isCategoryEmpty {
                self.isIncomeMenuOpen = false
                self.updateIncomeButtonColor()
                self.addIncomeButton.isSelected = false
                UIView.transition(with: self.addIncomeButton, duration: 0.25, options: .transitionCrossDissolve) {
                    self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                }
                let errorAlert = UIAlertController(title: "Ошибка", message: "Выберите категорию", preferredStyle: .alert)
                errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                self.present(errorAlert, animated: true)
                return
            }
            
            if let firstChar = amount.first {
                if firstChar == "0" {
                    self.isIncomeMenuOpen = false
                    self.updateIncomeButtonColor()
                    self.addIncomeButton.isSelected = false
                    UIView.transition(with: self.addIncomeButton, duration: 0.25, options: .transitionCrossDissolve) {
                        self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                    }
                    let errorAlert = UIAlertController(
                        title: "Ошибка",
                        message: "Сумма не может начинаться с 0",
                        preferredStyle: .alert
                    )
                    errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                    self.present(errorAlert, animated: true)
                    return
                }
                
                if firstChar == "," || firstChar == "." {
                    self.isIncomeMenuOpen = false
                    self.updateIncomeButtonColor()
                    self.addIncomeButton.isSelected = false
                    UIView.transition(with: self.addIncomeButton, duration: 0.2, options: .transitionCrossDissolve) {
                        self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                    }
                    let errorAlert = UIAlertController(
                        title: "Ошибка",
                        message: "Сумма не может начинаться с запятой или точки",
                        preferredStyle: .alert
                    )
                    errorAlert.addAction(UIAlertAction(title: "Ок", style: .default))
                    self.present(errorAlert, animated: true)
                    return
                }
            }
            let value = Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0
            let converted = CurrencyConverter.format(value)
            let incomeText = "+ \(converted) - \(category)"

            let sheet = UIAlertController(
                title: "На какую карту зачислить?",
                message: nil,
                preferredStyle: .actionSheet
            )

            for card in self.cards {
                let title = "\(card.bank.rawValue) | \(card.type.displayName) • \(CurrencyConverter.format(card.balance))"
                sheet.addAction(UIAlertAction(title: title, style: .default, handler: { _ in
                    self.selectedCardId = card.id
                    self.saveIncome(amount: value, category: category)
                    let cardView = self.makeHistoryCard(text: incomeText)
                    self.historyStackView.insertArrangedSubview(cardView, at: 0)
                    self.isIncomeMenuOpen = false
                    self.updateIncomeButtonColor()
                    UIView.transition(with: self.addIncomeButton,
                                      duration: 0.25,
                                      options: .transitionCrossDissolve) {
                        self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                    }
                }))
            }

            sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel, handler: { _ in
                self.isIncomeMenuOpen = false
                self.updateIncomeButtonColor()
                self.applyIncomeButtonStyle()

                UIView.transition(with: self.addIncomeButton,
                                  duration: 0.25,
                                  options: .transitionCrossDissolve) {
                    self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
                }

                self.addExpenseButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
            }))

            self.present(sheet, animated: true)
        }
        
        alert.addAction(saveAction)
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel) { _ in
            self.isIncomeMenuOpen = false
            self.updateIncomeButtonColor()
            UIView.transition(with: self.addIncomeButton, duration: 0.25, options: .transitionCrossDissolve) {
                self.addIncomeButton.configuration?.baseBackgroundColor = UIColor(named: "lime")
            }
        })
        
        isPickingIncome = true
        categoryPicker.reloadAllComponents()
        categoryPicker.selectRow(0, inComponent: 0, animated: false)
        selectedCategory = incomeCategories[0]
        isCategoryChanged = false
        present(alert, animated: true)
    }
    // MARK: - History Card
    
    private func makeHistoryCard(text: String) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor(named: "backgroundColor")
        container.layer.cornerRadius = 12
        container.translatesAutoresizingMaskIntoConstraints = false
        container.isUserInteractionEnabled = true
        container.accessibilityLabel = text
        
        // --- Delete background and button
        let deleteBackground = UIView()
        deleteBackground.backgroundColor = UIColor.systemRed
        deleteBackground.layer.cornerRadius = 12
        deleteBackground.translatesAutoresizingMaskIntoConstraints = false
        
        let deleteButton = UIButton(type: .system)
        deleteButton.setTitle("Удалить", for: .normal)
        deleteButton.setTitleColor(.white, for: .normal)
        deleteButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14)
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(deleteBackground)
        container.addSubview(deleteButton)
        
        let leftLabel = UILabel()
        leftLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        leftLabel.textColor = .white
        
        let rightLabel = UILabel()
        rightLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        
        // parse text: "- 500 ₽ - Еда"
        let components = text.components(separatedBy: " - ")
        if components.count >= 2 {
            let amountPart = components[0]
            let categoryPart = components[1]
            
            leftLabel.text = categoryPart
            rightLabel.text = amountPart
            
            if amountPart.starts(with: "-") {
                rightLabel.textColor = .systemRed
            } else {
                rightLabel.textColor = .systemGreen
            }
        } else {
            leftLabel.text = text
            rightLabel.text = ""
        }
        
        // Hide delete bg/button initially
        deleteBackground.alpha = 0
        deleteButton.alpha = 0
        
        let stack = UIStackView(arrangedSubviews: [leftLabel, UIView(), rightLabel])
        stack.axis = .horizontal
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(stack)
        
        NSLayoutConstraint.activate([
            // Card content
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            // Delete bg and button
            deleteBackground.topAnchor.constraint(equalTo: container.topAnchor),
            deleteBackground.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            deleteBackground.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            deleteBackground.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            
            deleteButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            deleteButton.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleCardPan(_:)))
        pan.cancelsTouchesInView = false
        pan.delegate = self
        container.addGestureRecognizer(pan)
        
        return container
    }

    // MARK: - UIGestureRecognizerDelegate
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return true }
        let velocity = pan.velocity(in: pan.view)
        
        // Allow scroll only when vertical movement dominates
        return abs(velocity.x) > abs(velocity.y)
    }
    // MARK: - Menu Button Color Helpers
    
    private func updateExpenseButtonColor() {
        var config = addExpenseButton.configuration
        config?.baseForegroundColor = isExpenseMenuOpen ? .white : .black
        addExpenseButton.configuration = config
    }
    
    private func updateIncomeButtonColor() {
        var config = addIncomeButton.configuration
        config?.baseForegroundColor = isIncomeMenuOpen ? .white : .black
        addIncomeButton.configuration = config
    }

    private func applyExpenseButtonStyle() {
        var config = addExpenseButton.configuration
        let active = isExpenseMenuOpen
        
        config?.baseBackgroundColor = active ? UIColor(named: "specGray") : UIColor(named: "lime")
        config?.baseForegroundColor = active ? .white : .black
        
        addExpenseButton.configuration = config
    }

    private func applyIncomeButtonStyle() {
        var config = addIncomeButton.configuration
        let active = isIncomeMenuOpen
        
        config?.baseBackgroundColor = active ? UIColor(named: "specGray") : UIColor(named: "lime")
        config?.baseForegroundColor = active ? .white : .black
        
        addIncomeButton.configuration = config
    }
    // MARK: - Card Swipe/Delete
    
    func deleteExpense(_ text: String) {
        let key = todayKey()

        var list = TransactionStore.shared.get(for: key)

        // Remove first matching transaction by reconstructed display string
        if let index = list.firstIndex(where: { t in
            let value = CurrencyConverter.format(t.amount)
            let candidate = (t.type == "expense")
                ? "- \(value) - \(t.category)"
                : "+ \(value) - \(t.category)"
            return candidate == text
        }) {
            list.remove(at: index)
        }

        TransactionStore.shared.save(list, for: key)

        self.rebuildCardBalances()
        self.refreshHistoryUI()
        self.updateCreditDebtVisibility()
        self.cardsCollectionView?.reloadData()
    }
    
    @objc private func handleCardPan(_ gesture: UIPanGestureRecognizer) {
        guard let card = gesture.view else { return }
        
        let translation = gesture.translation(in: card)
        let x = min(0, translation.x)
        
        switch gesture.state {
        case .changed:
            card.transform = CGAffineTransform(translationX: x, y: 0)
            
            if let stack = card.subviews.first(where: { $0 is UIStackView }) {
                stack.alpha = max(0.3, 1 + x / 100)
            }
            
            if let deleteBg = card.subviews.first(where: { $0.backgroundColor == UIColor.systemRed }) {
                deleteBg.alpha = min(1, abs(x) / 100)
            }
            
            if let button = card.subviews.first(where: { ($0 as? UIButton)?.title(for: .normal) == "Удалить" }) {
                button.alpha = min(1, abs(x) / 100)
            }
            
        case .ended:
            if abs(x) > 120 {
                let text = card.accessibilityLabel ?? ""
                UIView.animate(withDuration: 0.25, animations: {
                    card.alpha = 0
                    card.transform = CGAffineTransform(translationX: -300, y: 0)
                }) { _ in
                    card.removeFromSuperview()
                }
                self.deleteExpense(text)
            } else {
                UIView.animate(withDuration: 0.25) {
                    card.transform = .identity
                    
                    // reset main content
                    if let stack = card.subviews.first(where: { $0 is UIStackView }) {
                        stack.alpha = 1
                    }
                    
                    // explicitly hide delete UI again
                    if let deleteBg = card.subviews.first(where: { $0.backgroundColor == UIColor.systemRed }) {
                        deleteBg.alpha = 0
                    }
                    
                    if let button = card.subviews.first(where: { ($0 as? UIButton)?.title(for: .normal) == "Удалить" }) {
                        button.alpha = 0
                    }
                }
            }
            
        default:
            break
        }
    }

    @objc private func handleCurrencyChange() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let views = self.historyStackView.arrangedSubviews
            for view in views {
                self.historyStackView.removeArrangedSubview(view)
                view.removeFromSuperview()
            }
            
            self.loadExpenses()
            self.loadIncomes()
        }
    }

// MARK: - All Cards Data Source
private final class AllCardsDataSource: NSObject, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDragDelegate, UICollectionViewDropDelegate, UICollectionViewDelegateFlowLayout {
    @objc private func handleStarTap(_ sender: UIButton) {
        guard let controller = controller else { return }

        let index = sender.tag
        guard index < controller.cards.count else { return }

        // toggle instead of single selection
        controller.cards[index].isMain.toggle()
        controller.cards.sort { ($0.isMain ? 0 : 1) < ($1.isMain ? 0 : 1) }

        controller.saveCards()
        collectionView?.reloadData()

        haptic.impactOccurred()
    }
    @objc private func handleCardSwipe(_ gesture: UIPanGestureRecognizer) {
        guard let cell = gesture.view as? UICollectionViewCell,
              let collectionView = self.collectionView,
              let controller = self.controller,
              let indexPath = collectionView.indexPath(for: cell) else { return }

        let translation = gesture.translation(in: cell)
        let x = min(0, translation.x)

        switch gesture.state {

        case .changed:
            cell.transform = CGAffineTransform(translationX: x, y: 0)

        case .ended:
            if abs(x) > 100 {

                let index = indexPath.item
                guard index < controller.cards.count else { return }

                let removedCard = controller.cards.remove(at: index)

                if controller.selectedCardId == removedCard.id {
                    controller.selectedCardId = controller.cards.first?.id
                }

                controller.saveCards()

                DispatchQueue.main.async {
                    collectionView.reloadData()
                }

            } else {
                UIView.animate(withDuration: 0.2) {
                    cell.transform = .identity
                }
            }

        default:
            break
        }
    }

    weak var controller: HomeViewController?
    weak var collectionView: UICollectionView?
    let haptic = UIImpactFeedbackGenerator(style: .medium)

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if section == 0 {
            return controller?.cards.filter { $0.isMain }.count ?? 0
        } else {
            return controller?.cards.filter { !$0.isMain }.count ?? 0
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)

        let filteredCards: [Card]
        if indexPath.section == 0 {
            filteredCards = controller?.cards.filter { $0.isMain } ?? []
        } else {
            filteredCards = controller?.cards.filter { !$0.isMain } ?? []
        }

        guard indexPath.item < filteredCards.count else { return cell }
        let card = filteredCards[indexPath.item]

        // Clean old content
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        cell.layer.sublayers?.removeAll(where: { $0.name == "cardGradient" })

        cell.backgroundColor = .clear
        cell.contentView.backgroundColor = .clear
        cell.layer.cornerRadius = 18
        cell.clipsToBounds = false

        // Shadow (modern card lift)
        cell.layer.shadowColor = UIColor.black.cgColor
        cell.layer.shadowOpacity = 0.25
        cell.layer.shadowOffset = CGSize(width: 0, height: 10)
        cell.layer.shadowRadius = 14

        // Container view (glass card body)
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.layer.cornerRadius = 18
        container.clipsToBounds = true

        // Gradient background
        let gradient = CAGradientLayer()
        gradient.name = "cardGradient"

        switch card.bank {
        case .tbank:
            gradient.colors = [UIColor.systemYellow.cgColor, UIColor.orange.cgColor]
        case .alfa:
            gradient.colors = [UIColor.systemRed.cgColor, UIColor.systemPink.cgColor]
        case .sber:
            gradient.colors = [UIColor.systemGreen.cgColor, UIColor.cyan.cgColor]
        case .other:
            gradient.colors = [UIColor.darkGray.cgColor, UIColor.black.cgColor]
        }

        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)

        container.layer.insertSublayer(gradient, at: 0)

        // Bank icon
        let bankIcon = UIImageView()
        bankIcon.translatesAutoresizingMaskIntoConstraints = false
        bankIcon.image = UIImage(systemName: "building.columns.fill")
        bankIcon.tintColor = .white.withAlphaComponent(0.9)

        // Title (bank name)
        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = card.bank.rawValue
        title.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        title.textColor = .white

        // Type pill
        let typePill = UIView()
        typePill.translatesAutoresizingMaskIntoConstraints = false
        typePill.backgroundColor = UIColor.black.withAlphaComponent(0.25)
        typePill.layer.cornerRadius = 10

        let typeLabel = UILabel()
        typeLabel.translatesAutoresizingMaskIntoConstraints = false
        typeLabel.text = card.type.displayName
        typeLabel.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        typeLabel.textColor = .white

        typePill.addSubview(typeLabel)
        cell.contentView.addSubview(typePill)

        // Balance
        let balance = UILabel()
        balance.translatesAutoresizingMaskIntoConstraints = false
        balance.text = CurrencyConverter.format(card.balance)
        balance.font = UIFont.systemFont(ofSize: 22, weight: .heavy)
        balance.textColor = .white

        // Star button (glass)
        let starButton = UIButton(type: .system)
        starButton.translatesAutoresizingMaskIntoConstraints = false

        let isMain = card.isMain
        let imageName = isMain ? "star.fill" : "star"
        starButton.setImage(UIImage(systemName: imageName), for: .normal)
        starButton.tintColor = isMain ? .yellow : UIColor.white.withAlphaComponent(0.7)

        if let indexInCards = controller?.cards.firstIndex(where: { $0.id == card.id }) {
            starButton.tag = indexInCards
            starButton.addTarget(self, action: #selector(handleStarTap(_:)), for: .touchUpInside)
        }

        let starBg = UIView()
        starBg.translatesAutoresizingMaskIntoConstraints = false
        starBg.backgroundColor = UIColor.black.withAlphaComponent(0.25)
        starBg.layer.cornerRadius = 14

        starBg.addSubview(starButton)

        container.addSubview(bankIcon)
        container.addSubview(title)
        container.addSubview(typePill)
        container.addSubview(balance)
        container.addSubview(starBg)

        cell.contentView.addSubview(container)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: cell.contentView.topAnchor),
            container.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor),
            container.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor),

            bankIcon.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            bankIcon.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            bankIcon.widthAnchor.constraint(equalToConstant: 20),
            bankIcon.heightAnchor.constraint(equalToConstant: 20),

            starBg.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            starBg.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -10),
            starBg.widthAnchor.constraint(equalToConstant: 28),
            starBg.heightAnchor.constraint(equalToConstant: 28),

            starButton.centerXAnchor.constraint(equalTo: starBg.centerXAnchor),
            starButton.centerYAnchor.constraint(equalTo: starBg.centerYAnchor),
            starButton.widthAnchor.constraint(equalToConstant: 18),
            starButton.heightAnchor.constraint(equalToConstant: 18),

            title.leadingAnchor.constraint(equalTo: bankIcon.trailingAnchor, constant: 8),
            title.centerYAnchor.constraint(equalTo: bankIcon.centerYAnchor),

            typePill.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 6),
            typePill.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 80),
            typePill.heightAnchor.constraint(equalToConstant: 20),

            // --- FIX LABEL LAYOUT (ADD PADDING) ---
            typeLabel.topAnchor.constraint(equalTo: typePill.topAnchor, constant: 3),
            typeLabel.bottomAnchor.constraint(equalTo: typePill.bottomAnchor, constant: -3),
            typeLabel.leadingAnchor.constraint(equalTo: typePill.leadingAnchor, constant: 6),
            typeLabel.trailingAnchor.constraint(equalTo: typePill.trailingAnchor, constant: -6),

            // --- POSITION PILL IN CARD ---
            typePill.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -10),
            typePill.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 270),

            balance.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12),
            balance.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12)
        ])

        DispatchQueue.main.async {
            gradient.frame = container.bounds
        }

        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {

        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: "header",
            for: indexPath
        )

        header.subviews.forEach { $0.removeFromSuperview() }

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textColor = .white

        label.text = indexPath.section == 0 ? "Избранные" : "Обычные карты"

        header.addSubview(label)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 8),
            label.topAnchor.constraint(equalTo: header.topAnchor, constant: 8),
            label.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: -8)
        ])

        return header
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 44)
    }

    func collectionView(_ collectionView: UICollectionView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
        guard let controller = controller else { return [] }

        let sourceCards: [Card]
        if indexPath.section == 0 {
            sourceCards = controller.cards.filter { $0.isMain }
        } else {
            sourceCards = controller.cards.filter { !$0.isMain }
        }

        guard indexPath.item < sourceCards.count else { return [] }
        let card = sourceCards[indexPath.item]
        let itemProvider = NSItemProvider(object: card.bank.rawValue as NSString)
        let dragItem = UIDragItem(itemProvider: itemProvider)
        dragItem.localObject = card
        return [dragItem]
    }

    func collectionView(_ collectionView: UICollectionView, performDropWith coordinator: UICollectionViewDropCoordinator) {
        guard let controller = controller else { return }
        guard let item = coordinator.items.first,
              let sourceIndexPath = item.sourceIndexPath,
              let destinationIndexPath = coordinator.destinationIndexPath else { return }

        let isMainSection = sourceIndexPath.section == 0

        // индексы карточек в текущей секции
        let indexes = controller.cards.enumerated()
            .filter { $0.element.isMain == isMainSection }
            .map { $0.offset }

        guard sourceIndexPath.item < indexes.count else { return }

        let fromIndex = indexes[sourceIndexPath.item]
        let movedCard = controller.cards.remove(at: fromIndex)

        // 🔁 если перенос между секциями — вставляем в начало целевой секции
        if sourceIndexPath.section != destinationIndexPath.section {
            let destinationIsMain = destinationIndexPath.section == 0

            let targetIndex: Int

            if destinationIsMain {
                // вставка в начало избранных
                if let firstMainIndex = controller.cards.firstIndex(where: { $0.isMain }) {
                    targetIndex = firstMainIndex
                } else {
                    targetIndex = controller.cards.count
                }
            } else {
                // вставка в начало обычных
                if let firstNormalIndex = controller.cards.firstIndex(where: { !$0.isMain }) {
                    targetIndex = firstNormalIndex
                } else {
                    targetIndex = controller.cards.count
                }
            }

            controller.cards.insert(movedCard, at: targetIndex)

            collectionView.performBatchUpdates {
                collectionView.reloadSections(IndexSet([0, 1]))
            }

            controller.saveCards()
            haptic.impactOccurred()
            return
        }

        // 🔄 обычный reorder внутри одной секции
        let updatedIndexes = controller.cards.enumerated()
            .filter { $0.element.isMain == isMainSection }
            .map { $0.offset }

        let toIndex: Int

        if destinationIndexPath.item >= updatedIndexes.count {
            if let last = updatedIndexes.last {
                toIndex = last + 1
            } else {
                toIndex = isMainSection ? 0 : controller.cards.count
            }
        } else {
            toIndex = updatedIndexes[destinationIndexPath.item]
        }

        controller.cards.insert(movedCard, at: toIndex)

        collectionView.performBatchUpdates {
            collectionView.moveItem(at: sourceIndexPath, to: destinationIndexPath)
        }

        controller.saveCards()
        haptic.impactOccurred()
    }

    func collectionView(_ collectionView: UICollectionView,
                        moveItemAt sourceIndexPath: IndexPath,
                        to destinationIndexPath: IndexPath) {
        // handled in performDropWith
    }

    func collectionView(_ collectionView: UICollectionView, canHandle session: UIDropSession) -> Bool {
        return true
    }

    func collectionView(_ collectionView: UICollectionView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UICollectionViewDropProposal {
        return UICollectionViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
    }
}

    // MARK: - Add Card

    @objc private func addCardTapped() {
        var selectedBank: BankType = .tbank
        var selectedType: CardType = .debit

        let bankSheet = UIAlertController(title: "Выберите банк", message: nil, preferredStyle: .actionSheet)

        for bank in [BankType.tbank, BankType.alfa, BankType.sber, BankType.other] {
            bankSheet.addAction(UIAlertAction(title: bank.rawValue, style: .default, handler: { _ in
                selectedBank = bank

                let typeSheet = UIAlertController(title: "Тип карты", message: nil, preferredStyle: .actionSheet)

                for type in [CardType.debit, CardType.credit, CardType.savings] {
                    typeSheet.addAction(UIAlertAction(title: type.displayName, style: .default, handler: { _ in
                        selectedType = type

                        // Add model and save BEFORE UI update
                        let newCard = Card(
                            id: UUID(),
                            name: selectedBank.rawValue,
                            balance: 0,
                            currency: "RUB",
                            type: selectedType,
                            cashbackRate: nil,
                            monthlyLimit: nil,
                            isMain: false,
                            bank: selectedBank
                        )

                        self.cards.append(newCard)
                        self.saveCards()
                        self.cardsCollectionView?.reloadData()
                        self.updateCardsCount()
                        self.updateCreditDebtVisibility()
                    }))
                }

                typeSheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
                self.present(typeSheet, animated: true)
            }))
        }

        bankSheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        self.present(bankSheet, animated: true)
    }

    // removed renderCards

    @objc private func handleCardLongPress(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {

        case .began:
            guard let collectionView = cardsCollectionView,
                  let cell = gesture.view as? UICollectionViewCell,
                  let indexPath = collectionView.indexPath(for: cell) else { return }

            // Press-down animation (visual feedback)
            UIView.animate(withDuration: 0.15) {
                cell.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
                cell.layer.shadowColor = UIColor.black.cgColor
                cell.layer.shadowOpacity = 0.25
                cell.layer.shadowOffset = CGSize(width: 0, height: 6)
                cell.layer.shadowRadius = 12
            }

            let alert = UIAlertController(
                title: "Удалить карту?",
                message: "Она исчезнет навсегда",
                preferredStyle: .alert
            )

            alert.addAction(UIAlertAction(title: "Отмена", style: .cancel, handler: { _ in
                // restore animation if cancelled
                UIView.animate(withDuration: 0.15) {
                    cell.transform = .identity
                    cell.layer.shadowOpacity = 0
                }
            }))

            alert.addAction(UIAlertAction(title: "Удалить", style: .destructive, handler: { _ in
                guard indexPath.item < self.cards.count else { return }

                let removedCard = self.cards.remove(at: indexPath.item)

                if self.selectedCardId == removedCard.id {
                    self.selectedCardId = self.cards.first?.id
                }

                self.saveCards()
                self.updateCardsCount()
                self.cardsCollectionView?.reloadData()
            }))

            present(alert, animated: true)

        case .ended, .cancelled, .failed:
            guard let cell = gesture.view as? UICollectionViewCell else { return }

            // restore to normal state
            UIView.animate(withDuration: 0.15) {
                cell.transform = .identity
                cell.layer.shadowOpacity = 0
                cell.layer.shadowRadius = 0
            }

        default:
            break
        }
    }

    @objc private func showAllCards() {
        let vc = UIViewController()
        vc.view.backgroundColor = UIColor(named: "backgroundColor")

        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: UIScreen.main.bounds.width - 32, height: 70)
        layout.minimumLineSpacing = 12
        layout.headerReferenceSize = CGSize(width: UIScreen.main.bounds.width, height: 30)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear

        collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
        collectionView.register(
            UICollectionReusableView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: "header"
        )
        collectionView.isUserInteractionEnabled = true

        let dataSource = AllCardsDataSource()
        self.allCardsDataSource = dataSource
        dataSource.controller = self
        dataSource.collectionView = collectionView
        collectionView.dataSource = dataSource
        collectionView.delegate = dataSource as? UICollectionViewDelegate
        collectionView.dragDelegate = dataSource
        collectionView.dropDelegate = dataSource
        collectionView.dragInteractionEnabled = true

        vc.view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: vc.view.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: vc.view.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: vc.view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: vc.view.trailingAnchor, constant: -16)
        ])

        let nav = UINavigationController(rootViewController: vc)
        vc.title = "Все карты"

        vc.navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]

        vc.navigationController?.navigationBar.largeTitleTextAttributes = [
            .foregroundColor: UIColor.white
        ]

        vc.navigationController?.navigationBar.tintColor = .white
        vc.navigationController?.navigationBar.barStyle = .black

        vc.navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Готово",
            style: .done,
            target: self,
            action: #selector(closeCardsList)
        )

        present(nav, animated: true)
    }

    @objc private func closeCardsList() {
        dismiss(animated: true)
    }
}


// MARK: - Cards Carousel Data Source
extension HomeViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return cards.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cardCell", for: indexPath)
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        cell.gestureRecognizers?.forEach { cell.removeGestureRecognizer($0) }

        let longPress = UILongPressGestureRecognizer(
            target: self,
            action: #selector(handleCardLongPress(_:))
        )

        cell.addGestureRecognizer(longPress)
        
        let card = cards[indexPath.item]

        if card.isMain {
            let star = UIImageView()
            star.translatesAutoresizingMaskIntoConstraints = false
            star.image = UIImage(systemName: "star.fill")
            star.tintColor = .systemYellow
            star.contentMode = .scaleAspectFit

            cell.contentView.addSubview(star)

            NSLayoutConstraint.activate([
                star.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 6),
                star.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -6),
                star.widthAnchor.constraint(equalToConstant: 14),
                star.heightAnchor.constraint(equalToConstant: 14)
            ])
        }

        // Dynamic card background color by type
        switch card.type {
        case .savings:
            // dark green for savings card
            cell.backgroundColor = UIColor(red: 0.0, green: 0.45, blue: 0.25, alpha: 1.0)
        case .credit:
            // dark red for credit card
            cell.backgroundColor = UIColor(red: 0.55, green: 0.0, blue: 0.0, alpha: 1.0)
        case .debit:
            // default background for debit cards
            cell.backgroundColor = UIColor(named: "backgroundColor")
        }
        cell.layer.cornerRadius = 16

        let icon = UIImageView()
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.contentMode = .scaleAspectFit

        let image = UIImage(named: card.bank.iconName)
        icon.image = image ?? UIImage(systemName: "creditcard.fill")
        icon.tintColor = (image == nil) ? .white : nil

        cell.contentView.addSubview(icon)

        let iconSize: CGFloat = (card.bank == .other) ? 34 : 60

        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: cell.contentView.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: iconSize),
            icon.heightAnchor.constraint(equalToConstant: iconSize)
        ])

        return cell
    }

    // MARK: - Card Selection (show details)
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let card = cards[indexPath.item]

        let balance = CurrencyConverter.format(card.balance)
        let cashback = card.cashbackRate != nil ? "\(card.cashbackRate!)%" : "Нет"
        let limit = card.monthlyLimit != nil ? CurrencyConverter.format(card.monthlyLimit!) : "Нет"

        let message = """
        💰 Баланс: \(balance)
        🏦 Банк: \(card.bank.rawValue)
        💳 Тип: \(card.type.displayName)
        💱 Валюта: \(card.currency)
        🎁 Кэшбэк: \(cashback)
        📊 Лимит: \(limit)
        """

        let alert = UIAlertController(
            title: card.name,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Закрыть", style: .cancel))

        self.present(alert, animated: true)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView == cardsCollectionView,
              let fade = cardsFadeView else { return }

        let maxOffset = scrollView.contentSize.width - scrollView.bounds.width
        guard maxOffset > 0 else {
            fade.alpha = 0
            return
        }

        let progress = scrollView.contentOffset.x / maxOffset
        fade.alpha = CGFloat(1 - progress)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {

        guard collectionView == cardsCollectionView else { return .zero }

        let count = cards.count
        guard count <= 2 else { return .zero }

        let flow = collectionViewLayout as? UICollectionViewFlowLayout
        let itemWidth = flow?.itemSize.width ?? 80
        let spacing = flow?.minimumLineSpacing ?? 12

        let totalWidth = CGFloat(count) * itemWidth + CGFloat(max(count - 1, 0)) * spacing
        let horizontalInset = max(0, (collectionView.bounds.width - totalWidth) / 2)

        return UIEdgeInsets(top: 0, left: horizontalInset, bottom: 0, right: horizontalInset)
    }
    
    // MARK: - Snap to Center (paging-like behavior)
    func scrollViewWillEndDragging(_ scrollView: UIScrollView,
                                   withVelocity velocity: CGPoint,
                                   targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        guard scrollView == cardsCollectionView else { return }
        guard let layout = cardsCollectionView.collectionViewLayout as? UICollectionViewFlowLayout else { return }

        let itemWidth = layout.itemSize.width
        let spacing = layout.minimumLineSpacing
        let pageWidth = itemWidth + spacing

        let rawPage = (scrollView.contentOffset.x + scrollView.contentInset.left) / pageWidth
        let targetPage = round(rawPage)

        let newOffsetX = targetPage * pageWidth - scrollView.contentInset.left

        targetContentOffset.pointee = CGPoint(x: newOffsetX, y: 0)
    }
}



