import UIKit


// Протокол, который будет уведомлять владельца таббара о выборе вкладки
protocol CustomTabBarDelegate: AnyObject {
    func didSelectTab(at index: Int) // Метод, вызываемый при выборе вкладки
}

class CustomTabBar: UIView {
    
    // Слабая ссылка на делегата, чтобы избежать retain cycle
    weak var delegate: CustomTabBarDelegate?
    
    // Хранение username
    var username: String?
    
    // Ссылки на ViewControllers для возможного обновления UI
    weak var homeViewController: HomeViewController?
    weak var settingsViewController: SettingsViewController?
    
    
    // Массив кнопок таббара (по одной на каждый экран)
    private var buttons: [UIButton] = []
    
    // Хранит текущий индекс выбранной вкладки
    private var currentSelectedIndex: Int = 0
    
    // Подсвечивающий круглый view под активной иконкой
    private var highlightView: UIView!
    
    // Инициализатор, вызываемый программно (например, при создании через код)
    override init(frame: CGRect) {
        super.init(frame: frame) // Вызываем родительский инициализатор
        setupUI() // Запускаем настройку интерфейса
    }
    
    // Инициализатор, вызываемый из Interface Builder или Storyboard (на всякий случай)
    required init?(coder: NSCoder) {
        super.init(coder: coder) // Вызываем родительский инициализатор
        setupUI() // Запускаем настройку интерфейса
    }
    
    // Метод, в котором создаётся и настраивается весь UI таббара
    private func setupUI() {
        self.layer.cornerRadius = 30
        self.backgroundColor = UIColor.black.withAlphaComponent(0.8)

        
        // Обрезаем всё, что выходит за границы view (чтобы закругления работали)
        layer.masksToBounds = true
        
        // Массив кортежей с именами иконок для каждой вкладки: обычная и выбранная
        let iconPairs = [
            ("house", "houseActive"),
            ("calendar", "calendarActive"),
            ("insite", "insiteActive"),
            ("settings", "settingsActive")
        ]
        
        // Создаём по одной UIButton для каждой пары иконок
        for (index, pair) in iconPairs.enumerated() {
            let (normalName, selectedName) = pair
            // Создаём кнопку с системным стилем (без фона и тени)
            let button = UIButton(type: .custom)
            
            // Устанавливаем изображение для обычного состояния
            button.setImage(UIImage(named: normalName), for: .normal)
            
            // Устанавливаем изображение для выбранного состояния
            button.setImage(UIImage(named: selectedName), for: .selected)
            
            // Присваиваем тег, чтобы потом определить, какая кнопка нажата
            button.tag = index
            
            // Добавляем обработчик нажатия на кнопку
            button.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
            
            // Сохраняем кнопку в массив для последующего доступа
            buttons.append(button)
            
            // Добавляем кнопку как подвид текущего view (CustomTabBar)
            addSubview(button)
        }
        
        // Создаём view для анимированной подсветки (круг под иконкой)
        highlightView = UIView()
        
        // Задаём фон подсветки
        highlightView.backgroundColor = UIColor(named: "lime")
        
        // Делаем его круглым (радиус = половина высоты)
        highlightView.layer.cornerRadius = 20

        // Добавляем подсветку в иерархию view позади всех кнопок
        insertSubview(highlightView, at: 0)
        
        updateButtonSelection(for: currentSelectedIndex)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layoutButtons()
    }
    
    // Метод для размещения кнопок и подсветки внутри таббара
    private func layoutButtons() {
        // Отступ между кнопками
        let spacing: CGFloat = 25
        
        // Размер каждой кнопки (ширина и высота)
        let buttonSize: CGFloat = 45
        
        // Общая ширина, занимаемая всеми кнопками и промежутками
        let totalWidth = CGFloat(buttons.count) * buttonSize + CGFloat(buttons.count - 1) * spacing
        
        // Начальная X-координата, чтобы центрировать блок кнопок по горизонтали
        let startX = (bounds.width - totalWidth) / 2
        
        // Располагаем каждую кнопку с учётом отступов
        for (index, button) in buttons.enumerated() {
            let x = startX + CGFloat(index) * (buttonSize + spacing)
            // Устанавливаем frame кнопки: по X — рассчитанная позиция, по Y — отступ сверху = 10
            button.frame = CGRect(x: x, y: 15, width: buttonSize, height: buttonSize)
        }
        
        // Позиционируем подсветку
        updateHighlightPosition(for: currentSelectedIndex)
    }
    
    // Обработчик нажатия на любую из кнопок таббара
    @objc private func buttonTapped(_ sender: UIButton) {
        // Получаем индекс нажатой кнопки через её тег
        let newIndex = sender.tag
        
        // Анимируем перемещение подсветки с текущей вкладки на новую
        animateHighlight(from: currentSelectedIndex, to: newIndex)
        
        // Сохраняем новый индекс как текущий
        currentSelectedIndex = newIndex
        
        // Обновляем состояние выбора кнопок
        updateButtonSelection(for: newIndex)
        
        // Уведомляем владельца (делегата), что выбрана новая вкладка
        delegate?.didSelectTab(at: newIndex)
    }
    
    // Обновляет позицию и размер подсветки под указанной кнопкой
    private func updateHighlightPosition(for index: Int) {
        // Получаем кнопку по индексу
        let button = buttons[index]
        
        // Устанавливаем frame подсветки: чуть больше кнопки (на 8 точек с каждой стороны)
        highlightView.frame = button.frame.insetBy(dx: -8, dy: -8)
        
        // Делаем подсветку круглой (радиус = половина высоты)
        highlightView.layer.cornerRadius = highlightView.frame.height / 2
    }
    
    // Анимирует перемещение подсветки с одной кнопки на другую
    private func animateHighlight(from oldIndex: Int, to newIndex: Int) {
        // Основная анимация перемещения подсветки с пружиной для "пружинистости"
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: .curveEaseInOut) {
            // Обновляем позицию подсветки под новой кнопкой
            self.updateHighlightPosition(for: newIndex)
        }
    }
    
    // Обновляет состояние выбора кнопок, устанавливая isSelected для выбранной
    private func updateButtonSelection(for selectedIndex: Int) {
        for (index, button) in buttons.enumerated() {
            button.isSelected = (index == selectedIndex)
        }
    }
    
    // Публичный метод, позволяющий программно выбрать вкладку (например, извне)
    func selectTab(at index: Int) {
        // Проверяем, что индекс валидный и не совпадает с текущим
        guard index != currentSelectedIndex && index >= 0 && index < buttons.count else { return }
        
        // Имитируем нажатие на кнопку с нужным тегом
        let button = buttons[index]
        button.sendActions(for: .touchUpInside)
    }
    
}
