//
//  VideosViewController.swift
//  altb
//
//  Created by Raju Panwar on 28/09/22.
//

import UIKit

class VideosViewController: UIViewController {
	
	@IBOutlet weak var topMenuBG: UIView!
	var selectedOption = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
		self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
		self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
//		self.navigationItem.titleView = Utils.navigationTitle(title: "Shows")
		
		let codeSegmented = CustomSegmentedControl()
		codeSegmented.backgroundColor = .clear
		codeSegmented.delegate = self
		topMenuBG.addSubview(codeSegmented)
		DispatchQueue.main.async {
			codeSegmented.frame = CGRect(x: 0, y: 0, width: self.topMenuBG.frame.width, height: self.topMenuBG.frame.height - 2)
			
			codeSegmented.setButtonTitles(buttonTitles: ["Shows","Movies", "Comedy"])
		}
		
		self.setNavigationName()
		DispatchQueue.main.async {
			codeSegmented.setIndex(index: self.selectedOption)
		}
    }
    
}

extension VideosViewController : CustomSegmentedControlDelegate {
	
	func change(to index: Int) {
		print("Next index is - \(index)")
		setNavigationName()
	}
	
	func setNavigationName() {
		if (self.selectedOption == 0) {			// Shows
			self.navigationItem.titleView = Utils.navigationTitle(title: "Shows")
		}
		else if ( self.selectedOption == 1) {		// Movies
			self.navigationItem.titleView = Utils.navigationTitle(title: "Movies")
		}
		else if ( self.selectedOption == 2) {		// Comedy
			self.navigationItem.titleView = Utils.navigationTitle(title: "Comedy")
		}
	}
	
}
