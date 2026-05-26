//
//  CollectionViewTableViewCell.swift
//  Netflix Clone
//

import UIKit
import SwiftUI

protocol CollectionViewTableViewCellDelegate: AnyObject {
    func collectionViewTableViewCellDidTapCell(
        _ cell: CollectionViewTableViewCell,
        viewModel: TitlePreviewViewModel,
        title: Title
    )
}

class CollectionViewTableViewCell: UITableViewCell {
    
    static let identifier = "CollectionViewTableViewCell"
    
    weak var delegate: CollectionViewTableViewCellDelegate?
    
    private var titles: [Title] = [Title]()
    
    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 140, height: 200)
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 10
        
        let collectionView = UICollectionView(
            frame: .zero,
            collectionViewLayout: layout
        )
        
        collectionView.register(
            TitleCollectionViewCell.self,
            forCellWithReuseIdentifier: TitleCollectionViewCell.identifier
        )
        
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.backgroundColor = .systemBackground
        
        return collectionView
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        contentView.backgroundColor = .systemBackground
        contentView.addSubview(collectionView)
        
        collectionView.delegate = self
        collectionView.dataSource = self
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        collectionView.frame = contentView.bounds
    }
    
    public func configure(with titles: [Title]) {
        self.titles = titles
        
        DispatchQueue.main.async { [weak self] in
            self?.collectionView.reloadData()
        }
    }
    
    private func downloadTitleAt(indexPath: IndexPath) {
        DataPersistenceManager.shared.downloadTitleWith(model: titles[indexPath.row]) { result in
            switch result {
            case .success():
                NotificationCenter.default.post(
                    name: NSNotification.Name("downloaded"),
                    object: nil
                )
                
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
}

extension CollectionViewTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TitleCollectionViewCell.identifier,
            for: indexPath
        ) as? TitleCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        guard let model = titles[indexPath.row].poster_path else {
            return cell
        }
        
        cell.configure(with: model)
        return cell
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        return titles.count
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        let selectedTitle = titles[indexPath.row]
        
        guard let titleName = selectedTitle.original_title ?? selectedTitle.original_name else {
            return
        }
        
        APICaller.shared.getMovie(with: titleName + " trailer") { [weak self] result in
            switch result {
            case .success(let videoElement):
                
                guard let strongSelf = self else {
                    return
                }
                
                let viewModel = TitlePreviewViewModel(
                    title: titleName,
                    youtubeView: videoElement,
                    titleOverview: selectedTitle.overview ?? ""
                )
                
                strongSelf.delegate?.collectionViewTableViewCellDidTapCell(
                    strongSelf,
                    viewModel: viewModel,
                    title: selectedTitle
                )
                
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemAt indexPath: IndexPath,
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        
        let config = UIContextMenuConfiguration(
            identifier: nil,
            previewProvider: nil
        ) { [weak self] _ in
            
            let downloadAction = UIAction(
                title: "Thêm vào yêu thích",
                subtitle: nil,
                image: UIImage(systemName: "heart"),
                identifier: nil,
                discoverabilityTitle: nil,
                state: .off
            ) { _ in
                self?.downloadTitleAt(indexPath: indexPath)
            }
            
            return UIMenu(
                title: "",
                image: nil,
                identifier: nil,
                options: .displayInline,
                children: [downloadAction]
            )
        }
        
        return config
    }
}

// MARK: - UIKit Preview

struct CollectionViewTableViewCellPreview: UIViewRepresentable {
    
    func makeUIView(context: Context) -> UIView {
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 390, height: 220))
        containerView.backgroundColor = .systemBackground
        
        let cell = CollectionViewTableViewCell(
            style: .default,
            reuseIdentifier: CollectionViewTableViewCell.identifier
        )
        
        cell.frame = CGRect(x: 0, y: 0, width: 390, height: 220)
        
        let mockTitles: [Title] = [
            Title(
                id: 1,
                media_type: "movie",
                original_name: nil,
                original_title: "Movie 1",
                poster_path: "",
                overview: "Preview movie 1",
                vote_count: 100,
                release_date: "2024-01-01",
                vote_average: 8.0
            ),
            Title(
                id: 2,
                media_type: "movie",
                original_name: nil,
                original_title: "Movie 2",
                poster_path: "",
                overview: "Preview movie 2",
                vote_count: 200,
                release_date: "2024-01-02",
                vote_average: 7.5
            ),
            Title(
                id: 3,
                media_type: "movie",
                original_name: nil,
                original_title: "Movie 3",
                poster_path: "",
                overview: "Preview movie 3",
                vote_count: 300,
                release_date: "2024-01-03",
                vote_average: 8.2
            )
        ]
        
        cell.configure(with: mockTitles)
        
        containerView.addSubview(cell)
        return containerView
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        
    }
}

struct CollectionViewTableViewCellPreview_Previews: PreviewProvider {
    static var previews: some View {
        CollectionViewTableViewCellPreview()
            .frame(width: 390, height: 220)
            .previewDisplayName("Collection View Table View Cell")
    }
}
