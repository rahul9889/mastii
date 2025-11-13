//
//  ParentalLockViewController.swift
//  altb
//
//  Created by Rajeev Sharma on 30/09/22.
//

import UIKit
import VKPinCodeView

class ParentalLockViewController: UIViewController {
    @IBOutlet weak var parentalLockPinView : UIView!
    @IBOutlet weak var parentalLockConfirmPinView : UIView!
    @IBOutlet weak var parentalLockCurrentPinView : UIView!
    @IBOutlet weak var currentPinViewHeight : NSLayoutConstraint!
    
    @IBOutlet weak var parentalLockButton : UIButton!

    @IBOutlet weak var stackView : UIStackView!
    @IBOutlet weak var stackViewHeight : NSLayoutConstraint!

    var pinView: VKPinCodeView!
    var confirmPinView: VKPinCodeView!
    var currentPinView: VKPinCodeView!
    var isConfirmPinEntered = false

    var pinCode = ""
    var restriction = "0"
    var currentPinResponse = ""
    var restriction_title = ""
    var parentalId = ""
    var forgotPin = false

    var age_group_list : [[String : AnyObject]]?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "PARENTAL LOCK")
        
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(backgroundTap))
        tapGestureRecognizer.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapGestureRecognizer)
        
        if Globals.loggedInUser?.is_parental == 1 || Globals.loggedInUser?.is_parental == 2 {
            
            self.currentPinViewHeight.constant = 0
//            self.currentParentalLockPinViewUI()
            self.parentalLockButton.setTitle("Update Parental Lock", for: UIControl.State.normal)
        }
        else {
            self.currentPinViewHeight.constant = 0
            self.parentalLockButton.setTitle("Set Parental Lock", for: UIControl.State.normal)
        }
       
        self.parentalLockPinViewUI()
        self.parentalLockConfirmPinViewUI()
         
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            //vc.modalPresentationStyle = .fullScreen
            vc.viewController = self
                self.present(vc, animated: true)
            return
        }
        else {
            DispatchQueue.global(qos: .background).async {
                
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

    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
    }
    
    func dynamicRestrictionOptions () {
        let makeButton: (String?, String?) -> UIButton = { [self] title, tag in
            let button = UIButton()
            button.setTitle(title, for: .normal)
            button.setTitle(tag, for: .disabled)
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
                
                var button = makeButton( item["title"] as? String, item["age_group"] as? String)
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
    
    @objc func backgroundTap(_ sender: UITapGestureRecognizer) {
        
        self.view.endEditing(true)
    }
    
    func currentParentalLockPinViewUI()
    {
        
        
        currentPinView = VKPinCodeView()
        currentPinView._textField.isSecureTextEntry = true
        currentPinView.translatesAutoresizingMaskIntoConstraints = false
        parentalLockCurrentPinView.addSubview(currentPinView)
        currentPinView.spacing = 30
        currentPinView.leadingAnchor.constraint(equalTo: parentalLockCurrentPinView.leadingAnchor, constant: 5).isActive = true
        currentPinView.trailingAnchor.constraint(equalTo: parentalLockCurrentPinView.trailingAnchor, constant: -5).isActive = true
        currentPinView.centerYAnchor.constraint(equalTo: parentalLockCurrentPinView.centerYAnchor).isActive = true
        currentPinView.heightAnchor.constraint(equalToConstant: 40).isActive = true
        currentPinView.onSettingStyle = {
            UnderlineStyle(font: UIFont(name: "GothamHTF-Bold", size: 20)!, textColor: .white, errorTextColor: .red, lineColor: .clear, selectedLineColor: .red, lineWidth: 2, errorLineColor: .red)
        }
        
//        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(ParentalLockViewController.backgroundTap))
//        tapGestureRecognizer.cancelsTouchesInView = false
//        currentPinView.addGestureRecognizer(tapGestureRecognizer)
        
        
        currentPinView.onComplete = { code, pinView in
            
            DispatchQueue.global(qos: .background).async {
                
                if let user_id = Globals.loggedInUser?.id
                {
                    HTTPRequests.validateParentalPin(userId: "\(user_id)", pin: code, completionHandler: { result, response in
                        
                        if result == false
                        {
                            DispatchQueue.main.async {
                                self.currentPinView.resetCode()
                                self.currentPinView.becomeFirstResponder()
                                Utils.showMessagePop(message: response ?? "Invalid Current PIN", type: 1)
                            }
                        }
                        else {
                            if let res = response
                            {
                                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                                if Globals.kDebugLoggingEnable {
                                    
                                    print("DECRIPT - \(decript)")
                                }
                                Globals.parentalLockPIN = code
                                self.currentPinResponse = decript
                            }
                            
                        }
                    })
                }
                
            }

        }

        currentPinView.validator = validator(_:)
    }
    
    private func validator(_ code: String) -> Bool {
        
        return !code.trimmingCharacters(in: CharacterSet.decimalDigits.inverted).isEmpty
    }

    func parentalLockPinViewUI()
    {
        pinView = VKPinCodeView()
        pinView._textField.isSecureTextEntry = true
           pinView.translatesAutoresizingMaskIntoConstraints = false
        parentalLockPinView.addSubview(pinView)
        pinView.spacing = 30
        pinView.leadingAnchor.constraint(equalTo: parentalLockPinView.leadingAnchor, constant: 5).isActive = true
        pinView.trailingAnchor.constraint(equalTo: parentalLockPinView.trailingAnchor, constant: -5).isActive = true
        pinView.centerYAnchor.constraint(equalTo: parentalLockPinView.centerYAnchor).isActive = true
        pinView.heightAnchor.constraint(equalToConstant: 40).isActive = true
        pinView.onSettingStyle = {
            UnderlineStyle(font: UIFont(name: "GothamHTF-Bold", size: 20)!, textColor: .white, errorTextColor: .red, lineColor: .clear, selectedLineColor: .red, lineWidth: 2, errorLineColor: .red)

        }
        
        pinView.onComplete = { code, pinView in

            self.pinCode = code

        }

        pinView.validator = validator(_:)
    }
    
    func parentalLockConfirmPinViewUI()
    {
        confirmPinView = VKPinCodeView()
        confirmPinView._textField.isSecureTextEntry = true

        confirmPinView.translatesAutoresizingMaskIntoConstraints = false
        parentalLockConfirmPinView.addSubview(confirmPinView)
        confirmPinView.spacing = 30

        confirmPinView.leadingAnchor.constraint(equalTo: parentalLockConfirmPinView.leadingAnchor, constant: 5).isActive = true
        confirmPinView.trailingAnchor.constraint(equalTo: parentalLockConfirmPinView.trailingAnchor, constant: -5).isActive = true
        confirmPinView.centerYAnchor.constraint(equalTo: parentalLockConfirmPinView.centerYAnchor).isActive = true
        confirmPinView.heightAnchor.constraint(equalToConstant: 40).isActive = true
        confirmPinView.onSettingStyle = {
            UnderlineStyle(font: UIFont(name: "GothamHTF-Bold", size: 20)!, textColor: .white, errorTextColor: .red, lineColor: .clear, selectedLineColor: .red, lineWidth: 2, errorLineColor: .red)
        }
        
        confirmPinView.onComplete = { code, pinView in
            if code != self.pinCode {
                pinView.isError = true
                self.showPinMismatchAlert()
            } else {
                self.isConfirmPinEntered = true
            }
        }

        confirmPinView.validator = validator(_:)
    }
    func showPinMismatchAlert() {
        let alert = UIAlertController(title: "MASTII", message: "The confirmation pin does not match entered 4 digit Pin. Please try again.", preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default) { _ in
            self.confirmPinView._textField.text = ""
            self.confirmPinView.resetCode()
        }
        alert.addAction(okAction)
        present(alert, animated: true, completion: nil)
    }

    @IBAction func restrictionsButton(_ button : UIButton) {
        let _ = stackView.subviews.compactMap{ $0 as? UIButton }.map { $0.isSelected = false }

        button.isSelected = true

        self.restriction_title = button.title(for: UIControl.State.normal) ?? ""
        self.restriction = button.title(for: UIControl.State.disabled) ?? ""
        
        for index in 0..<(self.age_group_list?.count ?? 0) {
            let item = self.age_group_list?[index]
            if item?["title"] as? String ?? "" == self.restriction_title{
                self.parentalId = item?["id"] as? String ?? ""
            }
        }
        
//
        print("restriction selected button", self.restriction_title)

        print("restriction selected button", self.restriction)
    }
    
    
    
    func createParentalLock() {
        if let user_id = Globals.loggedInUser?.id
        {
            
            HTTPRequests.createParentalLock(userId:"\(user_id)" , pin: self.pinCode, statue: "1", level:self.restriction, parental_id: self.parentalId, title: self.restriction_title) { result, message in
                
                DispatchQueue.main.async {
                    
                    if result == true
                    {
                        
                        Globals.parentalLockPIN = self.pinCode
                        Globals.isParentalLockEnabled = true
                        Globals.loggedInUser?.is_parental = 1
                        
                        UserDefaults.standard.set(self.pinCode, forKey: "ParentalLockPIN")
                        UserDefaults.standard.set(true, forKey: "isParentalLockEnabled")
                        
                        Utils.updateParentalLock(restriction_level: Int(self.restriction) ?? 0, restriction_title:  self.restriction_title, is_parental: 1)

                        self.pinCode = ""
                        self.restriction = ""
                        self.dismissMe(animated: true)
                        
                        Utils.showMessagePop(message: message ?? "PIN set successfully", type: 2)
                        
                    }
                    else {
                        Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                    }
                }
            }
        }
    }
    
    func changeParentalLock () {
        if let user_id = Globals.loggedInUser?.id
        {
            HTTPRequests.changeParentalLockWithRestrictLevel(id: self.currentPinResponse, userId: "\(user_id)", pin: self.pinCode, level: self.restriction, title:self.restriction_title, parentalId: self.parentalId, completionHandler: { result, message in
                
                DispatchQueue.main.async {
                    
                    if result == true
                    {
                        Globals.parentalLockPIN = self.pinCode
                        Globals.isParentalLockEnabled = true
                        
                        UserDefaults.standard.set(self.pinCode, forKey: "ParentalLockPIN")
                        UserDefaults.standard.set(true, forKey: "isParentalLockEnabled")
                        
                        Utils.updateParentalLock(restriction_level: Int(self.restriction) ?? 0, restriction_title:  self.restriction_title, is_parental: 1)

                        
                        self.pinCode = ""
                        self.restriction = ""
                        
                        self.dismissMe(animated: true)
                        
                        Toast.show(message: "Your Parental Lock PIN changed successfully", controller: UIApplication.topViewController()!)
                    }
                    else {
                        Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                    }
                }
            })
        }
    }
    
    @IBAction func parentalLockButtonAction(_ button: UIButton) {
        if self.pinCode.count > 0 {
            if self.restriction.count > 0 {
                if !isConfirmPinEntered {
                    Utils.showMessagePop(message: "Please confirm your pin.", type: 1)
                } else {
                    // Proceed with your existing logic
                    if Globals.loggedInUser?.login_type == "phone" {
                        Utils().showVerifyOTPViewNew(delegate: self, from: "parental")
                    } else {
                        if ((Globals.loggedInUser?.password == nil) || (Globals.loggedInUser?.password?.count == 0)) {
                            Utils().showSetPasswordView(delegate: self)
                            return
                        }
                        Utils().showVerifyPasswordView(delegate: self)
                    }
                }
            } else {
                Utils.showMessagePop(message: "Please set viewing restrictions.", type: 1)
            }
        } else {
            Utils.showMessagePop(message: "Set your pin", type: 1)
        }
    }

    
    
    private func setPin () {
        if let user_id = Globals.loggedInUser?.id
        {
            if self.pinCode.count > 0 {
                if self.restriction.count > 0 {

                    DispatchQueue.global(qos: .background).async {
                        if Globals.loggedInUser?.is_parental == 1 /*|| Globals.loggedInUser?.is_parental == 2*/ {
                            self.changeParentalLock()
                        }
                        else {
                            HTTPRequests.createParentalLock(userId:"\(user_id)" , pin: self.pinCode, statue: "1", level:self.restriction, parental_id: self.parentalId, title: self.restriction_title) { result, message in
                                
                                DispatchQueue.main.async {
                                    
                                    if result == true
                                    {
                                        Globals.parentalLockPIN = self.pinCode
                                        Globals.isParentalLockEnabled = true
                                        UserDefaults.standard.set(self.pinCode, forKey: "ParentalLockPIN")
                                        UserDefaults.standard.set(true, forKey: "isParentalLockEnabled")
                                        
                                        Utils.updateParentalLock(restriction_level: Int(self.restriction) ?? 0, restriction_title:  self.restriction_title, is_parental: 1)


                                        self.pinCode = ""
                                        self.restriction = ""
                                        self.dismissMe(animated: true)
                                        
                                        Utils.showMessagePop(message: message ?? "PIN set successfully", type: 8)
                                        
                                    }
                                    else {
                                        Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                                    }
                                }
                            }
                        }
                        
                    }
                }
                else {
                    Utils.showMessagePop(message: "Please set viewing restriction.", type: 1)
                }
            }
            else {
                Utils.showMessagePop(message: "Set your pin", type: 1)
            }
        }
    }

    
    @IBAction func backBtnAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension ParentalLockViewController: SetPasswordViewControllerDelegate {
    func setPasswordSuccessfully() {
        
    }
}

extension ParentalLockViewController: VerifyOTPViewControllerDelegate {
    func verifyOTP() {
        self.setPin()
    }
    
    func verifyOTPFailed() {
        
    }
}

extension ParentalLockViewController: VerifyPasswordViewControllerDelegate {
    
    func verifyPasswordFailed()
    {
        
    }
    
    func verifyPassword() {
        self.setPin()
    }
}
    
