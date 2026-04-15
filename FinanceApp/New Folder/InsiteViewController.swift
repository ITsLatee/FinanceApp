import UIKit
import Foundation

class InsiteViewController: UIViewController {
    // MARK: - UI

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Инсайты"
        label.textColor = UIColor(named: "lime")
        label.font = UIFont.boldSystemFont(ofSize: 32)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "backgroundColor")

        view.addSubview(titleLabel)
        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            stackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])

        renderInsights()
    }

    // MARK: - Insights

    private func renderInsights() {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let transactions = TransactionStore.shared.get(for: Date())
            .filter { $0.type == "expense" }

        let total = transactions.reduce(0) { $0 + $1.amount }

        // 1. Главный инсайт
        let mainText = total > 0
            ? "Вы потратили \(Int(total)) ₽ сегодня"
            : "Нет расходов за сегодня"

        stackView.addArrangedSubview(makeCard(title: "💰 Расходы", value: mainText))

        // 2. Топ категория
        let grouped = Dictionary(grouping: transactions, by: { $0.category })
        let top = grouped.mapValues { $0.reduce(0) { $0 + $1.amount } }
            .sorted { $0.value > $1.value }

        if let topCategory = top.first {
            let percent = Int((topCategory.value / total) * 100)
            let text = "\(topCategory.key) — \(percent)%"
            stackView.addArrangedSubview(makeCard(title: "🔥 Топ категория", value: text))
        }

        // 3. Совет
        if let topCategory = top.first {
            let advice = topCategory.value > total * 0.5
                ? "Вы тратите слишком много на \(topCategory.key). Попробуйте сократить."
                : "Расходы распределены нормально."

            stackView.addArrangedSubview(makeCard(title: "💡 Совет", value: advice))
        }

        // 4. Прогноз
        let forecast = total * 30
        let forecastText = "При таком темпе: ~\(Int(forecast)) ₽/месяц"
        stackView.addArrangedSubview(makeCard(title: "🔮 Прогноз", value: forecastText))
    }

    // MARK: - Card UI

    private func makeCard(title: String, value: String) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor.darkGray
        container.layer.cornerRadius = 16

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.textColor = .white
        valueLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        valueLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])

        return container
    }
}
