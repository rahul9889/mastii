//
//  ChangeViewingRestructionsViewController.swift
//  altb
//
//  Created by Rajeev on 16/12/22.
//

import UIKit

class ChangeViewingRestructionsViewController: UIViewController {
    var restriction = ""
    
    @IBOutlet weak var stackView : UIStackView!
    @IBOutlet weak var stackViewHeight : NSLayoutConstraint!

    var age_group_list : [[String : AnyObject]]?
    
    var restriction_title: String = ""
    var parentalID: String = ""

    func dynamicRestrictionOptions () {
        let makeButton: (String?, String?, String?) -> UIButton = { [self] title, tag, idMain in
            let button = UIButton()
            button.setTitle(title, for: .normal)
            button.setTitle(tag, for: .disabled)
            button.setTitle(idMain, for: .focused)

            button.setTitleColor(.white, for: .normal)
            button.setTitleColor(.white, for: .selected)
            
            if isPad{
                button.titleLabel?.font = UIFont(name: "GothamHTF-Medium", size: 25)
            }else{
                button.titleLabel?.font = UIFont(name: "GothamHTF-Medium", size: 16)
            }
            
            button.setImage(try! UIImage(imageName: "outline"), for: UIControl.State.normal)
            button.setImage(try! UIImage(imageName: "checked"), for: UIControl.State.selected)
            button.backgroundColor = .clear
            button.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 10)
            button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 0)
            button.addTarget(self, action: #selector(restrictionsButton(_:)), for: .touchUpInside)
            button.contentHorizontalAlignment = UIControl.ContentHorizontalAlignment.left

            return button
        }
        
        var height = 0
        if let parental_lock = self.age_group_list  {
            for index in 0..<parental_lock.count {
                let item = parental_lock[index]
                
                let button = makeButton( item["title"] as? String, item["age_group"] as? String, item["id"] as? String)
                if let age_group = item["age_group"] as? String
                {
                    if Int(age_group) == Globals.loggedInUser?.restriction_level
                    {
                        button.isSelected = true
                        self.restriction = age_group
                    }
                }
                
                self.stackView.addArrangedSubview(button)
                if isPad{
                    height = height + 60
                }else{
                    height = height + 40
                }
            }
        }
        if isPad{
            self.stackView.spacing = 20
        }else{
            self.stackView.spacing = 10
        }
        
        self.stackViewHeight.constant = CGFloat(height)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "PARENTAL LOCK")
        
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
//
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            //vc.modalPresentationStyle = .fullScreen
            vc.viewController = self
                self.present(vc, animated: true)
            return
        }
        else {
            HTTPRequests.getAgeGroupSettings { response, error in
                if let res = response {
                    self.age_group_list = res["agegp_list"] as? [[String : AnyObject]]
                    DispatchQueue.main.async {
                        self.dynamicRestrictionOptions()
                    }

                }
            }
        }
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func restrictionsButton(_ button : UIButton) {
        
        let _ = stackView.subviews.compactMap{ $0 as? UIButton }.map { $0.isSelected = false }

        button.isSelected = true
        self.restriction = button.title(for: UIControl.State.disabled) ?? ""
        self.restriction_title = button.title(for: UIControl.State.normal) ?? ""
        self.parentalID = button.title(for: UIControl.State.focused) ?? ""

        print("restriction selected button",self.parentalID)
    }
    
    
    @IBAction func updateButton(_ button : UIButton) {
        if Globals.loggedInUser?.login_type == "phone"
        {
            Utils().showVerifyOTPView(delegate: self, linkMobile: true)
        }
        else {
            if ((Globals.loggedInUser?.password == nil) || (Globals.loggedInUser?.password?.count == 0)) {
                Utils().showSetPasswordView(delegate: self)
                return
            }
            Utils().showVerifyPasswordView(delegate: self)
            // TODO enter password.
        }
    }
    
    func changeRestrictLevel() {
        if let user_id = Globals.loggedInUser?.id
        {
            HTTPRequests.setParentalControlRestrictLevel(userId: "\(user_id)", pin: Globals.parentalLockPIN, level: self.restriction, title: self.restriction_title,parental_id: self.parentalID) { result, message in
                
                DispatchQueue.main.async {
                    
                    if result == true
                    {
                        Utils.updateParentalLock(restriction_level: Int(self.restriction) ?? 0, restriction_title:  self.restriction_title, is_parental: 1)
                        
                        self.restriction = ""
                        self.navigationController?.popViewController(animated: true)
                        
                        Toast.show(message: "Your Viewing Restuctions changed successfully", controller: UIApplication.topViewController()!)
                        
                    }
                    else {
                        Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                    }
                }
            }
        }
    }
    
}

extension ChangeViewingRestructionsViewController: SetPasswordViewControllerDelegate {
    func setPasswordSuccessfully() {
        
    }
}

extension ChangeViewingRestructionsViewController: VerifyOTPViewControllerDelegate {

    func verifyOTPFailed()
    {
        
        
    }
    
    func verifyOTP() {
        self.changeRestrictLevel()
    }
}

extension ChangeViewingRestructionsViewController : VerifyPasswordViewControllerDelegate {
    
    func verifyPasswordFailed()
    {
        
    }
    
    func verifyPassword() {
        self.changeRestrictLevel()
    }
}
