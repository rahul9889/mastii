//
//  NoNetworkMessagePopUpViewController.swift
//  altb
//
//  Created by multitv on 06/06/23.
//

import UIKit

class NoNetworkMessagePopUpViewController: UIViewController {

    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var cancelButton: RoundedButton!
    @IBOutlet weak var headerLogo: UIImageView!
    @IBOutlet weak var downLodsButton: UIButton!
    @IBOutlet weak var retryButton: UIButton!
    @IBOutlet weak var smsLabel: UILabel!
    
    var viewController: UIViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mainView.layer.backgroundColor = UIColor.clear.cgColor
        downLodsButton.isHidden  = false
        downLodsButton.layer.borderColor = UIColor.white.cgColor
        downLodsButton.layer.borderWidth = 0.5
        downLodsButton.layer.cornerRadius = 5
        retryButton.layer.cornerRadius = 5

    }
    
    @IBAction func downLoadsButton(_ sender: UIButton) {
        self.dismiss(animated: true) {
                let story = UIStoryboard(name: "Home", bundle: nil)
                let vc = story.instantiateViewController(withIdentifier: "DownloadCarbonkitViewController")
                self.viewController?.navigationController?.pushViewController(vc, animated: true)
           
        }
    }
    @IBAction func retryButton(_ sender: UIButton) {
             self.dismiss(animated: true)
    }
    
    @IBAction func cancelButton(_ sender: UIButton) {
       //
        UIControl().sendAction(#selector(URLSessionTask.suspend), to: UIApplication.shared, for: nil)
               //Comment if you want to minimise app
               Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { (timer) in
                   exit(0)
               }
    }
}
