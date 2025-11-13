//
//  SubscriptionPopupViewController.swift
//  altb
//
//  Created by Multi TV on 10/05/23.
//

import UIKit
protocol SubscriptionPopupViewControllerDelegate:AnyObject {
    func upodateTransactionHistory()
}
class SubscriptionPopupViewController: UIViewController {

    @IBOutlet weak var statusView: UIView!
    @IBOutlet weak var CancelSubscriptionButton: UIButton!
    @IBOutlet weak var imgWarning: UIImageView!
    @IBOutlet weak var cancelButton: UIButton!
    
    @IBOutlet weak var stackHeight: NSLayoutConstraint!
    @IBOutlet weak var warningheightConstant: NSLayoutConstraint!
    @IBOutlet weak var lblMessage: UILabel!
    @IBOutlet weak var imgLogo: UIImageView!
    
    weak var delegate:SubscriptionPopupViewControllerDelegate?

    var popupType = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)

        cancelButton.layer.borderColor = UIColor.white.cgColor
        cancelButton.layer.borderWidth = 2
        cancelButton.layer.cornerRadius = 8
        CancelSubscriptionButton.layer.cornerRadius = 8
        CancelSubscriptionButton.isHidden = true
        cancelButton.isHidden = true
        self.lblMessage.isHidden = true
        self.imgLogo.isHidden = true


        
        if popupType == "subscription_recancel_alert"{
            if Globals.appConfigPopups != nil {
                if let list = Globals.appConfigPopups?.PopupList.first?.subscription_recancel_alert
                {
                    CancelSubscriptionButton.isHidden = true
                    cancelButton.isHidden = true
                    stackHeight.constant = 0.0
                    statusView.backgroundColor = .red
                    if list.description?.is_allow == 1{
                        lblMessage.isHidden = false
                        self.lblMessage.text = list.description?.text
                    }
                    if list.logo.is_allow == 1{
                        imgLogo.isHidden = false
                        DispatchQueue.global().async {
                            Download().getImage(path: list.logo.ios ?? "") { data in
                                if let d = data {
                                    DispatchQueue.main.async {
                                        if let image = UIImage(data: d) {
                                            self.imgLogo.image = image
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    

                }
            }
            
        }else if popupType == "subscription_cancel_alert"
        {
            if Globals.appConfigPopups != nil {
                if let list = Globals.appConfigPopups?.PopupList.first?.subscription_cancel_alert
                {
                    if list.yes_btn?.is_allow == 1{
                        CancelSubscriptionButton.isHidden = false
                        self.CancelSubscriptionButton.setTitle(list.yes_btn?.text, for: .normal)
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
                        DispatchQueue.global().async {
                            Download().getImage(path: list.logo.ios ?? "") { data in
                                if let d = data {
                                    DispatchQueue.main.async {
                                        if let image = UIImage(data: d) {
                                            self.imgLogo.image = image
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }else if popupType == "subscription_cancel_succcess_alert"
        {
            if Globals.appConfigPopups != nil {
                if let list = Globals.appConfigPopups?.PopupList.first?.subscription_cancel_succcess_alert
                {
                    stackHeight.constant = 0.0

                    if list.description?.is_allow == 1{
                        lblMessage.isHidden = false
                        self.lblMessage.text = list.description?.text
                    }
                    if list.logo.is_allow == 1{
                        imgLogo.isHidden = false
                        DispatchQueue.global().async {
                            Download().getImage(path: list.logo.ios ?? "") { data in
                                if let d = data {
                                    DispatchQueue.main.async {
                                        if let image = UIImage(data: d) {
                                            self.imgLogo.image = image
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        
        

    }
    
    
    @IBAction func cancelButtonPressed(_ button : UIButton) {
        print(popupType)
        if popupType == "subscription_cancel_succcess_alert"{
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "UpdateTransactionHistory"), object: nil, userInfo:nil)

        }


        self.dismiss(animated: false) {
            
        }
    }
    @IBAction func cancelSubscriptionAction(_ sender: Any) {
        DispatchQueue.main.async {
            UIApplication.shared.open(URL(string: "https://apps.apple.com/account/subscriptions")!, options: [:], completionHandler: nil)
        }
        self.cancelSubscriptionAction()
        self.dismiss(animated: false)
    }
    
    @IBAction func cancelButtonAction(_ sender: Any) {

        self.dismiss(animated: false, completion: nil)
    }
    private func cancelSubscriptionAction () {
        DispatchQueue.global(qos: .background).async {
            if let package = Globals.activeSubscribe?.packages_list[0] {

                HTTPRequests.cancelSubscriptions(subscription_id: package.subscription_id, package_id: package.package_id, subscriber_id: "\(Globals.loggedInUser?.id ?? 0)",order_id: package.order_id, completion: { result, message in
                    
                    DispatchQueue.main.async {
                        if result == true {
                          //  Utils.showMessagePop(message: message ?? "Done", type: 2)
                            
                            if Globals.appConfigPopups != nil {
                                if (Globals.appConfigPopups?.PopupList.first?.subscription_cancel_succcess_alert) != nil
                                {
                                    DispatchQueue.main.async {
                                        
                                        let story = UIStoryboard(name: "Login", bundle: nil)
                                        if let vc = story.instantiateViewController(withIdentifier: "SubscriptionPopupViewController") as? SubscriptionPopupViewController {
                                            vc.modalPresentationStyle = .overCurrentContext
                                            vc.modalTransitionStyle = .crossDissolve
                                            vc.popupType = "subscription_cancel_succcess_alert"

                                            UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                                
                                               print("testing...")
                                            })
                                        }
                                    }
                                }
                                
                            }
                        }
                        else
                        {
                            Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                        }
                    }
                });
            }
        }
    }
//    func cancelSubscription() {
//        guard let userID = Globals.loggedInUser?.id else {
//            Utils.removedLoggedInInformation()
//            self.dismiss(animated: false, completion: {
//                DispatchQueue.main.async {
//
//                    SceneDelegate.getSceneDelegate().showDashboard()
//                }
//            })
//
//
//            return
//        }
//
//        LoginRequest().hitLogout(userID: String(userID), logout_type: "1") { (status) in
//
//            DispatchQueue.main.async {
//                if status {
//                    Utils.removedLoggedInInformation()
//                    self.dismiss(animated: false, completion: {
//                        DispatchQueue.main.async {
//
//                            SceneDelegate.getSceneDelegate().showDashboard()
//                        }
//                    })
//
//                }else {
//                    print("Not able to logout")
//                    Utils.showMessagePop(message:"Please try again", type: 1)
//                }
//            }
//        }
//    }

}
