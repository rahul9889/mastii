//
//  CollectionCellHomeAdBanner.swift
//  altb
//
//  Created by Raju Panwar on 15/10/22.
//

import Foundation
import UIKit

class CollectionCellHomeAdBanner : UICollectionViewCell {
	
	@IBOutlet weak var imageThumb : UIImageView!
	
	override func awakeFromNib() {
		super.awakeFromNib()
	}
    
    override func prepareForReuse() {
        self.imageThumb.image = nil
    }
}
