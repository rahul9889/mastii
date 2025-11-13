//
//  SeasionSelectorCell.swift
//  altb
//
//  Created by Gaurav Tiwari on 24/05/23.
//

import UIKit

class SeasionSelectorCell: UICollectionViewCell {
    
    @IBOutlet weak var imageThumb : UIImageView!
    @IBOutlet weak var imagePremium : UIImageView!
    @IBOutlet weak var imagePremiumFree: UIImageView!
    @IBOutlet weak var labelDuration : UILabel!
    @IBOutlet weak var labelDescription : UILabel!
    @IBOutlet weak var lableTitle : UILabel!

    

    @IBOutlet weak var premiumTop : NSLayoutConstraint!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

}
