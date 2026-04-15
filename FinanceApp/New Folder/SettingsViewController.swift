import UIKit

enum Currency: String {
    case rub = "RUB"
    case usd = "USD"
    case eur = "EUR"
    
    static var current: Currency {
        let value = UserDefaults.standard.string(forKey: "selectedCurrency") ?? "RUB"
        return Currency(rawValue: value) ?? .rub
    }
    
    var symbol: String {
        switch self {
        case .rub: return "₽"
        case .usd: return "$"
        case .eur: return "€"
        }
    }
}

extension Notification.Name {
    static let currencyChanged = Notification.Name("currencyChanged")
}

class SettingsViewController: UIViewController {
    var username: String? {
        didSet {
            let displayName: String? = {
                if let name = username, !name.isEmpty {
                    return name.prefix(1).uppercased() + name.dropFirst()
                } else {
                    return username
                }
            }()
            nicknameLabel?.text = displayName
            if let name = displayName {
                if name.count > 10 {
                    nicknameLabel?.font = UIFont.systemFont(ofSize: 23, weight: .bold)
                } else {
                    nicknameLabel?.font = UIFont.systemFont(ofSize: 25, weight: .bold)
                }
            }
        }
    }

    private var nicknameLabel: UILabel!
    private var avatarImageView: UIImageView!
    private var containerView: UIView!
    private var currencyButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "backgroundColor")
    

        let dropView = UIImageView(image: UIImage(named: "drop"))
        dropView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dropView)
        dropView.isUserInteractionEnabled = false

        let dropImage = UIImage(named: "drop")
        let aspectRatio = (dropImage?.size.height ?? 1) / (dropImage?.size.width ?? 1)

        NSLayoutConstraint.activate([
            dropView.topAnchor.constraint(equalTo: view.topAnchor),
            dropView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dropView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dropView.heightAnchor.constraint(equalTo: dropView.widthAnchor, multiplier: aspectRatio)
        ])
        
        let editButton = UIButton()
        editButton.setImage(UIImage(named: "edit"), for: .normal)
        editButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(editButton)
        view.bringSubviewToFront(editButton)
        editButton.addTarget(self, action: #selector(editButtonTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            editButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            editButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            editButton.widthAnchor.constraint(equalToConstant: 32),
            editButton.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .clear
        view.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.heightAnchor.constraint(equalToConstant: 220)
        ])
        view.bringSubviewToFront(editButton)

        avatarImageView = UIImageView()
        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 60
        containerView.addSubview(avatarImageView)

        NSLayoutConstraint.activate([
            avatarImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            avatarImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            avatarImageView.widthAnchor.constraint(equalToConstant: 120),
            avatarImageView.heightAnchor.constraint(equalToConstant: 120)
        ])

        // Загружаем сохранённое фото или ставим дефолтный аватар
        if let imageData = UserDefaults.standard.data(forKey: "profileImage"),
           let image = UIImage(data: imageData) {
            avatarImageView.image = image
        } else {
            avatarImageView.image = UIImage(named: "avatar")
        }
        
        let drop2View = UIImageView(image: UIImage(named: "drop2"))
        drop2View.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(drop2View)

        NSLayoutConstraint.activate([
            drop2View.topAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -35),
            drop2View.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            drop2View.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.5),
            drop2View.heightAnchor.constraint(equalTo: drop2View.widthAnchor, multiplier: 0.4)
        ])
        
        nicknameLabel = UILabel()
        nicknameLabel.translatesAutoresizingMaskIntoConstraints = false
        nicknameLabel.font = UIFont.systemFont(ofSize: 25, weight: .bold)
        nicknameLabel.textColor = UIColor(named: "specGray")
        view.addSubview(nicknameLabel)

        NSLayoutConstraint.activate([
            nicknameLabel.topAnchor.constraint(equalTo: drop2View.bottomAnchor, constant: -55),
            nicknameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])

        // MARK: - Currency UI
        let currencyTitleLabel = UILabel()
        currencyTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        currencyTitleLabel.text = "Выбранная валюта:"
        currencyTitleLabel.textColor = .white
        currencyTitleLabel.font = UIFont.systemFont(ofSize: 25, weight: .bold)
        currencyTitleLabel.textAlignment = .center
        view.addSubview(currencyTitleLabel)

        currencyButton = UIButton()
        currencyButton.translatesAutoresizingMaskIntoConstraints = false
        currencyButton.backgroundColor = UIColor(named: "specGray")
        currencyButton.layer.cornerRadius = 15
        currencyButton.setTitle(Currency.current.symbol, for: .normal)
        currencyButton.setTitleColor(.white, for: .normal)
        currencyButton.titleLabel?.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        view.addSubview(currencyButton)

        currencyButton.isUserInteractionEnabled = true

        currencyButton.addAction(UIAction { [weak self] _ in
            guard let self = self else { return }

            let alert = UIAlertController(title: "Выберите валюту", message: nil, preferredStyle: .actionSheet)

            let rubAction = UIAlertAction(title: "Рубли ₽", style: .default) { _ in
                UserDefaults.standard.set("RUB", forKey: "selectedCurrency")
                NotificationCenter.default.post(name: .currencyChanged, object: nil)
                self.currencyButton.setTitle(Currency.current.symbol, for: .normal)
            }

            let usdAction = UIAlertAction(title: "Доллары $", style: .default) { _ in
                UserDefaults.standard.set("USD", forKey: "selectedCurrency")
                NotificationCenter.default.post(name: .currencyChanged, object: nil)
                self.currencyButton.setTitle(Currency.current.symbol, for: .normal)
            }

            let eurAction = UIAlertAction(title: "Евро €", style: .default) { _ in
                UserDefaults.standard.set("EUR", forKey: "selectedCurrency")
                NotificationCenter.default.post(name: .currencyChanged, object: nil)
                self.currencyButton.setTitle(Currency.current.symbol, for: .normal)
            }

            let cancelAction = UIAlertAction(title: "Отмена", style: .cancel)

            alert.addAction(rubAction)
            alert.addAction(usdAction)
            alert.addAction(eurAction)
            alert.addAction(cancelAction)

            self.present(alert, animated: true)
        }, for: .touchUpInside)

        NSLayoutConstraint.activate([
            currencyTitleLabel.topAnchor.constraint(equalTo: nicknameLabel.bottomAnchor, constant: 50),
            currencyTitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            currencyButton.topAnchor.constraint(equalTo: currencyTitleLabel.bottomAnchor, constant: 20),
            currencyButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            currencyButton.widthAnchor.constraint(equalToConstant: 70),
            currencyButton.heightAnchor.constraint(equalToConstant: 70)
        ])
        
        // MARK: - Dark mode row
        let darkModeLabel = UILabel()
        darkModeLabel.translatesAutoresizingMaskIntoConstraints = false
        darkModeLabel.text = "Темная тема"
        darkModeLabel.textAlignment = .left
        darkModeLabel.textColor = .white
        darkModeLabel.font = UIFont.systemFont(ofSize: 25, weight: .bold)

        let darkModeSwitch = UISwitch()
        darkModeSwitch.translatesAutoresizingMaskIntoConstraints = false

        if UserDefaults.standard.object(forKey: "darkModeEnabled") == nil {
            darkModeSwitch.isOn = true
            UserDefaults.standard.set(true, forKey: "darkModeEnabled")
        } else {
            darkModeSwitch.isOn = UserDefaults.standard.bool(forKey: "darkModeEnabled")
        }

        darkModeSwitch.onTintColor = UIColor(named: "lime")
        darkModeSwitch.addTarget(self, action: #selector(darkModeChanged(_:)), for: .valueChanged)

        let darkStack = UIStackView(arrangedSubviews: [darkModeLabel, darkModeSwitch])
        darkStack.translatesAutoresizingMaskIntoConstraints = false
        darkStack.axis = .horizontal
        darkStack.alignment = .center
        darkStack.distribution = .fill
        darkStack.spacing = 40

        view.addSubview(darkStack)
        darkStack.isUserInteractionEnabled = true

        let swipe = UISwipeGestureRecognizer(target: self, action: #selector(darkSwipe))
        swipe.direction = .left
        darkStack.addGestureRecognizer(swipe)

        let darkSubtitleLabel = UILabel()
        darkSubtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        darkSubtitleLabel.text = "временно не работает"
        darkSubtitleLabel.textColor = UIColor(named: "specGray")
        darkSubtitleLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        darkSubtitleLabel.textAlignment = .center
        view.addSubview(darkSubtitleLabel)

        NSLayoutConstraint.activate([
            darkStack.topAnchor.constraint(equalTo: currencyButton.bottomAnchor, constant: 30),
            darkStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            darkStack.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            darkStack.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),
            darkSubtitleLabel.topAnchor.constraint(equalTo: darkStack.bottomAnchor, constant: 6),
            darkSubtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])

        // MARK: - About developer button
        let aboutButton = UIButton(type: .system)
        aboutButton.translatesAutoresizingMaskIntoConstraints = false
        aboutButton.backgroundColor = UIColor(named: "lime")
        aboutButton.setTitle("О разработчике", for: .normal)
        aboutButton.setTitleColor(UIColor(named: "specGray"), for: .normal)
        aboutButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        aboutButton.layer.cornerRadius = 15

        view.addSubview(aboutButton)

        NSLayoutConstraint.activate([
            aboutButton.topAnchor.constraint(equalTo: darkStack.bottomAnchor, constant: 40),
            aboutButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            aboutButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            aboutButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            aboutButton.heightAnchor.constraint(equalToConstant: 44)
        ])

        // MARK: - App version row
        let versionLabel = UILabel()
        versionLabel.translatesAutoresizingMaskIntoConstraints = false
        versionLabel.text = "Версия приложения:"
        versionLabel.textColor = .white
        versionLabel.textAlignment = .center
        versionLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        view.addSubview(versionLabel)

        let versionContainer = UIView()
        versionContainer.translatesAutoresizingMaskIntoConstraints = false
        versionContainer.backgroundColor = UIColor(named: "lime")
        versionContainer.layer.cornerRadius = 10

        let versionValueLabel = UILabel()
        versionValueLabel.translatesAutoresizingMaskIntoConstraints = false
        versionValueLabel.text = "1.0"
        versionValueLabel.textColor = UIColor(named: "specGray")
        versionValueLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)

        versionContainer.addSubview(versionValueLabel)
        view.addSubview(versionContainer)

        NSLayoutConstraint.activate([
            versionLabel.topAnchor.constraint(equalTo: aboutButton.bottomAnchor, constant: 40),
            versionLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            versionContainer.topAnchor.constraint(equalTo: versionLabel.bottomAnchor, constant: 8),
            versionContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            versionContainer.heightAnchor.constraint(equalToConstant: 30),
            versionContainer.widthAnchor.constraint(equalToConstant: 70),

            versionValueLabel.centerXAnchor.constraint(equalTo: versionContainer.centerXAnchor),
            versionValueLabel.centerYAnchor.constraint(equalTo: versionContainer.centerYAnchor)
        ])

        // set initial text if username was already set
        if let name = username, !name.isEmpty {
            let capitalized = name.prefix(1).uppercased() + name.dropFirst()
            nicknameLabel.text = capitalized
            if capitalized.count > 10 {
                nicknameLabel.font = UIFont.systemFont(ofSize: 23, weight: .bold)
            } else {
                nicknameLabel.font = UIFont.systemFont(ofSize: 25, weight: .bold)
            }
        } else {
            nicknameLabel.text = username
        }
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateName),
            name: Notification.Name("userNameUpdated"),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateAvatar),
            name: Notification.Name("profileImageUpdated"),
            object: nil
        )
    }
    
    @objc func updateName() {
        username = UserDefaults.standard.string(forKey: "userName")
        updateAvatar()
    }
    
    @objc private func updateAvatar() {
        if let imageData = UserDefaults.standard.data(forKey: "profileImage"),
           let image = UIImage(data: imageData) {
            avatarImageView.image = image
        } else {
            avatarImageView.image = UIImage(named: "avatar")
        }
    }
    
    @objc func editButtonTapped() {
        let editVC = EditProfileViewController()
        if let nav = navigationController {
            nav.pushViewController(editVC, animated: true)
        } else {
            print("navigationController == nil! Используем present")
            present(editVC, animated: true)
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let name = UserDefaults.standard.string(forKey: "userName") ?? "Пользователь"
        let capitalizedName = name.prefix(1).uppercased() + name.dropFirst()
        username = capitalizedName
        
        // обновляем аватар при возвращении на экран
        if let imageData = UserDefaults.standard.data(forKey: "profileImage"),
           let image = UIImage(data: imageData) {
            avatarImageView.image = image
        } else {
            avatarImageView.image = UIImage(named: "avatar")
        }
        currencyButton.setTitle(Currency.current.symbol, for: .normal)
    }
    @objc private func darkModeChanged(_ sender: UISwitch) {
        UserDefaults.standard.set(sender.isOn, forKey: "darkModeEnabled")
    }
    @objc private func darkSwipe() {
        let current = UserDefaults.standard.bool(forKey: "darkModeEnabled")
        let newValue = !current
        UserDefaults.standard.set(newValue, forKey: "darkModeEnabled")
    }
}
