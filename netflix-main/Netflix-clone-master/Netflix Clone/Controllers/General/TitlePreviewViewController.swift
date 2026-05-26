//
//  TitlePreviewViewController.swift
//  Netflix Clone
//

import UIKit
import FirebaseAuth
import YouTubeiOSPlayerHelper

class TitlePreviewViewController: UIViewController {

    // MARK: - Properties
    
    private var currentTitle: Title?
    private var currentTitleName: String = ""
    private var selectedRating: Int = 0
    private var backButtonTitle: String = "Quay lại"
    private var pendingVideoId: String?
    private var hasLoadedVideo = false
    private var isFavorite = false
    private var favoriteItem: TitleItem?
    
    // MARK: - UI Components
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let playerView: YTPlayerView = {
        let view = YTPlayerView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.numberOfLines = 0
        return label
    }()
    
    private let overviewLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .regular)
        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        return label
    }()
    
    private let ratingTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Đánh giá phim"
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textAlignment = .center
        return label
    }()
    
    private let ratingStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.alignment = .center
        stackView.distribution = .equalSpacing
        return stackView
    }()
    
    private var starButtons: [UIButton] = []
    
    private let ratingResultLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Bạn chưa đánh giá"
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let favoriteButton: UIButton = {
        let button = UIButton()
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = .systemRed
        button.setTitle("Thêm vào yêu thích", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        return button
    }()
    
    private let videoErrorLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Không tìm thấy trailer cho phim này."
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        title = "Chi tiết phim"
        
        setupBackButton()
        setupUI()
        setupRatingStars()
        setupActions()
        configureConstraints()
        loadSavedRating()
        checkFavoriteStatus()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        navigationController?.setNavigationBarHidden(false, animated: false)
        navigationController?.navigationBar.transform = .identity
        navigationController?.navigationBar.tintColor = .systemRed
        
        setupBackButton()
        checkFavoriteStatus()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        guard hasLoadedVideo == false else {
            return
        }
        
        guard let videoId = pendingVideoId, !videoId.isEmpty else {
            videoErrorLabel.isHidden = false
            hasLoadedVideo = true
            return
        }
        
        videoErrorLabel.isHidden = true
        
        playerView.load(
            withVideoId: videoId,
            playerVars: [
                "playsinline": 1,
                "autoplay": 1,
                "controls": 1
            ]
        )
        
        hasLoadedVideo = true
    }

    // MARK: - Setup UI
    
    private func setupUI() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(playerView)
        contentView.addSubview(videoErrorLabel)
        contentView.addSubview(titleLabel)
        contentView.addSubview(overviewLabel)
        contentView.addSubview(ratingTitleLabel)
        contentView.addSubview(ratingStackView)
        contentView.addSubview(ratingResultLabel)
        contentView.addSubview(favoriteButton)
    }
    
    private func setupBackButton() {
        navigationItem.hidesBackButton = true
        
        let backButton = UIBarButtonItem(
            title: backButtonTitle,
            style: .plain,
            target: self,
            action: #selector(didTapBack)
        )
        
        backButton.tintColor = .systemRed
        navigationItem.leftBarButtonItem = backButton
    }
    
    private func setupRatingStars() {
        starButtons.removeAll()
        ratingStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for index in 1...5 {
            let button = UIButton(type: .system)
            button.setTitle("☆", for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 34, weight: .regular)
            button.tintColor = .systemOrange
            button.tag = index
            button.addTarget(self, action: #selector(didTapStar(_:)), for: .touchUpInside)
            
            starButtons.append(button)
            ratingStackView.addArrangedSubview(button)
        }
    }
    
    private func setupActions() {
        favoriteButton.addTarget(self, action: #selector(didTapFavoriteButton), for: .touchUpInside)
    }
    
    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }

    // MARK: - Layout
    
    private func configureConstraints() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            
            playerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            playerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            playerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            playerView.heightAnchor.constraint(equalToConstant: 280),
            
            videoErrorLabel.topAnchor.constraint(equalTo: playerView.bottomAnchor, constant: 8),
            videoErrorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            videoErrorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            titleLabel.topAnchor.constraint(equalTo: videoErrorLabel.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            overviewLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 15),
            overviewLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            overviewLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            ratingTitleLabel.topAnchor.constraint(equalTo: overviewLabel.bottomAnchor, constant: 25),
            ratingTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            ratingTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            ratingStackView.topAnchor.constraint(equalTo: ratingTitleLabel.bottomAnchor, constant: 8),
            ratingStackView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            ratingResultLabel.topAnchor.constraint(equalTo: ratingStackView.bottomAnchor, constant: 8),
            ratingResultLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            ratingResultLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            favoriteButton.topAnchor.constraint(equalTo: ratingResultLabel.bottomAnchor, constant: 25),
            favoriteButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            favoriteButton.widthAnchor.constraint(equalToConstant: 190),
            favoriteButton.heightAnchor.constraint(equalToConstant: 44),
            
            favoriteButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -120)
        ])
    }

    // MARK: - Rating
    
    @objc private func didTapStar(_ sender: UIButton) {
        selectedRating = sender.tag
        updateRatingUI()
        saveRating()
        
        showAlert(
            title: "Đã lưu đánh giá",
            message: "Bạn đã đánh giá phim \(selectedRating)/5 sao."
        )
    }
    
    private func updateRatingUI() {
        for button in starButtons {
            if button.tag <= selectedRating {
                button.setTitle("★", for: .normal)
            } else {
                button.setTitle("☆", for: .normal)
            }
        }
        
        if selectedRating > 0 {
            ratingResultLabel.text = "Bạn đã đánh giá \(selectedRating)/5 sao"
        } else {
            ratingResultLabel.text = "Bạn chưa đánh giá"
        }
    }
    
    private func currentUserIdForRating() -> String {
        return Auth.auth().currentUser?.uid ?? "guest"
    }

    private func normalizedTitleName() -> String {
        return currentTitleName
            .lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "_")
    }

    private func ratingNameKey() -> String {
        let userId = currentUserIdForRating()
        return "rating_user_\(userId)_name_\(normalizedTitleName())"
    }

    private func ratingIdKey() -> String? {
        guard let currentTitle = currentTitle else {
            return nil
        }
        
        let userId = currentUserIdForRating()
        return "rating_user_\(userId)_id_\(currentTitle.id)"
    }

    private func saveRating() {
        guard !currentTitleName.isEmpty || currentTitle != nil else {
            return
        }
        
        if !currentTitleName.isEmpty {
            UserDefaults.standard.set(selectedRating, forKey: ratingNameKey())
        }
        
        if let idKey = ratingIdKey() {
            UserDefaults.standard.set(selectedRating, forKey: idKey)
        }
    }

    private func loadSavedRating() {
        guard !currentTitleName.isEmpty || currentTitle != nil else {
            updateRatingUI()
            return
        }
        
        if !currentTitleName.isEmpty {
            let nameRating = UserDefaults.standard.integer(forKey: ratingNameKey())
            if nameRating > 0 {
                selectedRating = nameRating
                updateRatingUI()
                return
            }
        }
        
        if let idKey = ratingIdKey() {
            let idRating = UserDefaults.standard.integer(forKey: idKey)
            if idRating > 0 {
                selectedRating = idRating
                
                if !currentTitleName.isEmpty {
                    UserDefaults.standard.set(idRating, forKey: ratingNameKey())
                }
                
                updateRatingUI()
                return
            }
        }
        
        selectedRating = 0
        updateRatingUI()
    }

    // MARK: - Favorite
    
    private func updateFavoriteButtonUI() {
        if isFavorite {
            favoriteButton.setTitle("Bỏ yêu thích", for: .normal)
            favoriteButton.backgroundColor = .systemGray
        } else {
            favoriteButton.setTitle("Thêm vào yêu thích", for: .normal)
            favoriteButton.backgroundColor = .systemRed
        }
    }
    
    private func checkFavoriteStatus() {
        DataPersistenceManager.shared.fetchingTitlesFromDataBase { [weak self] result in
            switch result {
            case .success(let favoriteItems):
                guard let self = self else { return }
                
                let matchedItem = favoriteItems.first { item in
                    if let currentTitle = self.currentTitle {
                        if String(item.id) == String(currentTitle.id) {
                            return true
                        }
                    }
                    
                    let itemName = item.original_title ?? item.original_name ?? ""
                    return itemName.lowercased() == self.currentTitleName.lowercased()
                }
                
                DispatchQueue.main.async {
                    self.favoriteItem = matchedItem
                    self.isFavorite = matchedItem != nil
                    self.updateFavoriteButtonUI()
                }
                
            case .failure(let error):
                print("CHECK FAVORITE ERROR:", error.localizedDescription)
            }
        }
    }
    
    @objc private func didTapFavoriteButton() {
        if isFavorite {
            removeFromFavorite()
        } else {
            addToFavorite()
        }
    }
    
    private func addToFavorite() {
        guard let currentTitle = currentTitle else {
            showAlert(
                title: "Không thể lưu",
                message: "Phim này chưa có đủ dữ liệu để thêm vào mục yêu thích."
            )
            return
        }
        
        saveRating()
        
        DataPersistenceManager.shared.downloadTitleWith(model: currentTitle) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    NotificationCenter.default.post(
                        name: NSNotification.Name("downloaded"),
                        object: nil
                    )
                    
                    self?.isFavorite = true
                    self?.checkFavoriteStatus()
                    
                    self?.showAlert(
                        title: "Đã thêm",
                        message: "Phim đã được lưu vào mục Yêu thích."
                    )
                    
                case .failure(let error):
                    print("SAVE FAVORITE ERROR:", error.localizedDescription)
                    
                    self?.showAlert(
                        title: "Lỗi",
                        message: "Không thể lưu phim này."
                    )
                }
            }
        }
    }
    
    private func removeFromFavorite() {
        guard let favoriteItem = favoriteItem else {
            showAlert(
                title: "Không thể xóa",
                message: "Không tìm thấy phim trong mục Yêu thích."
            )
            checkFavoriteStatus()
            return
        }
        
        DataPersistenceManager.shared.deleteTitleWith(model: favoriteItem) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    NotificationCenter.default.post(
                        name: NSNotification.Name("downloaded"),
                        object: nil
                    )
                    
                    self?.favoriteItem = nil
                    self?.isFavorite = false
                    self?.updateFavoriteButtonUI()
                    
                    self?.showAlert(
                        title: "Đã bỏ yêu thích",
                        message: "Phim đã được xóa khỏi mục Yêu thích."
                    )
                    
                case .failure(let error):
                    print("REMOVE FAVORITE ERROR:", error.localizedDescription)
                    
                    self?.showAlert(
                        title: "Lỗi",
                        message: "Không thể bỏ yêu thích phim này."
                    )
                }
            }
        }
    }

    // MARK: - Configure Data
    
    public func configure(
        with model: TitlePreviewViewModel,
        title: Title? = nil,
        backButtonTitle: String = "Quay lại"
    ) {
        self.currentTitle = title
        self.currentTitleName = model.title
        self.backButtonTitle = backButtonTitle
        
        let videoId = model.youtubeView.id.videoId ?? ""
        self.pendingVideoId = videoId
        self.hasLoadedVideo = false
        
        titleLabel.text = model.title
        overviewLabel.text = model.titleOverview
        
        if !starButtons.isEmpty {
            loadSavedRating()
        }
        
        if isViewLoaded {
            checkFavoriteStatus()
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
