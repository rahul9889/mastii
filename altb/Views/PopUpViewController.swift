//
//  PopUpViewController.swift
//  altb
//
//  Created by Rajeev on 02/11/22.
//

import UIKit


protocol PopUpViewControllerDelegate:AnyObject {
    func deleteContinueWatching(confirm : Bool)
    func addContentToWatchList(confirm : Bool)
    func removeContentToWatchList(confirm : Bool)
}


class PopUpViewController: UIViewController {
    @IBOutlet weak var loginPopView: UIView!
    @IBOutlet weak var successPopView: UIView!
    @IBOutlet weak var parentalPopView: UIView!

    @IBOutlet weak var successMsgLabel: UILabel!
    @IBOutlet weak var parentalMsgLabel: UILabel!

    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var centerImageView: UIImageView!

    @IBOutlet weak var loginMsgLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    
    @IBOutlet weak var imgLogo: UIImageView!
    weak var delegate:PopUpViewControllerDelegate?
    
    @IBOutlet weak var lblMessage: UILabel!
    @IBOutlet weak var imgWarning: UIImageView!
    @IBOutlet weak var btnCancel: RoundedButton!
    
    var moveHome : Bool = false
    var message : String = ""
    var viewType : Int = 0
    var email: String = ""
    override func viewDidLoad() {
        super.viewDidLoad()

        configureView()
        if UserDefaults.standard.value(forKey: "EmailId") != nil{
            self.email = UserDefaults.standard.value(forKey: "EmailId") as! String
        }
        // 0 - login
        // 1 - error
        // 2- success
        // 3- subcribe button
        // 4/5/6/7- continue button
        // 8- parental lock popup
        
        if self.viewType == 8 {
            self.loginPopView.isHidden = true
            self.successPopView.isHidden = true
            self.parentalPopView.isHidden = false
            self.parentalMsgLabel.text = self.message
        }
        else if self.viewType == 0 {
            self.loginPopView.isHidden = false
            self.successPopView.isHidden = true
            self.parentalPopView.isHidden = true
        }
        else if self.viewType == 1 {
            self.parentalPopView.isHidden = true
            self.successMsgLabel.text = self.message
            self.loginPopView.isHidden = true
            self.successPopView.isHidden = false
            self.bottomView.backgroundColor = UIColor.red
            self.centerImageView.image = UIImage(named: "ic_exclamation.png")
        }
        else  if self.viewType == 3 {
            self.parentalPopView.isHidden = true
            self.loginPopView.isHidden = false
            self.successPopView.isHidden = true
            self.loginMsgLabel.text = self.message
            self.continueButton.setTitle("Subscribe", for: UIControl.State.normal)
        }
        else  if self.viewType == 4 || self.viewType == 6 || self.viewType == 7 {
            
            self.parentalPopView.isHidden = true
            self.loginPopView.isHidden = false
            self.successPopView.isHidden = true
            self.loginMsgLabel.text = self.message
            self.continueButton.setTitle("Continue", for: UIControl.State.normal)
            
        } else if self.viewType == 5 {
            self.parentalPopView.isHidden = true
            self.loginPopView.isHidden = false
            self.successPopView.isHidden = true
        
            
            
            if Globals.appConfigPopups != nil {
                
                if let list = Globals.appConfigPopups?.PopupList.first?.clearContinueWatching
                {

                    if list.yes_btn?.is_allow == 1{
                        continueButton.isHidden = false
                        self.continueButton.setTitle(list.yes_btn?.text, for: .normal)
                    }
                    if list.no_btn?.is_allow == 1{
                        btnCancel.isHidden = false
                        self.btnCancel.setTitle(list.no_btn?.text, for: .normal)
                    }
    
                    if list.description?.is_allow == 1{
                        loginMsgLabel.isHidden = false
                        self.loginMsgLabel.text = list.description?.text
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
        } else if self.viewType == 9{
            self.parentalPopView.isHidden = true
            self.loginPopView.isHidden = false
            self.successPopView.isHidden = true
            self.loginMsgLabel.text = self.message
            self.continueButton.setTitle("Continue", for: UIControl.State.normal)
            self.btnCancel.setTitle("Cancel", for: .normal)
        } else {
            self.parentalPopView.isHidden = true
            self.successMsgLabel.text = self.message
            self.loginPopView.isHidden = true
            self.successPopView.isHidden = false
            self.bottomView.backgroundColor = UIColor(hex: 0x0DC700);
            self.centerImageView.image = UIImage(named: "appliedCode.png")
        }
    }
    
    func configureView(){
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dismissView)))
    }
    
    @objc func dismissView(){
        self.dismiss(animated: false) {
            if self.moveHome == true {
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().showDashboard()
                }
            }
        }
    }

    
    @IBAction func cancelButtonPressed(_ button : UIButton) {
        self.dismiss(animated: false) {
            
            if self.moveHome == true {
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().showDashboard()
                }
            }
        }
    }
    
    @IBAction func watchNowButtonPressed(_ button : UIButton) {
        self.dismiss(animated: false) {
            DispatchQueue.main.async {
                SceneDelegate.getSceneDelegate().showDashboard()
            }
        }
    }
    
    @IBAction func continueButtonPressed(_ button : UIButton) {
        if self.viewType == 7
        {
            // delete  watching
            self.dismiss(animated: true) {
                self.delegate?.removeContentToWatchList(confirm: true)
            }
        }
        else if self.viewType == 6
        {
            // add watching
            self.dismiss(animated: true) {
                self.delegate?.addContentToWatchList(confirm: true)
            }
        }
        else if self.viewType == 5
        {
            // delete continue watching
            self.dismiss(animated: true) {
                self.delegate?.deleteContinueWatching(confirm: true)
            }
        }
        else if self.viewType == 4
        {
            self.dismiss(animated: true) {
                DispatchQueue.main.async {
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "DeleteContentNotification"), object: nil, userInfo: nil)
                }
            }
        }
        else if self.viewType == 9 {
            self.dismiss(animated: true) {
                DispatchQueue.main.async {
                    let story = UIStoryboard(name: "Settings", bundle: nil)
                    if let vc = story.instantiateViewController(withIdentifier: "LinkAccountViewController") as? LinkAccountViewController {
                        vc.isLinkEmail = true
                        vc.emailId = self.email
                        vc.modalPresentationStyle = .overCurrentContext
                        vc.modalTransitionStyle = .crossDissolve
                        UIApplication.topViewController()?.present(vc, animated: true, completion: {
                        })
                    }
                }
            }
        }
        else {
            let title = button.title(for: UIControl.State.normal)
        
            self.dismiss(animated: true) {
                if title == "Subscribe"
                {
                    let story = UIStoryboard(name: "Login", bundle: nil)
                    let vc = story.instantiateViewController(withIdentifier: "SubscriptionViewController")
                    vc.modalPresentationStyle = .fullScreen
                    let nav = UINavigationController(rootViewController: vc)
                    UIApplication.topViewController()?.present(nav, animated: true)
                }
                else {
                    let story = UIStoryboard(name: "Login", bundle: nil)
                    let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
					let nav = UINavigationController(rootViewController: vc)
				nav.modalPresentationStyle = .fullScreen
					UIApplication.topViewController()?.present(nav, animated: true)
                }
            }
        }
        
    }
}
