import UIKit

final class TransactionStore {
    static let shared = TransactionStore()
    private init() {}

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private func key(for date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return "transactions_" + f.string(from: date)
    }

    func get(for date: Date) -> [Transaction] {
        let key = key(for: date)
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? decoder.decode([Transaction].self, from: data) else {
            return []
        }
        return decoded
    }

    func save(_ transactions: [Transaction], for date: Date) {
        let key = key(for: date)
        guard let data = try? encoder.encode(transactions) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    func clearAll() {
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys {
            if key.hasPrefix("transactions_") {
                defaults.removeObject(forKey: key)
            }
        }
    }
}
class CalendarViewController: UIViewController {
    
    // MARK: - Enum и состояние
    enum CalendarViewMode {
        case day, month, year
    }
    
    private var mode: CalendarViewMode = .day {
        didSet {
            updateUI()
        }
    }
    
    // MARK: - Дочерние контроллеры
    private let dayVC = DayViewController()
    private let monthVC = MonthViewController()
    private let yearVC = YearViewController()
    private var currentVC: UIViewController?
    
    // MARK: - UI элементы
    private let dayButton = UIButton(type: .system)
    private let monthButton = UIButton(type: .system)
    private let yearButton = UIButton(type: .system)
    private let buttonStack = UIStackView()
    
    private var highlightView: UIView!
    private var highlightWidthConstraint: NSLayoutConstraint!
    private var highlightHeightConstraint: NSLayoutConstraint!
    private var highlightCenterYConstraint: NSLayoutConstraint!
    private var highlightCenterXConstraint: NSLayoutConstraint!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "backgroundColor")
        setupUI()
        setupContentControllers()
        setupSwipeGestures()
        updateUI()
    }
    // MARK: - Свайпы для переключения режима
    private func setupSwipeGestures() {
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeLeft.direction = .left
        view.addGestureRecognizer(swipeLeft)
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeRight.direction = .right
        view.addGestureRecognizer(swipeRight)
    }
    
    @objc private func handleSwipe(_ gesture: UISwipeGestureRecognizer) {
        let previousMode = mode
        switch gesture.direction {
        case .left:
            switch mode {
            case .day:
                mode = .month
            case .month:
                mode = .year
            case .year:
                break
            }
        case .right:
            switch mode {
            case .year:
                mode = .month
            case .month:
                mode = .day
            case .day:
                break
            }
        default:
            break
        }
        if previousMode != mode {
            updateHighlightPosition(animated: true)
        }
    }
    
    // MARK: - Добавление дочерних контроллеров
    private func setupContentControllers() {
        let controllers: [UIViewController] = [dayVC, monthVC, yearVC]
        for vc in controllers {
            addChild(vc)
            view.insertSubview(vc.view, belowSubview: buttonStack)
            vc.view.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                vc.view.topAnchor.constraint(equalTo: buttonStack.bottomAnchor, constant: 20),
                vc.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                vc.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                vc.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
            vc.didMove(toParent: self)
        }
        // Скрыть все кроме текущего режима (по умолчанию .day)
        dayVC.view.isHidden = false
        monthVC.view.isHidden = true
        yearVC.view.isHidden = true
    }
    
    // MARK: - Настройка интерфейса
    private func setupUI() {
        // Кнопки
        dayButton.setTitle("День", for: .normal)
        monthButton.setTitle("Месяц", for: .normal)
        yearButton.setTitle("Год", for: .normal)
        
        [dayButton, monthButton, yearButton].forEach { button in
            button.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
            button.addTarget(self, action: #selector(handleModeChange(_:)), for: .touchUpInside)
        }
        
        // Горизонтальный стек
        buttonStack.axis = .horizontal
        buttonStack.distribution = .fillEqually
        buttonStack.spacing = 12
        [dayButton, monthButton, yearButton].forEach { buttonStack.addArrangedSubview($0) }
        
        view.addSubview(buttonStack)
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            buttonStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            buttonStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            buttonStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            buttonStack.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        // Фон под кнопками
        let backgroundView = UIView()
        backgroundView.backgroundColor = UIColor(named: "specGray")
        backgroundView.layer.cornerRadius = 30
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.insertSubview(backgroundView, belowSubview: buttonStack)
        NSLayoutConstraint.activate([
            backgroundView.centerXAnchor.constraint(equalTo: buttonStack.centerXAnchor),
            backgroundView.centerYAnchor.constraint(equalTo: buttonStack.centerYAnchor),
            backgroundView.widthAnchor.constraint(equalTo: buttonStack.widthAnchor, constant: -10),
            backgroundView.heightAnchor.constraint(equalTo: buttonStack.heightAnchor, constant: 23)
        ])
        
        // Подсветка (зелёный пузырь)
        highlightView = UIView()
        highlightView.backgroundColor = UIColor(named: "lime")
        highlightView.translatesAutoresizingMaskIntoConstraints = false
        view.insertSubview(highlightView, belowSubview: buttonStack)
        
        highlightCenterXConstraint = highlightView.centerXAnchor.constraint(equalTo: dayButton.centerXAnchor)
        highlightWidthConstraint = highlightView.widthAnchor.constraint(equalTo: dayButton.widthAnchor, multiplier: 0.6)
        highlightCenterYConstraint = highlightView.centerYAnchor.constraint(equalTo: dayButton.centerYAnchor)
        highlightHeightConstraint = highlightView.heightAnchor.constraint(equalToConstant: 47)
        
        NSLayoutConstraint.activate([
            highlightCenterXConstraint,
            highlightWidthConstraint,
            highlightCenterYConstraint,
            highlightHeightConstraint
        ])
        highlightView.layer.cornerRadius = 47 / 2
        
        updateHighlightPosition(animated: false)
    }
    
    // MARK: - Обновление интерфейса
    private func updateUI() {
        updateContentVisibility(for: mode)
        updateButtonStates()
    }
    
    private func updateContentVisibility(for mode: CalendarViewMode) {
        dayVC.view.isHidden = mode != .day
        monthVC.view.isHidden = mode != .month
        yearVC.view.isHidden = mode != .year
    }
    
    private func updateButtonStates() {
        [dayButton, monthButton, yearButton].forEach {
            $0.setTitleColor(.white, for: .normal)
        }
        
        switch mode {
        case .day:
            dayButton.setTitleColor(UIColor(named: "specGray"), for: .normal)
        case .month:
            monthButton.setTitleColor(UIColor(named: "specGray"), for: .normal)
        case .year:
            yearButton.setTitleColor(UIColor(named: "specGray"), for: .normal)
        }
    }
    
    private func updateHighlightPosition(animated: Bool = false) {
        let selectedButton: UIButton = {
            switch mode {
            case .day: return dayButton
            case .month: return monthButton
            case .year: return yearButton
            }
        }()
        
        NSLayoutConstraint.deactivate([highlightCenterXConstraint, highlightWidthConstraint, highlightCenterYConstraint])
        highlightCenterXConstraint = highlightView.centerXAnchor.constraint(equalTo: selectedButton.centerXAnchor)
        highlightWidthConstraint = highlightView.widthAnchor.constraint(equalTo: selectedButton.widthAnchor, multiplier: 0.75)
        highlightCenterYConstraint = highlightView.centerYAnchor.constraint(equalTo: selectedButton.centerYAnchor)
        NSLayoutConstraint.activate([highlightCenterXConstraint, highlightWidthConstraint, highlightCenterYConstraint])
        
        if animated {
            // Сначала "сжимаем" пузырь
            highlightView.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            UIView.animate(withDuration: 0.3,
                           delay: 0,
                           usingSpringWithDamping: 0.7, //чем меньше тем сильнее прыгает
                           initialSpringVelocity: 0.8,
                           options: .curveEaseInOut,
                           animations: {
                self.view.layoutIfNeeded()
                self.highlightView.transform = .identity // возвращаем размер
            })
        } else {
            view.layoutIfNeeded()
            highlightView.transform = .identity
        }
    }
    
    // MARK: - Переключение режима
    @objc private func handleModeChange(_ sender: UIButton) {
        if sender == dayButton { mode = .day }
        else if sender == monthButton { mode = .month }
        else if sender == yearButton { mode = .year }
        updateHighlightPosition(animated: true)
    }
    
    class DayViewController: UIViewController {
        private let pieChartView = UIView()
        private let legendStackView = UIStackView()
        private let summaryStackView = UIStackView()
        private let storageKey = "transactions"
        private(set) var transactions: [Transaction] = []
        // MARK: - Public API (used by other screens)
        func addTransaction(_ transaction: Transaction) {
            transactions.append(transaction)
            TransactionStore.shared.save(transactions, for: selectedDate)
            reloadAndRedraw()
        }
        // --- 1) ADD property for button
        private var dateButtonRef: UIButton?

        // 1) Add selectedDate state + date formatter
        private var selectedDate: Date = Date() {
            didSet {
                loadTransactions()
                updateTotalLabel()
                reloadAndRedraw()
                updateDateButtonTitle()
            }
        }

        private let dateKeyFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "yyyy-MM-dd"
            return formatter
        }()

        private let displayDateFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "ru_RU")
            formatter.setLocalizedDateFormatFromTemplate("d MMMM yyyy")
            return formatter
        }()

        private func updateDateButtonTitle() {
            guard let button = dateButtonRef else { return }
            button.setTitle("\(displayDateFormatter.string(from: selectedDate)) ▾", for: .normal)
        }

        // --- 1) 8-color palette and map ---
        private let categoryColors: [UIColor] = [
            UIColor.systemBlue,
            UIColor.systemGreen,
            UIColor.systemOrange,
            UIColor.systemRed,
            UIColor.systemPurple,
            UIColor.systemPink,
            UIColor.systemTeal,
            UIColor.systemYellow
        ]

        private var colorMap: [String: UIColor] = [:]
        // --- 2) Stable color assignment helper ---
        private func color(for category: String) -> UIColor {
            if let existing = colorMap[category] {
                return existing
            }
            let color = categoryColors[colorMap.count % categoryColors.count]
            colorMap[category] = color
            return color
        }
        
        // 2) Add helper for per-day UserDefaults key

        private func saveTransactions() {
            TransactionStore.shared.save(transactions, for: selectedDate)
        }

        // 3) Update loadTransactions() to use TransactionStore
        private func loadTransactions() {
            transactions = TransactionStore.shared.get(for: selectedDate)
        }

        override func viewDidLoad() {
            super.viewDidLoad()
            // 6) Ensure default day = today
            selectedDate = Date()
            updateDateButtonTitle()

            let infoBox = UIView()
            infoBox.backgroundColor = UIColor(named: "specGray")
            infoBox.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(infoBox)

            let radius = 45
            let path = UIBezierPath(
                roundedRect: CGRect(x: 0, y: 0, width: view.bounds.width, height: view.bounds.height * 0.6),
                byRoundingCorners: [.topLeft, .topRight],
                cornerRadii: CGSize(width: radius, height: radius)
            )
            let maskLayer = CAShapeLayer()
            maskLayer.path = path.cgPath
            infoBox.layer.mask = maskLayer

            NSLayoutConstraint.activate([
                infoBox.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                infoBox.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                infoBox.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.6),
                infoBox.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 1),
            ])

            // Month+Date button (e.g., Апрель 11 2024 ▾)
            let now = Date()
            let fullFormatter = DateFormatter()
            fullFormatter.locale = Locale(identifier: "ru_RU")
            fullFormatter.setLocalizedDateFormatFromTemplate("d MMMM yyyy")

            let fullDateString = fullFormatter.string(from: now)

            let monthButton = UIButton(type: .system)
            monthButton.translatesAutoresizingMaskIntoConstraints = false
            monthButton.setTitle("\(fullDateString) ▾", for: .normal)
            monthButton.setTitleColor(UIColor(named: "lime"), for: .normal)
            monthButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
            monthButton.backgroundColor = UIColor(named: "specGray")
            monthButton.layer.cornerRadius = 12
            monthButton.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
            monthButton.addTarget(self, action: #selector(didTapDate), for: .touchUpInside)
            // --- 2) SAVE reference to button
            dateButtonRef = monthButton

            // MARK: - Top filters (Дата / Счет)
            let filtersStack = UIStackView()
            filtersStack.axis = .horizontal
            filtersStack.spacing = 10
            filtersStack.alignment = .center
            filtersStack.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(filtersStack)

            // Account button
            let accountButton = UIButton(type: .system)
            accountButton.translatesAutoresizingMaskIntoConstraints = false
            accountButton.setTitle("Счет ▾", for: .normal)
            accountButton.setTitleColor(UIColor(named: "lime"), for: .normal)
            accountButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
            accountButton.backgroundColor = UIColor(named: "specGray")
            accountButton.layer.cornerRadius = 12
            accountButton.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)

            filtersStack.addArrangedSubview(monthButton)
            filtersStack.addArrangedSubview(accountButton)

            NSLayoutConstraint.activate([
                filtersStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
                filtersStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10)
            ])

            let ellipse1 = UIImageView(image: UIImage(named: "ellipse1"))
            ellipse1.translatesAutoresizingMaskIntoConstraints = false

            view.addSubview(ellipse1)

            NSLayoutConstraint.activate([
                ellipse1.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.72),
                ellipse1.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -321),
                ellipse1.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20)
            ])

            let wastesLabel = UILabel()
            wastesLabel.text = "Сумма:"
            wastesLabel.textColor = .white
            wastesLabel.font = UIFont.systemFont(ofSize: 25, weight: .bold)
            wastesLabel.textAlignment = .center
            wastesLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(wastesLabel)
            NSLayoutConstraint.activate([
                wastesLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 35),
                wastesLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 310)
            ])

            // perDayLabel as a property
            perDayLabel.translatesAutoresizingMaskIntoConstraints = false
            perDayLabel.textColor = UIColor(named: "lime") ?? .green
            perDayLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
            perDayLabel.textAlignment = .center
            view.addSubview(perDayLabel)

            NSLayoutConstraint.activate([
                perDayLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 130),
                perDayLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 314)
            ])
            transactions = TransactionStore.shared.get(for: selectedDate)
            updateTotalLabel()
            setupPieChart()
            updateDateButtonTitle()
        }


        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            DispatchQueue.main.async {
                self.transactions = TransactionStore.shared.get(for: self.selectedDate)
                self.updateTotalLabel()
                self.reloadAndRedraw()
            }
        }

        // perDayLabel property
        private let perDayLabel = UILabel()

        private func updateTotalLabel() {
            let total = transactions.reduce(0) { $0 + $1.amount }
            perDayLabel.text = "\(Int(total)) ₽"
        }

        private func setupPieChart() {
            pieChartView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(pieChartView)
            pieChartView.backgroundColor = .clear

            NSLayoutConstraint.activate([
                pieChartView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
                pieChartView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 70),
                pieChartView.widthAnchor.constraint(equalToConstant: 200),
                pieChartView.heightAnchor.constraint(equalToConstant: 200)
            ])

            // Setup legendStackView
            legendStackView.axis = .vertical
            legendStackView.spacing = 4
            legendStackView.alignment = .leading
            legendStackView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(legendStackView)

            NSLayoutConstraint.activate([
                legendStackView.centerYAnchor.constraint(equalTo: pieChartView.centerYAnchor),
                legendStackView.leadingAnchor.constraint(equalTo: pieChartView.trailingAnchor, constant: 12),
                legendStackView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16)
            ])

            // Setup summaryStackView (category totals)
            summaryStackView.axis = .vertical
            summaryStackView.spacing = 6
            summaryStackView.alignment = .fill
            summaryStackView.distribution = .fill
            summaryStackView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(summaryStackView)

            NSLayoutConstraint.activate([
                summaryStackView.topAnchor.constraint(equalTo: pieChartView.bottomAnchor, constant: 100),
                summaryStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
                summaryStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
            ])

            DispatchQueue.main.async {
                self.reloadAndRedraw()
            }
        }
        private func reloadAndRedraw() {
            colorMap.removeAll()
            pieChartView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
            summaryStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
            legendStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

            updateTotalLabel()
            drawPieChart()
        }

        @objc func didTapDate() {
            let picker = UIDatePicker()
            picker.datePickerMode = .date
            picker.preferredDatePickerStyle = .wheels
            picker.date = Date()
            picker.maximumDate = Date()

            let alert = UIAlertController(title: "Выберите дату", message: nil, preferredStyle: .actionSheet)
            alert.view.addSubview(picker)

            picker.frame = CGRect(x: 0, y: 40, width: alert.view.bounds.width, height: 200)
            alert.view.heightAnchor.constraint(equalToConstant: 300).isActive = true

            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { [weak self] _ in
                guard let self = self else { return }
                self.selectedDate = picker.date
                self.updateDateButtonTitle()
            }))

            self.present(alert, animated: true)
        }


        private func drawPieChart() {
            pieChartView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
            guard pieChartView.bounds.width > 0 else { return }

            let expenses = transactions.filter { $0.type == "expense" }

            // Clear legend before drawing
            legendStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

            // Build totals per category
            let grouped = Dictionary(grouping: expenses, by: { $0.category })
            let totalsByCategory = grouped.map { (category, items) in
                (category, items.reduce(0) { $0 + $1.amount })
            }
            .sorted { $0.0 < $1.0 }

            guard !expenses.isEmpty else {
                let center = CGPoint(
                    x: pieChartView.bounds.width / 2,
                    y: pieChartView.bounds.height / 2
                )

                let radius = min(pieChartView.bounds.width, pieChartView.bounds.height) / 2 - 10

                let path = UIBezierPath(
                    arcCenter: center,
                    radius: radius,
                    startAngle: 0,
                    endAngle: 2 * .pi,
                    clockwise: true
                )

                let layer = CAShapeLayer()
                layer.path = path.cgPath
                layer.fillColor = (UIColor(named: "lime") ?? UIColor.systemGreen).cgColor
                layer.strokeColor = UIColor.black.withAlphaComponent(0.2).cgColor
                layer.lineWidth = 1.5

                pieChartView.layer.addSublayer(layer)

                // donut hole (empty state too)
                let holeRadius = radius * 0.55
                let holePath = UIBezierPath(
                    ovalIn: CGRect(
                        x: center.x - holeRadius,
                        y: center.y - holeRadius,
                        width: holeRadius * 2,
                        height: holeRadius * 2
                    )
                )

                let holeLayer = CAShapeLayer()
                holeLayer.path = holePath.cgPath
                holeLayer.fillColor = UIColor(named: "backgroundColor")?.cgColor ?? UIColor.black.cgColor
                holeLayer.strokeColor = UIColor.clear.cgColor

                pieChartView.layer.addSublayer(holeLayer)

                // clear legend
                legendStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
                summaryStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

                return
            }

            let sortedCategories = grouped.keys.sorted()

            if grouped.count == 1 {
                let total = expenses.reduce(0) { $0 + $1.amount }
                guard total > 0 else { return }

                let center = CGPoint(
                    x: pieChartView.bounds.width / 2,
                    y: pieChartView.bounds.height / 2
                )
                let radius = min(pieChartView.bounds.width, pieChartView.bounds.height) / 2 - 10

                let path = UIBezierPath(arcCenter: center,
                                        radius: radius,
                                        startAngle: 0,
                                        endAngle: 2 * .pi,
                                        clockwise: true)

                let shape = CAShapeLayer()
                shape.path = path.cgPath
                // --- 6) Use stable color for single category ---
                shape.fillColor = color(for: sortedCategories.first ?? "default").cgColor
                shape.strokeColor = UIColor.black.withAlphaComponent(0.2).cgColor
                shape.lineWidth = 1.5

                pieChartView.layer.addSublayer(shape)

                // Add legend for single category
                let legendRow = UIStackView()
                legendRow.axis = .horizontal
                legendRow.spacing = 12
                legendRow.alignment = .center
                legendRow.distribution = .fill

                let colorBox = UIView()
                colorBox.backgroundColor = color(for: sortedCategories.first ?? "default")
                colorBox.translatesAutoresizingMaskIntoConstraints = false
                colorBox.widthAnchor.constraint(equalToConstant: 14).isActive = true
                colorBox.heightAnchor.constraint(equalToConstant: 14).isActive = true
                colorBox.layer.cornerRadius = 3

                let label = UILabel()
                label.text = sortedCategories.first ?? ""
                label.textColor = .white
                label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)

                legendRow.addArrangedSubview(colorBox)
                legendRow.addArrangedSubview(label)
                legendStackView.addArrangedSubview(legendRow)

                // Fill summaryStackView (category + sum, bank-style layout)
                summaryStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
                for (category, total) in totalsByCategory {
                    // --- 5) Improved summary row (single category case) ---
                    let row = UIStackView()
                    row.axis = .horizontal
                    row.spacing = 12
                    row.alignment = .center
                    row.distribution = .fill

                    let categoryLabel = UILabel()
                    categoryLabel.text = category
                    categoryLabel.textColor = .white
                    categoryLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
                    categoryLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

                    let amountLabel = UILabel()
                    amountLabel.text = "\(Int(total))"
                    amountLabel.textColor = UIColor(named: "lime") ?? .green
                    amountLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
                    amountLabel.textAlignment = .right
                    amountLabel.setContentHuggingPriority(.required, for: .horizontal)
                    amountLabel.widthAnchor.constraint(equalToConstant: 80).isActive = true

                    let spacer = UIView()

                    row.addArrangedSubview(categoryLabel)
                    row.addArrangedSubview(spacer)
                    row.addArrangedSubview(amountLabel)

                    summaryStackView.addArrangedSubview(row)
                }
                // Center hole (donut effect)
                let holeRadius = radius * 0.55
                let holePath = UIBezierPath(
                    ovalIn: CGRect(
                        x: center.x - holeRadius,
                        y: center.y - holeRadius,
                        width: holeRadius * 2,
                        height: holeRadius * 2
                    )
                )

                let holeLayer = CAShapeLayer()
                holeLayer.path = holePath.cgPath
                holeLayer.fillColor = UIColor(named: "backgroundColor")?.cgColor ?? UIColor.black.cgColor
                holeLayer.strokeColor = UIColor.clear.cgColor

                pieChartView.layer.addSublayer(holeLayer)

                return
            }

            let sorted = grouped
                .map { (category, items) in
                    (category, items.reduce(0) { $0 + $1.amount })
                }
                .sorted { $0.0 < $1.0 }

            let data = sorted.map { $0.1 }

            let total = data.reduce(0, +)
            guard total > 0 else { return }

            // --- 7) Build legend for categories with stable colors ---
            for (index, category) in sortedCategories.enumerated() {
                let legendRow = UIStackView()
                legendRow.axis = .horizontal
                legendRow.spacing = 12
                legendRow.alignment = .center
                legendRow.distribution = .fill

                let colorBox = UIView()
                let category = sortedCategories[index]
                colorBox.backgroundColor = color(for: category)
                colorBox.translatesAutoresizingMaskIntoConstraints = false
                colorBox.widthAnchor.constraint(equalToConstant: 14).isActive = true
                colorBox.heightAnchor.constraint(equalToConstant: 14).isActive = true
                colorBox.layer.cornerRadius = 3

                let label = UILabel()
                label.text = category
                label.textColor = .white
                label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)

                legendRow.addArrangedSubview(colorBox)
                legendRow.addArrangedSubview(label)

                legendStackView.addArrangedSubview(legendRow)
            }

            // --- 5) Improved summary row (multi-category case) ---
            summaryStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
            for (category, total) in totalsByCategory {
                let row = UIStackView()
                row.axis = .horizontal
                row.spacing = 12
                row.alignment = .center
                row.distribution = .fill

                let categoryLabel = UILabel()
                categoryLabel.text = category
                categoryLabel.textColor = .white
                categoryLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
                categoryLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

                let amountLabel = UILabel()
                amountLabel.text = "\(Int(total))"
                amountLabel.textColor = UIColor(named: "lime") ?? .green
                amountLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
                amountLabel.textAlignment = .right
                amountLabel.setContentHuggingPriority(.required, for: .horizontal)
                amountLabel.widthAnchor.constraint(equalToConstant: 80).isActive = true

                let spacer = UIView()

                row.addArrangedSubview(categoryLabel)
                row.addArrangedSubview(spacer)
                row.addArrangedSubview(amountLabel)

                summaryStackView.addArrangedSubview(row)
            }

            var startAngle: CGFloat = -.pi / 2
            let center = CGPoint(
                x: pieChartView.bounds.width / 2,
                y: pieChartView.bounds.height / 2
            )
            let radius = min(pieChartView.bounds.width, pieChartView.bounds.height) / 2 - 10

            // --- 6) Pie chart slices use stable color assignment ---
            for (index, value) in data.enumerated() {
                let percent = value / total
                let endAngle = startAngle + 2 * .pi * CGFloat(percent)

                let path = UIBezierPath()
                path.move(to: center)
                path.addArc(withCenter: center,
                            radius: radius,
                            startAngle: startAngle,
                            endAngle: endAngle,
                            clockwise: true)

                let shape = CAShapeLayer()
                let category = sortedCategories[index]
                shape.path = path.cgPath
                shape.fillColor = color(for: category).cgColor
                shape.strokeColor = UIColor.black.withAlphaComponent(0.2).cgColor
                shape.lineWidth = 1.5

                pieChartView.layer.addSublayer(shape)

                startAngle = endAngle
            }

            // Center hole (donut effect)
            let holeRadius = radius * 0.55
            let holePath = UIBezierPath(
                ovalIn: CGRect(
                    x: center.x - holeRadius,
                    y: center.y - holeRadius,
                    width: holeRadius * 2,
                    height: holeRadius * 2
                )
            )

            let holeLayer = CAShapeLayer()
            holeLayer.path = holePath.cgPath
            holeLayer.fillColor = UIColor(named: "backgroundColor")?.cgColor ?? UIColor.black.cgColor
            holeLayer.strokeColor = UIColor.clear.cgColor

            pieChartView.layer.addSublayer(holeLayer)
        }
    }
    
    class MonthViewController: UIViewController {
        override func viewDidLoad() {
            super.viewDidLoad()
            view.backgroundColor = UIColor(named: "backgroundGray")
            
            let infoBox = UIView()
            infoBox.backgroundColor = UIColor(named: "specGray")
            infoBox.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(infoBox)
            
            let radius = 45
            let path = UIBezierPath(
                roundedRect: CGRect(x: 0, y: 0, width: view.bounds.width, height: view.bounds.height * 0.6),
                byRoundingCorners: [.topLeft, .topRight],
                cornerRadii: CGSize(width: radius, height: radius)
            )
            let maskLayer = CAShapeLayer()
            maskLayer.path = path.cgPath
            infoBox.layer.mask = maskLayer
            
            NSLayoutConstraint.activate([
                infoBox.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                infoBox.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                infoBox.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.6),
                infoBox.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 1),
            ])
            
            
            let ellipse1 = UIImageView(image: UIImage(named: "ellipse1"))
            ellipse1.translatesAutoresizingMaskIntoConstraints = false
            
            view.addSubview(ellipse1)
            
            NSLayoutConstraint.activate([
                ellipse1.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.72),
                ellipse1.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -321),
                ellipse1.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20)
            ])
            
            
            
            
            
            let wastesLabel = UILabel()
            wastesLabel.text = "Траты:"
            wastesLabel.textColor = .white
            wastesLabel.font = UIFont.systemFont(ofSize: 25, weight: .bold)
            wastesLabel.textAlignment = .center
            wastesLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(wastesLabel)
            NSLayoutConstraint.activate([
                wastesLabel.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.4),
                wastesLabel.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.9)
            ])
            
            
            
            let perMonthLabel = UILabel()
            let attributed = NSAttributedString(
                string: "За месяц",
                attributes: [
                    .foregroundColor: UIColor(named: "lime")!,
                    .underlineStyle: NSUnderlineStyle.single.rawValue,
                    .font: UIFont.systemFont(ofSize: 22, weight: .bold)
                ]
            )
            
            perMonthLabel.attributedText = attributed
            perMonthLabel.textAlignment = .center
            perMonthLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
            perMonthLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(perMonthLabel)
            
            
            NSLayoutConstraint.activate([
                perMonthLabel.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.88),
                perMonthLabel.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.903)
            ])
            
            
        }
    }
    
    class YearViewController: UIViewController {
        override func viewDidLoad() {
            super.viewDidLoad()
            view.backgroundColor = UIColor(named: "backgroundGray")
            
            let infoBox = UIView()
            infoBox.backgroundColor = UIColor(named: "specGray")
            infoBox.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(infoBox)
            
            let radius = 45
            let path = UIBezierPath(
                roundedRect: CGRect(x: 0, y: 0, width: view.bounds.width, height: view.bounds.height * 0.6),
                byRoundingCorners: [.topLeft, .topRight],
                cornerRadii: CGSize(width: radius, height: radius)
            )
            let maskLayer = CAShapeLayer()
            maskLayer.path = path.cgPath
            infoBox.layer.mask = maskLayer
            
            NSLayoutConstraint.activate([
                infoBox.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                infoBox.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                infoBox.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.6),
                infoBox.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 1),
            ])
            
            
            let ellipse1 = UIImageView(image: UIImage(named: "ellipse1"))
            ellipse1.translatesAutoresizingMaskIntoConstraints = false
            
            view.addSubview(ellipse1)
            
            NSLayoutConstraint.activate([
                ellipse1.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.72),
                ellipse1.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -321),
                ellipse1.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20)
            ])
            
            
            
            
            
            let wastesLabel = UILabel()
            wastesLabel.text = "Траты:"
            wastesLabel.textColor = .white
            wastesLabel.font = UIFont.systemFont(ofSize: 25, weight: .bold)
            wastesLabel.textAlignment = .center
            wastesLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(wastesLabel)
            NSLayoutConstraint.activate([
                wastesLabel.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.4),
                wastesLabel.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.9)
            ])
            
            
            
            let perMonthLabel = UILabel()
            let attributed = NSAttributedString(
                string: "За год",
                attributes: [
                    .foregroundColor: UIColor(named: "lime")!,
                    .underlineStyle: NSUnderlineStyle.single.rawValue,
                    .font: UIFont.systemFont(ofSize: 22, weight: .bold)
                ]
            )
            
            perMonthLabel.attributedText = attributed
            perMonthLabel.textAlignment = .center
            perMonthLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
            perMonthLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(perMonthLabel)
            
            
            NSLayoutConstraint.activate([
                perMonthLabel.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.88),
                perMonthLabel.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.903)
            ])
            
            
        }
    }
}


func clearAllSavedTransactions() {
    let defaults = UserDefaults.standard

    for key in defaults.dictionaryRepresentation().keys {
        if key.hasPrefix("savedExpenses_") {
            defaults.removeObject(forKey: key)
        }
    }
}
