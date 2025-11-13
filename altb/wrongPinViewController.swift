//
//  wrongPinViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 29/11/22.
//

import UIKit

class wrongPinViewController: UIViewController {

    @IBOutlet var BGView: UIView!
    override func viewDidLoad() {
        super.viewDidLoad()
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        BGView.addGestureRecognizer(tap)
    }
    
    @IBAction func cancelButtonAction(_ sender: Any) {
        self.dismiss(animated: false, completion: nil)
    }
    
    @objc func handleTap(_ sender: UITapGestureRecognizer? = nil) {
        self.dismiss(animated: false, completion: nil)
    }
}
