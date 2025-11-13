//
//  EmailVerifyViewController.swift
//  altb
//
//  Created by Rajeev on 28/11/22.
//

import UIKit
import VKPinCodeView

protocol EmailVerifyViewControllerDelegate:AnyObject {
    func verifyEmail()
}

class EmailVerifyViewController: UIViewController {
    @IBOutlet weak var countDownLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var resendOTP : UIButton!
    @IBOutlet weak var pinBgView : UIView!
    weak var delegate:EmailVerifyViewControllerDelegate?
    var otpPinView: VKPinCodeView!
    var otp : String = ""
    var counter = 120
    var isDeleteAccount : Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        configureView()
    }
    
    func configureView(){
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        //self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dismissView)))
        
        self.emailLabel.text = Globals.loggedInUser?.email ?? ""
        self.pinViewUI()
        self.resendOTP.isHidden = true

        self.countDownLabel.text = "OTP will expire in \(counter) seconds"

        Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateCounter), userInfo: nil, repeats: true)

    }
    
    @objc func updateCounter() {
        //example functionality
        if counter > 1 {
           // print("\(counter) seconds to the end of the world")
            counter -= 1
            self.countDownLabel.text = "OTP will expire in \(counter) seconds"
        }
        else {
            self.countDownLabel.text = ""
            self.countDownLabel.isHidden = true
            self.resendOTP.isHidden = false
        }
    }
    
    @objc func dismissView(){
        self.dismiss(animated: false, completion: nil)
    }

    
    @IBAction func cancelButtonPressed(_ button : UIButton) {
        self.dismiss(animated: false, completion: nil)
    }
    
    @IBAction func otpVerifyButtonPressed(_ button : UIButton) {
        if otp.count == 0 {
            Utils.showAlert(message: "Please enter 4 digit OTP", completion: nil)
        }
    }
    
    @IBAction func resendOtpButtonPressed(_ button : UIButton) {
        // API call
        DispatchQueue.global(qos: .background).async {
            
            if let user_id = Globals.loggedInUser?.id
            {
                if let email = Globals.loggedInUser?.email {
                    
                    HTTPRequests.resendOTP(c_id: "\(user_id)", contact_no: email, type: "email") { result, response in
                        DispatchQueue.main.async {
                            self.counter = 120
                            self.countDownLabel.text = "OTP will expire in \(self.counter) seconds"
                            self.countDownLabel.isHidden = false
                            self.resendOTP.isHidden = true
                            Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.updateCounter), userInfo: nil, repeats: true)
                        }
                    }
                }
            }
        }
        
        

    }
    
    func pinViewUI()
    {
        otpPinView = VKPinCodeView()
        otpPinView.translatesAutoresizingMaskIntoConstraints = false
        pinBgView.addSubview(otpPinView)
        otpPinView.spacing = 30
        otpPinView.leadingAnchor.constraint(equalTo: pinBgView.leadingAnchor, constant: 5).isActive = true
        otpPinView.trailingAnchor.constraint(equalTo: pinBgView.trailingAnchor, constant: -5).isActive = true
        otpPinView.centerYAnchor.constraint(equalTo: pinBgView.centerYAnchor).isActive = true
        otpPinView.heightAnchor.constraint(equalToConstant: 40).isActive = true
        otpPinView.onSettingStyle = {
            UnderlineStyle(font: UIFont(name: "GothamHTF-Bold", size: 18)!, textColor: .white, errorTextColor: .red, lineColor: .white, selectedLineColor: .red, lineWidth: 2, errorLineColor: .red)
        }
        
        otpPinView.onComplete = { code, pinView in
            
            if let user_id = Globals.loggedInUser?.id
            {
                if let email = Globals.loggedInUser?.email {
                    DispatchQueue.global(qos: .background).async {
                        HTTPRequests.emailVerification(userId: "\(user_id)", email: email, type: "mail_verify", otp: code) { result, response in
                            
                            DispatchQueue.main.async {
                                if result == true {
                                    if self.isDeleteAccount == true {
                                        self.deleteAccountRequest()
                                    }
                                    else {
                                        self.updateUserData()
                                    }
                                }
                                else {
                                    Utils.showMessagePop(message: response ?? "You have entered a wrong OTP, please try again", type: 1)
                                }
                            }
                            
                        }
                    }
                }
            }

        }

        otpPinView.validator = validator(_:)
    }
    
    func deleteAccountRequest () {
        self.dismiss(animated: false, completion: {
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "DeleteMyAccountNotification"), object: nil, userInfo:nil)
        })
    }
    
    func updateUserData () {
        Globals.loggedInUser?.is_mail_verify = "1"
        if let d = UserDefaults.standard.data(forKey: "userData") {
            do {
                if var jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
                    print(jsonObjects)
                    jsonObjects["is_mail_verify"] = "1"
                    jsonObjects["email"] = Globals.loggedInUser?.email
                    let data = try JSONSerialization.data(withJSONObject: jsonObjects)
                    UserDefaults.standard.set(data, forKey: "userData")
                }
            }catch {
            }
        }

        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil, userInfo:nil)
        
        self.dismiss(animated: false) {
            self.delegate?.verifyEmail()
            Utils.showMessagePop(message: "Done! Your Email ID Verified.", type: 2)
        }

    }
    
    private func validator(_ code: String) -> Bool {
        
        return !code.trimmingCharacters(in: CharacterSet.decimalDigits.inverted).isEmpty
    }
}
