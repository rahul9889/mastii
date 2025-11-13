//
//  LogoutViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 24/01/23.
//

import UIKit
import SVGKit
import FirebaseAnalytics

class LogoutViewController: UIViewController {

    @IBOutlet weak var logoutButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    
    @IBOutlet weak var lblMessage: UILabel!
    @IBOutlet weak var imgLogo: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
//        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        cancelButton.layer.borderColor = UIColor.white.cgColor
        cancelButton.layer.borderWidth = 2
        cancelButton.layer.cornerRadius = 8
        logoutButton.layer.cornerRadius = 8
//        logoutButton.isHidden = true
//        cancelButton.isHidden = true
//        self.lblMessage.isHidden = true
//        self.imgLogo.isHidden = true


        
        
        if Globals.appConfigPopups != nil {
            if let list = Globals.appConfigPopups?.PopupList.first?.logout
            {
                if list.yes_btn?.is_allow == 1{
                    logoutButton.isHidden = false
                    self.logoutButton.setTitle(list.yes_btn?.text, for: .normal)
                }
                if list.no_btn?.is_allow == 1{
                    cancelButton.isHidden = false
                    self.cancelButton.setTitle(list.no_btn?.text, for: .normal)
                }
                if list.description?.is_allow == 1{
                    lblMessage.isHidden = false
                    self.lblMessage.text = list.description?.text
                }
                if list.logo.is_allow == 1{
                    imgLogo.isHidden = false
                    DispatchQueue.main.async {
                        
//                            let svg = URL(string: list.logo.ios ?? "")!
//                            let data = try? Data(contentsOf: svg)
//                            let receivedimage: SVGKImage = SVGKImage(data: data)
//                            self.imgLogo.image = receivedimage.uiImage
                    }
                }
                
                

            }
        }
    }
    
    
    
    @IBAction func logoutButtonAction(_ sender: Any) {
        logOut()
    }
    
    @IBAction func cancelButtonAction(_ sender: Any) {
        self.dismiss(animated: false, completion: {
            DispatchQueue.main.async {
                
                SceneDelegate.getSceneDelegate().showDashboard()
            }
        })
    }
    
    func logOut() {
        guard let userID = Globals.loggedInUser?.id else {
            Utils.removedLoggedInInformation()
            self.dismiss(animated: false, completion: {
                DispatchQueue.main.async {
                    
                    SceneDelegate.getSceneDelegate().showDashboard()
                }
            })


            return
            
        }
        
        LoginRequest().hitLogout(userID: String(userID), logout_type: "1") { (status) in

            DispatchQueue.main.async {
                if status {
                    Utils.removedLoggedInInformation()
                    self.dismiss(animated: false, completion: {
                        DispatchQueue.main.async {
                            
                            SceneDelegate.getSceneDelegate().showDashboard()
                        }
                    })
                    let analyticsManager = AnalyticsManager.shared
                    analyticsManager.logEvent(eventId: "LOGOUT", parameters: [
                        "user-Id": userID as NSObject,
                        "Device": "ios" as NSObject
                    ])
                    print("Event Logout")
                }else {
                    print("Not able to logout")
                    Utils.showMessagePop(message:"Please try again", type: 1)
                }
            }
        }
    }
}
