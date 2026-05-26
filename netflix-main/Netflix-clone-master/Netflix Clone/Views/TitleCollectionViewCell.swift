//
//  TitleCollectionViewCell.swift
//  Netflix Clone
//

import UIKit
import SwiftUI
import SDWebImage

class TitleCollectionViewCell: UICollectionViewCell {
    
    static let identifier = "TitleCollectionViewCell"
    
    private let posterImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.image = UIImage(named: "heroImage")
        return imageView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(posterImageView)
        contentView.clipsToBounds = true
        contentView.layer.cornerRadius = 8
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        posterImageView.frame = contentView.bounds
    }
    
    public func configure(with model: String) {
        guard let url = URL(string: "https://image.tmdb.org/t/p/w500/\(model)") else {
            return
        }
        
        posterImageView.sd_setImage(with: url, completed: nil)
    }
}

// MARK: - UIKit Preview

struct TitleCollectionViewCellPreview: UIViewRepresentable {
    
    func makeUIView(context: Context) -> UIView {
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 140, height: 200))
        containerView.backgroundColor = .systemBackground
        
        let cell = TitleCollectionViewCell(
            frame: CGRect(x: 0, y: 0, width: 140, height: 200)
        )
        
        containerView.addSubview(cell)
        return containerView
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        
    }
}

struct TitleCollectionViewCellPreview_Previews: PreviewProvider {
    static var previews: some View {
        TitleCollectionViewCellPreview()
            .frame(width: 140, height: 200)
            .previewDisplayName("Title Collection View Cell")
    }
}
