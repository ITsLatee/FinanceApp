import UIKit


class RegisterViewController: UIViewController {
    
    let UserNameTextField = UITextField()
    let PhoneTextField = UITextField()
    let PasswordTextField = UITextField()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "specGray")
        
        // Скрытие клавиатуры при тапе по экрану
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            tapGesture.cancelsTouchesInView = false // чтобы кнопки продолжали работать
            view.addGestureRecognizer(tapGesture)

    
        let RegTitle = UILabel()
        RegTitle.text = "Регистрация"
        RegTitle.font = UIFont.systemFont(ofSize: 40, weight: .bold)
        RegTitle.textColor = UIColor(named: "lime")
        RegTitle.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(RegTitle)
        
        NSLayoutConstraint.activate([
            RegTitle.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 15),
            RegTitle.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        
        UserNameTextField.attributedPlaceholder = NSAttributedString(string: "Введите Ваше имя", attributes: [NSAttributedString.Key.foregroundColor: UIColor(white: 0.7, alpha: 1.0)])
        UserNameTextField.borderStyle = .roundedRect
        UserNameTextField.backgroundColor = .white
        UserNameTextField.layer.cornerRadius = 18
        UserNameTextField.clipsToBounds = true
        UserNameTextField.textColor = .black
        UserNameTextField.font = UIFont.systemFont(ofSize: 18)
        UserNameTextField.translatesAutoresizingMaskIntoConstraints = false
        
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 44))
        UserNameTextField.leftView = paddingView
        UserNameTextField.leftViewMode = .always
        
        view.addSubview(UserNameTextField)
        
        NSLayoutConstraint.activate([
            UserNameTextField.topAnchor.constraint(equalTo: RegTitle.bottomAnchor, constant: 30),
            UserNameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            UserNameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            UserNameTextField.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        PhoneTextField.attributedPlaceholder = NSAttributedString(string: "Введите номер телефона", attributes: [NSAttributedString.Key.foregroundColor: UIColor(white: 0.7, alpha: 1.0)])
        PhoneTextField.borderStyle = .roundedRect
        PhoneTextField.backgroundColor = .white
        PhoneTextField.layer.cornerRadius = 18
        PhoneTextField.clipsToBounds = true
        PhoneTextField.textColor = .black
        PhoneTextField.font = UIFont.systemFont(ofSize: 18)
        PhoneTextField.translatesAutoresizingMaskIntoConstraints = false
        
        let phonePaddingView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 44))
        PhoneTextField.leftView = phonePaddingView
        PhoneTextField.leftViewMode = .always
        
        view.addSubview(PhoneTextField)
        
        NSLayoutConstraint.activate([
            PhoneTextField.topAnchor.constraint(equalTo: UserNameTextField.bottomAnchor, constant: 50),
            PhoneTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            PhoneTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            PhoneTextField.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        
        PasswordTextField.placeholder = "Пароль"
        PasswordTextField.attributedPlaceholder = NSAttributedString(string: "Введите пароль", attributes: [NSAttributedString.Key.foregroundColor: UIColor(white: 0.7, alpha: 1.0)])
        PasswordTextField.borderStyle = .roundedRect
        PasswordTextField.backgroundColor = .white
        PasswordTextField.layer.cornerRadius = 18
        PasswordTextField.clipsToBounds = true
        PasswordTextField.textColor = .black
        PasswordTextField.font = UIFont.systemFont(ofSize: 18)
        PasswordTextField.translatesAutoresizingMaskIntoConstraints = false
        
        let PassPaddingView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 44))
        PasswordTextField.leftView = PassPaddingView
        PasswordTextField.leftViewMode = .always
        
        view.addSubview(PasswordTextField)
        
        NSLayoutConstraint.activate([
            PasswordTextField.topAnchor.constraint(equalTo: PhoneTextField.bottomAnchor, constant: 50),
            PasswordTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            PasswordTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            PasswordTextField.heightAnchor.constraint(equalToConstant: 50)
        ])
        let ForgotPassButton = UIButton()
        ForgotPassButton.setTitle("Забыли пароль?", for: .normal)
        ForgotPassButton.setTitleColor(.white, for: .normal)
        ForgotPassButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        ForgotPassButton.translatesAutoresizingMaskIntoConstraints = false
        ForgotPassButton.addTarget(self, action: #selector(forgotPassTapped), for: .touchUpInside)

        view.addSubview(ForgotPassButton)
        NSLayoutConstraint.activate([
            ForgotPassButton.topAnchor.constraint(equalTo: PasswordTextField.bottomAnchor, constant: 10),
            ForgotPassButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -50)
        ])
        
        let AnotherWayLabel = UILabel()
        AnotherWayLabel.text = "Войти с помощью"
        AnotherWayLabel.textColor = .white
        AnotherWayLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        AnotherWayLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(AnotherWayLabel)
        
        NSLayoutConstraint.activate([
            AnotherWayLabel.topAnchor.constraint(equalTo: ForgotPassButton.bottomAnchor, constant: 40),
            AnotherWayLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])

        
        
        let AutorizeButton = UIButton(type: .system)
        AutorizeButton.setTitle("Войти", for: .normal)
        AutorizeButton.setTitleColor(.white, for: .normal)
        AutorizeButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        AutorizeButton.backgroundColor = UIColor(named: "lime")
        AutorizeButton.setTitleColor( UIColor (named:"specGray"), for: .normal)
        AutorizeButton.layer.cornerRadius = 25
        AutorizeButton.addTarget(self, action: #selector(openHomeScreen), for: .touchUpInside)
        AutorizeButton.clipsToBounds = true
        AutorizeButton.translatesAutoresizingMaskIntoConstraints = false
        
            
        view.addSubview(AutorizeButton)
        
        NSLayoutConstraint.activate([
            AutorizeButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            AutorizeButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            AutorizeButton.widthAnchor.constraint(equalToConstant: 250),
            AutorizeButton.heightAnchor.constraint(equalToConstant: 70)
        ])
        
    }
    @objc func openHomeScreen(){
        var username = UserNameTextField.text ?? ""
        
        // Сделать первую букву заглавной
        if !username.isEmpty {
            username = username.prefix(1).uppercased() + username.dropFirst()
        }

        // Сокращение имени до 12 символов
        if username.count > 12 {
            let prefix = username.prefix(12)
            username = "\(prefix)..."
        }

        let phone = PhoneTextField.text ?? ""
        let password = PasswordTextField.text ?? ""
        
        //Проверка на пустоту
        if username.isEmpty || phone.isEmpty || password.isEmpty {
            let alert = UIAlertController(title: "Ошибка", message: "Пожалуйста, заполните все поля", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            present(alert, animated: true)
            return
        }

        // Упрощённая проверка имени — только буквы
        let allowedNameCharacters = CharacterSet.letters
        if username.rangeOfCharacter(from: allowedNameCharacters.inverted) != nil {
            let alert = UIAlertController(title: "Ошибка", message: "Имя может содержать только буквы", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            present(alert, animated: true)
            return
        }
        
        // Проверка: пароль не должен содержать пробелы
        if password.contains(" ") {
            let alert = UIAlertController(title: "Ошибка", message: "Пароль не может содержать пробелы", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            present(alert, animated: true)
            return
        }
        
        //Проверка на неправильные символы и буквы в телефоне
        let letters = CharacterSet.letters
        if phone.rangeOfCharacter(from: letters) != nil {
            showAlert("Номер телефона не может содержать буквы")
            return
        }

        let allowedPhoneCharacters = CharacterSet(charactersIn: "+0123456789")
        if phone.rangeOfCharacter(from: allowedPhoneCharacters.inverted) != nil {
            showAlert("Номер телефона содержит недопустимые символы")
            return
        }
        func showAlert(_ message: String) {
            let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            present(alert, animated: true)
        }
        
        
        
        UserDefaults.standard.set(username, forKey: "userName")
        let newController = CustomTabBarController()  // ← ВАЖНО
        newController.username = username             // ← Передача работает
        newController.modalPresentationStyle = .fullScreen
        present(newController, animated: true)
    }
    @objc func forgotPassTapped() {
        print("Forgot password tapped")
    }
    
    // Метод для скрытия клавиатуры
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    
    class AutAuthService {
        func createNewUser(){
            
        }
    }
}
