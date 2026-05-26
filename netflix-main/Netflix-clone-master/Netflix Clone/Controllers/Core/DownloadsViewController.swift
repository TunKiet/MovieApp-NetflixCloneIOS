//
//  DownloadsViewController.swift
//  Netflix Clone
//

import UIKit
import FirebaseAuth

class DownloadsViewController: UIViewController {
    
    private var titles: [TitleItem] = [TitleItem]()
    
    private let downloadedTable: UITableView = {
        let table = UITableView()
        table.register(TitleTableViewCell.self, forCellReuseIdentifier: TitleTableViewCell.identifier)
        return table
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        title = "Yêu thích"
        
        setupLogoutButton()
        
        view.addSubview(downloadedTable)
        
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        
        downloadedTable.delegate = self
        downloadedTable.dataSource = self
        
        fetchLocalStorageForDownload()
        
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("downloaded"),
            object: nil,
            queue: nil
        ) { [weak self] _ in
            self?.fetchLocalStorageForDownload()
        }
    }
    
    private func setupLogoutButton() {
        let logoutButton = UIBarButtonItem(
            title: "Đăng xuất",
            style: .plain,
            target: self,
            action: #selector(didTapLogout)
        )
        
//        logoutButton.tintColor = .label
        navigationItem.rightBarButtonItem = logoutButton
    }
    
    private func fetchLocalStorageForDownload() {
        DataPersistenceManager.shared.fetchingTitlesFromDataBase { [weak self] result in
            switch result {
            case .success(let titles):
                self?.titles = titles
                
                DispatchQueue.main.async {
                    self?.downloadedTable.reloadData()
                }
                
            case .failure(let error):
                print(error.localizedDescription)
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
            do {
                try Auth.auth().signOut()

                let loginVC = LoginViewController()
                let navVC = UINavigationController(rootViewController: loginVC)

                if let sceneDelegate = self?.view.window?.windowScene?.delegate as? SceneDelegate {
                    sceneDelegate.window?.rootViewController = navVC
                    sceneDelegate.window?.makeKeyAndVisible()
                } else {
                    navVC.modalPresentationStyle = .fullScreen
                    self?.present(navVC, animated: true)
                }

            } catch {
                print("LOGOUT ERROR:", error.localizedDescription)

                let errorAlert = UIAlertController(
                    title: "Lỗi",
                    message: "Không thể đăng xuất.",
                    preferredStyle: .alert
                )

                errorAlert.addAction(UIAlertAction(title: "OK", style: .default))
                self?.present(errorAlert, animated: true)
            }
        })

        present(alert, animated: true)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        downloadedTable.frame = view.bounds
    }
}

// MARK: - UITableViewDelegate, UITableViewDataSource

extension DownloadsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return titles.count
    }
    
    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: TitleTableViewCell.identifier,
            for: indexPath
        ) as? TitleTableViewCell else {
            return UITableViewCell()
        }
        
        let title = titles[indexPath.row]
        
        cell.configure(
            with: TitleViewModel(
                titleName: (title.original_title ?? title.original_name) ?? "Unknown title name",
                posterURL: title.poster_path ?? ""
            )
        )
        
        return cell
    }
    
    func tableView(
        _ tableView: UITableView,
        heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        return 140
    }
    
    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        switch editingStyle {
        case .delete:
            DataPersistenceManager.shared.deleteTitleWith(
                model: titles[indexPath.row]
            ) { [weak self] result in
                
                switch result {
                case .success():
                    print("Deleted from the database")
                    
                case .failure(let error):
                    print(error.localizedDescription)
                }
                
                self?.titles.remove(at: indexPath.row)
                tableView.deleteRows(at: [indexPath], with: .fade)
            }
            
        default:
            break
        }
    }
    
    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let title = titles[indexPath.row]
        
        guard let titleName = title.original_title ?? title.original_name else {
            return
        }
        
        APICaller.shared.getMovie(with: titleName) { [weak self] result in
            switch result {
            case .success(let videoElement):
                DispatchQueue.main.async {
                    let vc = TitlePreviewViewController()
                    
                    vc.configure(
                        with: TitlePreviewViewModel(
                            title: titleName,
                            youtubeView: videoElement,
                            titleOverview: title.overview ?? ""
                        ),
                        backButtonTitle: "Quay lại"
                    )
                    
                    self?.navigationController?.pushViewController(vc, animated: true)
                }
                
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
}
