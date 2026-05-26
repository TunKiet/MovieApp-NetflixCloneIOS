//
//  UIKitScreenPreviews.swift
//  Netflix Clone
//

import UIKit
import SwiftUI

// MARK: - UIViewController Preview Wrapper

struct ViewControllerPreview: UIViewControllerRepresentable {
    
    let viewControllerBuilder: () -> UIViewController
    
    init(_ viewControllerBuilder: @escaping () -> UIViewController) {
        self.viewControllerBuilder = viewControllerBuilder
    }
    
    func makeUIViewController(context: Context) -> UIViewController {
        return viewControllerBuilder()
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        
    }
}

// MARK: - Home Screen Preview

struct HomeViewControllerPreview_Previews: PreviewProvider {
    
    static var previews: some View {
        ViewControllerPreview {
            let homeVC = HomeViewController()
            let navigationController = UINavigationController(rootViewController: homeVC)
            return navigationController
        }
        .edgesIgnoringSafeArea(.all)
        .previewDisplayName("Home View Controller")
    }
}

// MARK: - Main Tab Bar Preview

struct MainTabBarViewControllerPreview_Previews: PreviewProvider {
    
    static var previews: some View {
        ViewControllerPreview {
            return MainTabBarViewController()
        }
        .edgesIgnoringSafeArea(.all)
        .previewDisplayName("Main Tab Bar Controller")
    }
}
