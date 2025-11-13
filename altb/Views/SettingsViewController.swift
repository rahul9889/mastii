//
//  SettingsViewController.swift
//  altb
//
//  Created by Raju Panwar on 28/09/22.
//

import UIKit

class SettingsViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
		self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
		self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
		self.navigationItem.titleView = Utils.navigationTitle(title: "Settings")
    }
}
