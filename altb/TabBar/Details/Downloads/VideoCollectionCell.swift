//
//  VideoCollectionCell.swift
//
//  Created by Raju Panwar on 01/10/22.
//

import UIKit

class VideoCollectionCell: UICollectionViewCell {
	
	class var identifier: String { return String(describing: self) }
	class var nib: UINib { return UINib(nibName: identifier, bundle: nil) }
	
	
	@IBOutlet weak var imageThumb : UIImageView!
    @IBOutlet weak var imagePremiumFree: UIImageView!
    @IBOutlet weak var imagePremium : UIImageView!
		
	override func awakeFromNib(){
		super.awakeFromNib()
		let view = UIView()
		view.backgroundColor = .darkGray
		self.selectedBackgroundView = view
		imageThumb.layer.cornerRadius = 5
        
	}
	
}
