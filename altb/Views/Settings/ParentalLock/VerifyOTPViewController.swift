//
//  VerifyOTPViewController.swift
//  altb
//
//  Created by Rajeev on 17/12/22.
//

import UIKit
import VKPinCodeView

protocol VerifyOTPViewControllerDelegate:AnyObject {
    func verifyOTP()
    func verifyOTPFailed()
}


class VerifyOTPViewController: UIViewController {
    @IBOutlet weak var parentalLockPinView : UIView!
    @IBOutlet weak var resendOTP : UIButton!
    @IBOutlet weak var countDownLabel: UILabel!
    @IBOutlet weak var registeredMobileNumberLabel: UILabel!
    
    var pinView: VKPinCodeView!
    var otp : String = ""
    var counter = 60
    var isLinkMobile : Bool = false
    weak var delegate:VerifyOTPViewControllerDelegate?
    var phoneNumber : String = ""
    var labelTextCountryCode: String = ""
    var labelText: String = ""
    var fromController: String = ""
    var isType = ""
    override func viewDidLoad() {
        super.viewDidLoad()

        //       if Globals.loggedInUser?.login_type == "phone" {
//           self.registeredMobileNumberLabel.text = Globals.loggedInUser?.contact_no
//       }else{
//           self.registeredMobileNumberLabel.text = (Globals.loggedInUser?.email ?? "")
//       }
        
        
        if isLinkMobile {
            if phoneNumber == "" {
                self.registeredMobileNumberLabel.text = Globals.loggedInUser?.contact_no
            }
            else {
                self.registeredMobileNumberLabel.text = phoneNumber
            }
        } else {
            if Globals.loggedInUser?.email == "" {
                self.registeredMobileNumberLabel.text = phoneNumber
            }
            else {
                self.registeredMobileNumberLabel.text = Globals.loggedInUser?.email ?? ""
            }
        }
        
        self.parentalLockPinViewUI()
        
        self.resendOTP.isHidden = false
        self.resendOTP.isEnabled = false

        self.countDownLabel.text = "00:\(counter)"

        Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateCounter), userInfo: nil, repeats: true)

        if self.isLinkMobile != false {
            if let phone = Globals.loggedInUser?.contact_no {
                
                DispatchQueue.global(qos: .background).async {
                    LoginRequest().hitOtpRequest(phone : phone, countryCode: ""){ (response) in
                        
                    }
                }
            }
        }
    }
    
    @objc func updateCounter() {
        if counter > 1 {
            counter -= 1
            self.countDownLabel.text = "00:\(counter)"
        }
        else {
            self.countDownLabel.text = ""
            self.countDownLabel.isHidden = true
            self.resendOTP.isEnabled = true
        }
    }
    
    @IBAction func otpVerifyButtonPressed(_ button : UIButton) {
        if otp.count == 0 {
            Utils.showAlert(message: "Please enter 4 digit OTP", completion: nil)
        }else{
            
            DispatchQueue.global(qos: .background).async {
                
                if let user_id = Globals.loggedInUser?.id {
                    
                    if self.isLinkMobile == false && self.fromController != "parental" {
                        if let phone = Globals.loggedInUser?.contact_no {
                            HTTPRequests.emailVerification(userId: "\(user_id)", email: self.phoneNumber, type: "mail_verify",otp: self.otp) { result, response in
                                
                                DispatchQueue.main.async {
                                    
                                    if result == true {
//                                        Globals.loggedInUser?.is_mail_verify = "1"
//                                        Globals.loggedInUser?.email = self.phoneNumber
                                        self.dismiss(animated: false) {
                                            let story = UIStoryboard(name: "Login", bundle: nil)
                                            if let vc = story.instantiateViewController(withIdentifier: "CreateNewPasswordViewController") as? CreateNewPasswordViewController{
                                                vc.modalPresentationStyle = .overCurrentContext
                                                vc.modalTransitionStyle = .crossDissolve
                                                vc.loginUserModel = Globals.loggedInUser
                                                vc.mailAddress = self.phoneNumber
                                                vc.isFrom = "Link Email"
                                                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                                })
                                            }
                                            
                                            //                                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ReloadProfile"), object: nil, userInfo:nil)
                                            //                                            Utils.showMessagePop(message: "Successful Linked", type: 2)
                                        }
                                    }
                                    else {
                                        
                                        Utils.showMessagePop(message: response ?? "You have entered a wrong OTP, please try again", type: 1)
                                    }
                                }
                            }
                        }
                    }
                    else if self.isLinkMobile == true && self.fromController != "parental" {
                        if let phone = Globals.loggedInUser?.contact_no {
                            HTTPRequests.linkMobileNumberVerification(userId: "\(user_id)", phone: phone, type: "phone",otp: self.otp) { result, response in
                                
                                if result == true {
                                    
                                    DispatchQueue.global(qos: .background).async {
                                        HTTPRequests.setLinkPhoneNumber(userId: "\(user_id)", phone: self.phoneNumber) { status,result  in
                                            DispatchQueue.main.async {
                                                self.dismiss(animated: false) {
                                                    Globals.loggedInUser?.contact_no = self.phoneNumber
                                                    self.updateUserData()
                                                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ReloadProfile"), object: nil, userInfo:nil)
                                                    Utils.showAlert(message: "Successful Linked", completion: nil)
                                                    print("Here the phone number verified")
                                                    
                                                }
                                            }
                                        }
                                    }
                                }
                                else {
                                    DispatchQueue.main.async {
                                        Utils.showMessagePop(message: response ?? "You have entered a wrong OTP, please try again", type: 1)
                                        print("Here the phone number incorrect")
                                    }
                                }
                                
                            }
                        }
                    }else if self.isLinkMobile == false && self.fromController == "parental"{
//                        if let phone = Globals.loggedInUser?.contact_no {
                            HTTPRequests.linkMobileNumberVerification(userId: "\(user_id)", phone: "", type: "mail_verify",otp: self.otp) { result, response in
                                
                                if result == true {
                                    DispatchQueue.main.async {
                                        self.dismiss(animated: false) {
                                            self.delegate?.verifyOTP()
                                        }
                                    }
                                }
                                else {
                                    DispatchQueue.main.async {
                                        Utils.showMessagePop(message: response ?? "You have entered a wrong OTP, please try again", type: 1)
                                    }
                                }
                            }
//                        }
                    }else if self.isLinkMobile == true && self.fromController == "parental"{
                        if let phone = Globals.loggedInUser?.contact_no {
                            HTTPRequests.linkMobileNumberVerification(userId: "\(user_id)", phone: phone, type: "phone_verify",otp: self.otp) { result, response in
                                
                                if result == true {
                                    DispatchQueue.main.async {
                                        self.dismiss(animated: false) {
                                            self.delegate?.verifyOTP()
                                        }
                                    }
                                }else {
                                    DispatchQueue.main.async {
                                        Utils.showMessagePop(message: response ?? "You have entered a wrong OTP, please try again", type: 1)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        
    }
    
    
    func updateUserData () {
        if let d = UserDefaults.standard.data(forKey: "userData") {
            do {
                if var jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
                    print(jsonObjects)
                    jsonObjects["contact_no"] = Globals.loggedInUser?.contact_no
                    let data = try JSONSerialization.data(withJSONObject: jsonObjects)
                    UserDefaults.standard.set(data, forKey: "userData")
                }
            }catch {
            }
        }

        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil, userInfo:nil)
        
        
    }
    
    @IBAction func resendOtpButtonPressed(_ button : UIButton) {
       
        counter = 60
        self.countDownLabel.text = "00:\(counter)"
        self.countDownLabel.isHidden = false
        self.resendOTP.isEnabled = false
        Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateCounter), userInfo: nil, repeats: true)
        
        DispatchQueue.global(qos: .background).async {
            
            if let user_id = Globals.loggedInUser?.id
            {
                if let phone = Globals.loggedInUser?.contact_no {
                    
                    HTTPRequests.resendOTP(c_id: "\(user_id)", contact_no: phone, type: "mobile") { result, response in
                        
                    }
                }
            }
        }
    }
    
    @IBAction func cancelButtonPressed(_ button : UIButton) {
        self.dismiss(animated: false) {
            self.delegate?.verifyOTPFailed()
        }
    }

    func parentalLockPinViewUI()
    {
        pinView = VKPinCodeView()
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

            self.otp = code
        }

        pinView.validator = validator(_:)
    }
    
    private func validator(_ code: String) -> Bool {
        self.otp += code
        return !code.trimmingCharacters(in: CharacterSet.decimalDigits.inverted).isEmpty
    }

}
