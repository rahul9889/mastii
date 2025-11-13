//
//  NotificationTableCell.swift
//  DemoIOS
//
//  Created by Rajeev Sharma on 28/09/22.
//

import UIKit

class NotificationTableCell: UITableViewCell {
    class var identifier: String { return String(describing: self) }
    class var nib: UINib { return UINib(nibName: identifier, bundle: nil) }
    
    @IBOutlet weak var stackView : UIStackView!
    @IBOutlet weak var labelTitle : UILabel!
    @IBOutlet weak var labelDetail : UILabel!
    @IBOutlet weak var arrowDetail : UIImageView!
    @IBOutlet weak var contentImage : UIImageView!

    @IBOutlet weak var detailView : UIView! {
        didSet {
            detailView.isHidden = true
        }
    }
    
    @IBOutlet weak var contentImgWidthConstraint: NSLayoutConstraint!
    @IBOutlet weak var contentImgHeightConstraint: NSLayoutConstraint!

    override func awakeFromNib(){
        super.awakeFromNib()
    }
    
    override func prepareForReuse() {
        self.contentImage.image = nil
        self.labelTitle.text = ""
        self.labelDetail.text = ""
    }
}
