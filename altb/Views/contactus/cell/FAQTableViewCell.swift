//
//  FAQTableViewCell.swift
//  altb
//
//  Created by Gaurav Tiwari on 05/05/23.
//

import UIKit

class FAQTableViewCell: UITableViewCell {

    @IBOutlet weak var imgFAQ: UIImageView!
    @IBOutlet weak var lblFaqTitle: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
