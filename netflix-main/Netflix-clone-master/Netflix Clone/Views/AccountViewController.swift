//
//  AccountViewController.swift
//  Netflix Clone
//
//  Created by Mac OS 13 on 26/05/2026.
//


import UIKit
import FirebaseAuth

class AccountViewController: UIViewController {

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Tài khoản"
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        return label
    }()

    private let emailTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Tên đăng nhập"
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .secondaryLabel
        return label
    }()

    private let emailLabel: UILabel = {
        let label = UILabel()
        label.text = "Chưa có email"
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()

    private let changePasswordButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Đổi mật khẩu", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        return button
    }()

    private let logoutButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Đăng xuất", for: .normal)
        button.backgroundColor = .systemRed
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground
        title = "Tài khoản"

        setupUI()
        setupActions()
        loadUserInfo()
    }

    private func setupUI() {
        view.addSubview(titleLabel)
        view.addSubview(emailTitleLabel)
        view.addSubview(emailLabel)
        view.addSubview(changePasswordButton)
        view.addSubview(logoutButton)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        emailTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        changePasswordButton.translatesAutoresizingMaskIntoConstraints = false
        logoutButton.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            emailTitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 50),
            emailTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emailTitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            emailLabel.topAnchor.constraint(equalTo: emailTitleLabel.bottomAnchor, constant: 8),
            emailLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emailLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            changePasswordButton.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 40),
            changePasswordButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            changePasswordButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            changePasswordButton.heightAnchor.constraint(equalToConstant: 50),

            logoutButton.topAnchor.constraint(equalTo: changePasswordButton.bottomAnchor, constant: 16),
            logoutButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            logoutButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            logoutButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func setupActions() {
        changePasswordButton.addTarget(self, action: #selector(didTapChangePassword), for: .touchUpInside)
        logoutButton.addTarget(self, action: #selector(didTapLogout), for: .touchUpInside)
    }

    private func loadUserInfo() {
        let email = Auth.auth().currentUser?.email
        emailLabel.text = email ?? "Không tìm thấy email"
    }

    @objc private func didTapChangePassword() {
        guard let email = Auth.auth().currentUser?.email else {
            showAlert(title: "Lỗi", message: "Không tìm thấy email tài khoản.")
            return
        }

        Auth.auth().sendPasswordReset(withEmail: email) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    print("CHANGE PASSWORD ERROR:", error.localizedDescription)
                    self?.showAlert(title: "Thất bại", message: "Không thể gửi email đổi mật khẩu.")
                    return
                }

                self?.showAlert(
                    title: "Đã gửi email",
                    message: "Vui lòng kiểm tra email để đổi mật khẩu."
                )
            }
        }
    }

    @objc private func didTapLogout() {
        let alert = UIAlertController(
            title: "Đăng xuất",
            message: "Bạn có chắc muốn đăng xuất không?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Hủy", style: .cancel))

        alert.addAction(UIAlertAction(title: "Đăng xuất", style: .destructive) { [weak self] _ in
            self?.logout()
        })

        present(alert, animated: true)
    }

    private func logout() {
        do {
            try Auth.auth().signOut()
            goToLogin()
        } catch {
            print("LOGOUT ERROR:", error.localizedDescription)
            showAlert(title: "Lỗi", message: "Không thể đăng xuất.")
        }
    }

    private func goToLogin() {
        let loginVC = LoginViewController()
        let navVC = UINavigationController(rootViewController: loginVC)

        if let sceneDelegate = view.window?.windowScene?.delegate as? SceneDelegate {
            sceneDelegate.window?.rootViewController = navVC
            sceneDelegate.window?.makeKeyAndVisible()
        } else {
            navVC.modalPresentationStyle = .fullScreen
            present(navVC, animated: true)
        }
    }

    private func showAlert(title: String, message: String? = nil) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
