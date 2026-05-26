//
//  MainTabBarViewController.swift
//  Netflix Clone
//

import UIKit

class MainTabBarViewController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTabBarAppearance()

        let homeVC = UINavigationController(rootViewController: HomeViewController())
        let upcomingVC = UINavigationController(rootViewController: UpcomingViewController())
        let searchVC = UINavigationController(rootViewController: SearchViewController())
        let downloadsVC = UINavigationController(rootViewController: DownloadsViewController())
        let accountVC = UINavigationController(rootViewController: AccountViewController())

        homeVC.tabBarItem.image = UIImage(systemName: "house")
        upcomingVC.tabBarItem.image = UIImage(systemName: "play.circle")
        searchVC.tabBarItem.image = UIImage(systemName: "magnifyingglass")
        downloadsVC.tabBarItem.image = UIImage(systemName: "heart")
        accountVC.tabBarItem.image = UIImage(systemName: "person.crop.circle")

        homeVC.title = "Trang chủ"
        upcomingVC.title = "Sắp chiếu"
        searchVC.title = "Tìm kiếm"
        downloadsVC.title = "Yêu thích"
        accountVC.title = "Tài khoản"

        setViewControllers(
            [homeVC, upcomingVC, searchVC, downloadsVC, accountVC],
            animated: true
        )
    }

    private func setupTabBarAppearance() {
        tabBar.isTranslucent = true
        tabBar.tintColor = .label
        tabBar.unselectedItemTintColor = .secondaryLabel

        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        appearance.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.65)

        tabBar.standardAppearance = appearance

        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
    }
}
