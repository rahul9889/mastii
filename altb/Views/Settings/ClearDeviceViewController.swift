//
//  ClearDeviceViewController.swift
//  altb
//
//  Created by Racit on 05/03/23.
//

import UIKit


@objc protocol ClearDeviceViewControllerDelegate:AnyObject {
    func clearDevices(value : Bool)
}

class ClearDeviceViewController: UIViewController {
    @IBOutlet weak var BgView: UIView!
    
    @IBOutlet weak var clearButton: UIButton!
    @IBOutlet weak var cancelMButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    
    weak var delegate:ClearDeviceViewControllerDelegate?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)

        cancelMButton.layer.cornerRadius = 8
        clearButton.layer.cornerRadius = 8
    }
    
    @IBAction func clearButtonAction(_ sender: Any) {
        guard let userID = Globals.loggedInUser?.id else {
            return
        }
        
        LoginRequest().hitLogout(userID: String(userID), logout_type: "all") { (status) in

            if status {
                
            }
            else {
                print("Not able to logout")
            }
            
            DispatchQueue.main.async {
              
                self.dismiss(animated: false) {
                    DispatchQueue.main.async {
                        SceneDelegate.getSceneDelegate().showDashboard()
                    }
                }
            }
        }
    }
    
    @IBAction func cancelButton(_ sender: Any) {
        self.dismiss(animated: false) {
            Utils.removedLoggedInInformation()
            SceneDelegate.getSceneDelegate().showDashboard()
            
            //self.delegate?.clearDevices(value: false)
        }
    }
    
}
