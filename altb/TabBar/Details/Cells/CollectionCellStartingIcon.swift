//
//  CollectionCellStartingIcon.swift
//  altb
//
//  Created by Raju Panwar on 05/10/22.
//

import Foundation
import UIKit

class CollectionCellStartingIcon : UICollectionViewCell {
	
	@IBOutlet weak var imageStarIcon : UIImageView!
	@IBOutlet weak var labelName : UILabel!
	
	override func awakeFromNib() {
		super.awakeFromNib()
		
		DispatchQueue.main.async {
			self.imageStarIcon.layer.cornerRadius = self.imageStarIcon.frame.size.height / 2.0
		}
	}
	
	override func prepareForReuse() {
		imageStarIcon.image = nil
		labelName.text = ""
	}
}
