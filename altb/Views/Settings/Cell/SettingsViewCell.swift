//
//  SettingsViewCell.swift
//  altb
//
//  Created by Rajeev Sharma on 29/09/22.
//

import UIKit

class SettingsViewCell: UITableViewCell {

    @IBOutlet weak var labelTitle: UILabel!
    @IBOutlet weak var labelSubTitle: UILabel!
    @IBOutlet weak var arrowImageView: UIImageView!
    @IBOutlet weak var switchContr: UISwitch!

    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
