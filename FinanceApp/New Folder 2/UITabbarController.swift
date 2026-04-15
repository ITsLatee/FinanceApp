import UIKit

class CustomTabBarController: UIViewController {
    
    private var viewControllers: [UIViewController] = []
    private var currentViewController: UIViewController?
    
    private let tabBar = CustomTabBar()
    var username: String?
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupViewControllers()
        setupTabBar()
        selectViewController(at: 0) // По умолчанию первый экран
    }
    private func setupTabBar() {
        tabBar.delegate = self
        view.addSubview(tabBar)

        tabBar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tabBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 50),
            tabBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -50),
            tabBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            tabBar.heightAnchor.constraint(equalToConstant: 75)
        ])
    }
    
    private func setupViewControllers() {
        let homeVC = HomeViewController()
        let calendarVC = CalendarViewController()
        let insiteVC = InsiteViewController()
        let settingsVC = SettingsViewController()
        
        settingsVC.username = username
        viewControllers = [homeVC, calendarVC, insiteVC, settingsVC]
    }
    
    private func selectViewController(at index: Int) {
        guard index >= 0 && index < viewControllers.count else { return }
        
        // Скрываем текущий
        if let current = currentViewController {
            current.willMove(toParent: nil)
            current.view.removeFromSuperview()
            current.removeFromParent()
        }
        
        // Показываем новый
        let newVC = viewControllers[index]
        currentViewController = newVC
        
        addChild(newVC)
        newVC.view.frame = view.bounds
        newVC.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(newVC.view)
        newVC.didMove(toParent: self)
        view.bringSubviewToFront(tabBar)
    }
}

// MARK: - CustomTabBarDelegate
extension CustomTabBarController: CustomTabBarDelegate {
    func didSelectTab(at index: Int) {
        selectViewController(at: index)
    }
}
