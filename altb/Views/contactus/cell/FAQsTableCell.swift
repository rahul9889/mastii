//
//  FAQsTableCell.swift
//
//  Created by Raju Panwar on 27/09/22.
//

import UIKit

class FAQsTableCell: UITableViewCell {
	
	class var identifier: String { return String(describing: self) }
	class var nib: UINib { return UINib(nibName: identifier, bundle: nil) }
	
	@IBOutlet weak var stackView : UIStackView!
	@IBOutlet weak var labelTitle : UILabel!
	@IBOutlet weak var labelDetail : UILabel!
	@IBOutlet weak var arrowDetail : UIImageView!
	@IBOutlet weak var detailView : UIView! {
		didSet {
			detailView.isHidden = true
		}
	}
	
	override func awakeFromNib(){
		super.awakeFromNib()
	}
}
