//
//  MobileLoginViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 30/09/22.
//

import UIKit
import GoogleSignIn
import FBSDKLoginKit
import CountryPickerView

class MobileLoginViewController: UIViewController {
    @IBOutlet weak var mobileTextField: UITextField!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var forgotPasswordButton: UIButton!
    @IBOutlet weak var appleLoginButton: UIButton!
    @IBOutlet weak var googlrLoginButton: UIButton!
    @IBOutlet weak var facebookLoginButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var termsOfUseLbl: UILabel!
    @IBOutlet weak var countryPickerButton: UIButton!
    var isComingFromSubscription : Bool = false

    
    
    let cpvInternal = CountryPickerView()


    
    var phone = ""
    let signInConfig = GIDConfiguration.init(clientID: "1027902787393-k4kuoomra200628427k1oh6re8diejsp.apps.googleusercontent.com")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        submitButton.layer.cornerRadius = 8
        appleLoginButton.layer.cornerRadius = 8
        facebookLoginButton.layer.cornerRadius = 8
        googlrLoginButton.layer.cornerRadius = 8
        mobileTextField.layer.cornerRadius = 8
        mobileTextField.text = phone
        cpvInternal.delegate = self
        
        let color = UIColor.black
        let placeholder = mobileTextField.placeholder ?? "" //There should be a placeholder set in storyboard or elsewhere string or pass empty
        mobileTextField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [NSAttributedString.Key.foregroundColor : color])
        
        signUpClickHandling()
        
    }
    func signUpClickHandling() {
        let normalString = "By signing in, you agree to the Terms of Use and the Privacy Policy."
        let attributedText = NSMutableAttributedString(string: normalString)
        
        attributedText.addAttributes([NSAttributedString.Key.foregroundColor: UIColor.white, NSAttributedString.Key.font: UIFont(name: "Gotham HTF", size: 17)!], range: AppHelper.getRangeOfSubString(subString: "Privacy Policy.", fromString: normalString))
        
        attributedText.addAttributes([NSAttributedString.Key.foregroundColor: UIColor.white, NSAttributedString.Key.font: UIFont(name: "Gotham HTF", size: 17)!], range: AppHelper.getRangeOfSubString(subString: "Terms of Use", fromString: normalString))
        
        
        termsOfUseLbl.attributedText = attributedText
        termsOfUseLbl.isUserInteractionEnabled = true
        termsOfUseLbl.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabel(gesture:))))
        //        termsOfUsesLbl.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabel2(gesture:))))
        
    }
    @IBAction func tapLabel(gesture: UITapGestureRecognizer) {
        
        let termsRange = (termsOfUseLbl.text! as NSString).range(of: "Privacy Policy.")
        
        if gesture.didTapAttributedTextInLabel(label: termsOfUseLbl, inRange: termsRange) {
            
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "PrivacyPolicyViewController") as! PrivacyPolicyViewController
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    //    @IBAction func tapLabel2(gesture: UITapGestureRecognizer) {
    //
    //        let termsRange = (termsOfUsesLbl.text! as NSString).range(of: "Terms of Use")
    //
    //        if gesture.didTapAttributedTextInLabel(label: termsOfUsesLbl, inRange: termsRange) {
    //
    //            let vc = self.storyboard?.instantiateViewController(withIdentifier: "TermsOfUseViewController") as! TermsOfUseViewController
    //            self.navigationController?.pushViewController(vc, animated: true)
    //        }
    //    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func countryPickerAction(_ sender: UIButton) {
        if let nav = navigationController {
            cpvInternal.showCountriesList(from: nav)
        }
    }
    
    @IBAction func submitButtonAction(_ sender: UIButton) {
        
        sender.isEnabled = false
                   
        defer {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
        sender.isEnabled = true
           }
        }
        LoginRequest().hitOtpRequest(phone : phone, countryCode: self.countryPickerButton.titleLabel?.text ?? ""){ (response) in
            DispatchQueue.main.async {
                let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "OtpVerificationViewController") as? OtpVerificationViewController
                vc?.loginUserModel = response
                vc?.isCommingFromSubscription = self.isComingFromSubscription
                vc?.labelText = self.mobileTextField.text
                self.navigationController?.pushViewController(vc!, animated: true)
            }
        }
    }
    @IBAction func appleLoginButtonAction(_ sender: Any) {
        
    }
    
    func lookUp(emailId: String, name: NameDetail?, signUpType: SignUpType, alreadyLoginAction: @escaping(()->())) {

        LoginRequest().hitLookRequest(contact: emailId, type: "email") {[weak self] (status, message) in
            
            DispatchQueue.main.async {
                if status {
                    switch signUpType {
                    case .normal:
                        alreadyLoginAction()
                    case .apple, .google, .facebook:
                        alreadyLoginAction()
                    }
                }else {
                    let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SignUpViewController") as? SignUpViewController
                    vc?.email = emailId
                    vc?.name = name
                    vc?.signUpType = signUpType
                    self?.navigationController?.pushViewController(vc!, animated: true)
                }
            }
        }
    }
    
    @IBAction func googleButtonAction(_ sender: Any) {
        GIDSignIn.sharedInstance.signIn(
            withPresenting: self) { signInResult, error in
              guard let result = signInResult else {
                // Inspect error
                return
              }
              // If sign in succeeded, display the app's main content View.
               let user = result.user
               if let email = result.user.profile?.email
               {
                   let name = NameDetail(firstName: user.profile?.givenName, lastName: user.profile?.familyName)
                   self.lookUp(emailId: email, name: name, signUpType: .google, alreadyLoginAction: {
                       LoginRequest().hitSocialLoginRequest(user : user,isComingFromSubscription: self.isComingFromSubscription){ (response) in
                           guard response != nil else{return}
//                           DispatchQueue.main.async {
//                               SceneDelegate.getSceneDelegate().showDashboard()
//                           }
                       }
                   })
               }
            }

    }
    
    
    @IBAction func facebookLoginButtonAction(_ sender: Any) {
        let loginManager = LoginManager()
        
        if let _ = AccessToken.current {
            // Access token available -- user already logged in
            // Perform log out
            loginManager.logOut()
        }
        else
        {
            // Access token not available -- user already logged out
            // Perform log in
            loginManager.logIn(permissions: ["public_profile", "email"], from: self) { [weak self] (result, error) in
                
                guard error == nil else {
                    // Error occurred
                    print(error!.localizedDescription)
                    return
                }
                guard let result = result, !result.isCancelled else {
                    print("User cancelled login")
                    return
                }
                
                
                GraphRequest(graphPath: "me", parameters: ["fields":"email,name"]).start { connection, result, error in
                    if let result = result as? NSDictionary{
                        print("Fetched Result: \(result)")
                        let email = result["email"] as? String
                        let id = result["id"] as? String
                        let name = result["name"] as? String
                        
                        let gmailDetails = ["id": id, "first_name": name, "last_name": name,"gender": "","link": "", "locale":"","name": name,"email": email, "location":"","dob": ""]
                        
                        let deviceOtherDetail = Utils.getDeviceOtherDetails()
                        
                        let deviceDetails = Utils.getDeviceDetails()
                        
                        let jsonDataDOD = try! JSONSerialization.data(withJSONObject: deviceOtherDetail, options: [])
                        let decodedDOD = String(data: jsonDataDOD, encoding: .utf8)
                        
                        let jsonDataDD = try! JSONSerialization.data(withJSONObject: deviceDetails, options: [])
                        let decodedDD = String(data: jsonDataDD, encoding: .utf8)
                        
                        let jsonDataGD = try! JSONSerialization.data(withJSONObject: gmailDetails, options: [])
                        let decodedGD = String(data: jsonDataGD, encoding: .utf8)
                        
                        let dict : NSDictionary =  ["type" : "social", "provider" : "facebook", "social" : decodedGD as Any, "dod" : decodedDOD as Any, "dd" : decodedDD as Any]
                        
                    }
                }
            }
        }
    }
}

extension MobileLoginViewController: CountryPickerViewDelegate {
    func countryPickerView(_ countryPickerView: CountryPickerView, didSelectCountry country: Country) {
        // Only countryPickerInternal has it's delegate set
        let title = "Selected Country"
        let message = "Name: \(country.name) \nCode: \(country.code) \nPhone: \(country.phoneCode)"
        self.countryPickerButton.setTitle("\(country.phoneCode)", for: .normal)
    }
}
