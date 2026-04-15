import UIKit
class EditProfileViewController: UIViewController, UIImagePickerControllerDelegate & UINavigationControllerDelegate {

    let nameField = UITextField()
    let profileImageView = UIImageView()
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "backgroundColor")
        
        let screenName = UILabel()
        screenName.text = "Редактировать профиль"
        screenName.font = UIFont.systemFont(ofSize: 23, weight: .bold)
        screenName.textColor = UIColor(named: "lime")
        screenName.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(screenName)
        
        profileImageView.translatesAutoresizingMaskIntoConstraints = false
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.clipsToBounds = true
        profileImageView.layer.cornerRadius = 50
        profileImageView.backgroundColor = UIColor.systemGray5
        profileImageView.isUserInteractionEnabled = true // важно для тапа
        view.addSubview(profileImageView)

        if let imageData = UserDefaults.standard.data(forKey: "profileImage"),
           let image = UIImage(data: imageData) {
            profileImageView.image = image
        }

        nameField.translatesAutoresizingMaskIntoConstraints = false
        nameField.borderStyle = .roundedRect
        nameField.placeholder = "Введите имя"
        nameField.text = UserDefaults.standard.string(forKey: "userName")
        nameField.layer.cornerRadius = 18
        nameField.font = UIFont.systemFont(ofSize: 20)

        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 50))
        nameField.leftView = paddingView
        nameField.leftViewMode = .always
        nameField.clipsToBounds = true

        let saveButton = UIButton(type: .system)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.setTitle("Сохранить", for: .normal)
        saveButton.addTarget(self, action: #selector(saveName), for: .touchUpInside)

        view.addSubview(nameField)
        view.addSubview(saveButton)

        NSLayoutConstraint.activate([
            screenName.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            screenName.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            profileImageView.topAnchor.constraint(equalTo: screenName.bottomAnchor, constant: 20),
            profileImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 100),
            profileImageView.heightAnchor.constraint(equalToConstant: 100),

            nameField.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 30),
            nameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            nameField.heightAnchor.constraint(equalToConstant: 50),

            saveButton.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 20),
            saveButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])

            // Добавляем тап для выбора фото
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(selectPhoto))
            profileImageView.addGestureRecognizer(tapGesture)
        
    }
    
    @objc func saveName() {
        let trimmed = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if trimmed.isEmpty {
            let alert = UIAlertController(title: "Ошибка", message: "Имя не может быть пустым", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            present(alert, animated: true)
            return
        }
        // Проверка: имя может содержать только буквы
        let allowedNameCharacters = CharacterSet.letters
        if trimmed.rangeOfCharacter(from: allowedNameCharacters.inverted) != nil {
            let alert = UIAlertController(title: "Ошибка", message: "Имя может содержать только буквы", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            present(alert, animated: true)
            return
        }
        
        let capitalizedName = trimmed.prefix(1).uppercased() + trimmed.dropFirst()
        UserDefaults.standard.set(capitalizedName, forKey: "userName")
        NotificationCenter.default.post(
            name: Notification.Name("userNameUpdated"),
            object: nil
        )
        
        UserDefaults.standard.set(trimmed, forKey: "userName")
        NotificationCenter.default.post(
            name: Notification.Name("userNameUpdated"),
            object: nil
        )

        navigationController?.popViewController(animated: true)
    }
    
    @objc func selectPhoto() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true // если нужно обрезать
        present(picker, animated: true)
    }


    // MARK: - UIImagePickerControllerDelegate
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let editedImage = info[.editedImage] as? UIImage {
            profileImageView.image = editedImage
            if let data = editedImage.jpegData(compressionQuality: 0.8) {
                UserDefaults.standard.set(data, forKey: "profileImage")
                NotificationCenter.default.post(name: Notification.Name("profileImageUpdated"), object: nil)
            }
        } else if let originalImage = info[.originalImage] as? UIImage {
            profileImageView.image = originalImage
            if let data = originalImage.jpegData(compressionQuality: 0.8) {
                UserDefaults.standard.set(data, forKey: "profileImage")
                NotificationCenter.default.post(name: Notification.Name("profileImageUpdated"), object: nil)
            }
        }
        picker.dismiss(animated: true)
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}
