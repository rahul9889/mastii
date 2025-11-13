//
//  SideMenuCell.swift
//  altb
//
//  Created by Raju Panwar on 28/09/22.
//

import UIKit

class SideMenuCell: UITableViewCell {
    
    class var identifier: String { return String(describing: self) }
    class var nib: UINib { return UINib(nibName: identifier, bundle: nil) }
    
    @IBOutlet var iconImageView: UIImageView!
    @IBOutlet var titleLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        // Background
        self.backgroundColor = .clear
        
        // Icon
        self.iconImageView.tintColor = .white
        
        // Title
//        self.titleLabel.textColor = .white
    }
	
	override func setSelected(_ selected: Bool, animated: Bool) {
		if (selected) {
			titleLabel.font = UIFont(name: "GothamHTF-Bold", size: 18)
		}
		else {
			titleLabel.font = UIFont(name: "GothamHTF-Book", size: 18)
		}
		super.setSelected(selected, animated: animated)
	}
	
	func setEnable(enable : Bool) {
		self.titleLabel.isEnabled = enable
		self.isUserInteractionEnabled = enable
	}
}
