//
//  ContactResponseViewController.swift
//  altb
//
//  Created by Mukul Chauhan  on 11/05/23.
//

import UIKit

class ContactResponseViewController: UIViewController {

    @IBOutlet weak var statusView: UIView!
    @IBOutlet weak var yesButton: UIButton!
    @IBOutlet weak var imgWarning: UIImageView!
    @IBOutlet weak var noButton: UIButton!
    
    @IBOutlet weak var stackHeight: NSLayoutConstraint!
    @IBOutlet weak var warningheightConstant: NSLayoutConstraint!
    @IBOutlet weak var lblMessage: UILabel!
    @IBOutlet weak var imgLogo: UIImageView!
//    weak var delegate:SubscriptionPopupViewControllerDelegate?

    var popupType = ""
    override func viewDidLoad() {
        super.viewDidLoad()
//        self.showSuccessPopUp()
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)

        noButton.layer.borderColor = UIColor.white.cgColor
        noButton.layer.borderWidth = 2
        noButton.layer.cornerRadius = 8
        yesButton.layer.cornerRadius = 8
        yesButton.isHidden = true
        noButton.isHidden = true
        self.lblMessage.isHidden = true
        self.imgLogo.isHidden = true


        
        if popupType == "contact_us_success"{
            if Globals.appConfigPopups != nil {
                if let list = Globals.appConfigPopups?.PopupList.first?.contact_success
                {
                    yesButton.isHidden = true
                    noButton.isHidden = true
                    stackHeight.constant = 0.0
                    statusView.backgroundColor = .green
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
                    if list.success_icon.is_allow == 1{
                        imgWarning.isHidden = false
                        DispatchQueue.global().async {
                            Download().getImage(path: list.success_icon.ios ?? "") { data in
                                if let d = data {
                                    DispatchQueue.main.async {
                                        if let image = UIImage(data: d) {
                                            self.imgWarning.image = image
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
        if popupType == "contact_us_success"{
            self.dismiss(animated: false)
//            self.navigationController?.popViewController(animated: true)
            SceneDelegate.getSceneDelegate().showDashboard()
        }else{
            self.dismiss(animated: false)
        }
    }
    @IBAction func yesButtonAction(_ sender: Any) {
        self.dismiss(animated: false)
    }
    
    @IBAction func noButtonAction(_ sender: Any) {
        self.dismiss(animated: false, completion: nil)
    }
    
//    private func showSuccessPopUp() {
//        DispatchQueue.global(qos: .background).async {
//            if let package = Globals.activeSubscribe?.packages_list[0] {
//                HTTPRequests.cancelSubscriptions(subscription_id: package.subscription_id, package_id: package.package_id, subscriber_id: "\(Globals.loggedInUser?.id ?? 0)", completion: { result, message in
//
//                    DispatchQueue.main.async {
//                        if result == true {
//                          //  Utils.showMessagePop(message: message ?? "Done", type: 2)
//
//                            if Globals.appConfigPopups != nil {
//                                if (Globals.appConfigPopups?.PopupList.first?.contact_success) != nil
//                                {
//                                    DispatchQueue.main.async {
//
//                                        let story = UIStoryboard(name: "Login", bundle: nil)
//                                        if let vc = story.instantiateViewController(withIdentifier: "ContactResponseViewController") as? ContactResponseViewController {
//                                            vc.modalPresentationStyle = .overCurrentContext
//                                            vc.modalTransitionStyle = .crossDissolve
//                                            vc.popupType = "contact_us_success"
//
//                                            UIApplication.topViewController()?.present(vc, animated: true, completion: {
//
//                                               print("testing...")
//                                            })
//                                        }
//                                    }
//                                }
//
//                            }
//                        }
//                        else
//                        {
//                            Utils.showMessagePop(message: message ?? "Please try again", type: 1)
//                        }
//                    }
//                });
//            }
//        }
//    }
}
