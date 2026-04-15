import UIKit

class WelcomeScreen: UIViewController {
    
    private var initialButtonCenterX: CGFloat = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = (UIColor(named: "specGray"))
        
        let WelcomeLabel1 = UILabel()
        WelcomeLabel1.text = "Добро"
        WelcomeLabel1.font = UIFont.systemFont(ofSize: 40, weight: .bold)
        WelcomeLabel1.textColor = UIColor(named: "lime")
        WelcomeLabel1.textAlignment = .center
        WelcomeLabel1.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(WelcomeLabel1)
        
        NSLayoutConstraint.activate([
            WelcomeLabel1.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 80),
            WelcomeLabel1.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        
        let WelcomeLabel2 = UILabel()
        WelcomeLabel2.text = "пожаловать!"
        WelcomeLabel2.font = UIFont.systemFont(ofSize: 40, weight: .bold)
        WelcomeLabel2.textColor = UIColor(named: "lime")
        WelcomeLabel2.textAlignment = .center
        WelcomeLabel2.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(WelcomeLabel2)
        
        NSLayoutConstraint.activate([
            WelcomeLabel2.topAnchor.constraint(equalTo: WelcomeLabel1.bottomAnchor, constant: 15),
            WelcomeLabel2.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        
        
        let fullText = "Контролируй свои траты"
        let words = fullText.split(separator: " ")
        
        let lastWord = String(words.last ?? "")
        let otherWords = words.dropLast().joined(separator: " ")
        
        let attributed = NSMutableAttributedString(
            string: otherWords + " " + lastWord,
            attributes: [
                .foregroundColor: UIColor.white,
                .font: UIFont.systemFont(ofSize: 25, weight: .bold)
            ]
        )
        
        // красим последнее слово
        attributed.addAttribute(
            .foregroundColor,
            value: UIColor(named: "lime") ?? UIColor.white,
            range: NSRange(location: attributed.length - lastWord.count, length: lastWord.count)
        )
        
        let WelcomeLabel3 = UILabel()
        WelcomeLabel3.translatesAutoresizingMaskIntoConstraints = false
        WelcomeLabel3.textAlignment = .center
        WelcomeLabel3.textColor = .white
        view.addSubview(WelcomeLabel3)
        
        WelcomeLabel3.attributedText = attributed
        
        NSLayoutConstraint.activate([
            WelcomeLabel3.topAnchor.constraint(equalTo: WelcomeLabel2.bottomAnchor, constant: 30),
            WelcomeLabel3.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        
        //MARK: Swipe button
        let swipeButtonLabel = UILabel()
        swipeButtonLabel.text = "Продолжить"
        swipeButtonLabel.textAlignment = .center
        swipeButtonLabel.textColor = UIColor(named: "specGray")
        swipeButtonLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        swipeButtonLabel.backgroundColor = UIColor(named: "lime")
        swipeButtonLabel.layer.cornerRadius = 35
        swipeButtonLabel.clipsToBounds = true
        swipeButtonLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(swipeButtonLabel)
        swipeButtonLabel.tag = 999
        
        NSLayoutConstraint.activate([
            swipeButtonLabel.topAnchor.constraint(equalTo: WelcomeLabel3.bottomAnchor, constant: 345),
            swipeButtonLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            swipeButtonLabel.widthAnchor.constraint(equalToConstant: 300),
            swipeButtonLabel.heightAnchor.constraint(equalToConstant: 70)
        ])
        
        let swipeButton = UIButton(type: .system)
        swipeButton.setImage(UIImage(named: "arrow"), for: .normal)
        swipeButton.layer.cornerRadius = 30
        swipeButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(swipeButton)
        
        NSLayoutConstraint.activate([
            swipeButton.topAnchor.constraint(equalTo: WelcomeLabel3.bottomAnchor, constant: 350),
            swipeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 55),
            swipeButton.widthAnchor.constraint(equalToConstant: 60),
            swipeButton.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        swipeButton.addGestureRecognizer(panGesture)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let swipeButton = view.subviews.first(where: { $0 is UIButton }) {
            initialButtonCenterX = swipeButton.center.x
        }
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let button = gesture.view else { return }
        let translation = gesture.translation(in: view)
        
        switch gesture.state {
        case .changed:
            let newCenterX = button.center.x + translation.x
            let halfButtonWidth = button.bounds.width / 2
            let leftLimit = self.initialButtonCenterX
            let multiplier: CGFloat = 0.86
            let rightLimit = view.bounds.width * multiplier - halfButtonWidth
            
            // Ограничиваем движение кнопки по горизонтали в пределах экрана
            if newCenterX >= leftLimit && newCenterX <= rightLimit {
                button.center.x = newCenterX
            }
            gesture.setTranslation(.zero, in: view)
        case .ended:
            _ = button.bounds.width / 2
            let multiplier: CGFloat = 0.86
            let rightLimit = view.bounds.width * multiplier - (button.bounds.width / 2)
            // Проверяем, "упёрлась" ли кнопка в правый край
            if button.center.x >= rightLimit - 5 {
                UIView.animate(withDuration: 0.25, animations: {
                    button.alpha = 0
                }) { _ in
                    let nextVC = CustomTabBarController()
                    nextVC.modalPresentationStyle = .fullScreen
                    self.present(nextVC, animated: true)
                }
            } else {
                UIView.animate(withDuration: 0.25) {
                    button.center.x = self.initialButtonCenterX
                }
            }
        default:
            break
        }
    }
}
