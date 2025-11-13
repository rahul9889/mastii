//
//  PlayerSettingsCell.swift
//  altb
//
//  Created by Raju Panwar on 11/02/23.
//

import Foundation
import UIKit

class PlayerSettingsCell: UITableViewCell {
	
	@IBOutlet weak var labelName : UILabel!
	@IBOutlet weak var button : UIButton!
	
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var btnSelectedItem: UIButton!
    var selectedSetting = 0

    override func prepareForReuse() {
		
		self.labelName.text = ""
		
	}
	
	override func setSelected(_ selected: Bool, animated: Bool) {
//		self.button.isSelected = selected
		super.setSelected(selected, animated: animated)
        
//		if ( selected ) {
//			self.button.setImage(UIImage(systemName: "circle.fill"), for: .normal)
//            bgView.backgroundColor = .gray
//            btnSelectedItem.isHidden = false
//		}
//		else {
//			self.button.setImage(UIImage(systemName: "circle"), for: .normal)
//            contentView.backgroundColor = .clear
//            bgView.backgroundColor = .clear
//            btnSelectedItem.isHidden = true
//		}
	}
//    override func setSelected(_ selected: Bool, animated: Bool) {
//            super.setSelected(selected, animated: animated)
//
//            if selected {
//                bgView.backgroundColor = .gray
//                btnSelectedItem.isHidden = false
//            } else {
//                contentView.backgroundColor = .clear
//                btnSelectedItem.isHidden = true
//
//            }
//        }
}
