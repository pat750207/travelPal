//
//  MainTabBarController.swift
//  TravelPal
//  Created by Pat Chang
//

import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
        setupNavigationBar()
        setupTabBarAppearance()
    }

    private func setupNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "gearshape"),
            style: .plain,
            target: self,
            action: #selector(settingsTapped)
        )
        title = "TravelPal"
    }

    private func setupTabBarAppearance() {
        tabBar.tintColor = .systemBlue
        tabBar.unselectedItemTintColor = .gray
        tabBar.backgroundColor = .systemBackground
    }

    @objc private func settingsTapped() {
        let alert = UIAlertController(title: "Settings", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Clear All Data", style: .destructive) { _ in
            TravelDataManager.shared.clearAllData()
            self.showToast(message: "All data cleared")
        })
        alert.addAction(UIAlertAction(title: "Logout", style: .default) { _ in
            let loginVC = LoginViewController()
            let nav = UINavigationController(rootViewController: loginVC)
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.rootViewController = nav
            }
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func showToast(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            alert.dismiss(animated: true)
        }
    }

    private func setupTabs() {
        let checklist = createNav(with: "Checklist", and: UIImage(systemName: "checkmark.circle"), vc: ChecklistViewController())
        let packing = createNav(with: "Packing", and: UIImage(systemName: "bag"), vc: PackingListViewController())
        let itinerary = createNav(with: "Itinerary", and: UIImage(systemName: "calendar"), vc: ItineraryViewController())
        let budget = createNav(with: "Budget", and: UIImage(systemName: "dollarsign.circle"), vc: BudgetTrackingViewController())
        setViewControllers([checklist, packing, itinerary, budget], animated: true)
    }

    private func createNav(with title: String, and image: UIImage?, vc: UIViewController) -> UINavigationController {
        let nav = UINavigationController(rootViewController: vc)
        nav.tabBarItem.title = title
        nav.tabBarItem.image = image
        nav.viewControllers.first?.navigationItem.title = title
        return nav
    }
}
