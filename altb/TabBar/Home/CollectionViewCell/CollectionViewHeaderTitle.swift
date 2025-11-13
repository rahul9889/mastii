//
//  CollectionViewHeaderTitle.swift
//  altb
//
//  Created by Raju Panwar on 05/10/22.
//

import Foundation
import UIKit

class CollectionViewHeaderTitle : UICollectionReusableView {
	
	@IBOutlet weak var titleLable : UILabel!
	@IBOutlet weak var buttonViewAll : UIButton!
	
	var section : Int?
	var viewController : UIViewController?
	
	@IBAction func viewAllContent(_ button : UIButton) {
		
		if let sec = section, let controller = viewController as? HomeViewController {
			
			controller.viewAllClickedAt(sec)
		}
        else if let sec = section, let controller = viewController as? PremiumViewController {
            
            controller.viewAllClickedAt(sec)
        }
	}
}
