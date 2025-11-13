//
//  SignInViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 30/09/22.
//

import UIKit
import GoogleSignIn
import AuthenticationServices
import FBSDKLoginKit
import CountryPickerView
import SVGKit
import YouboraLib
import YouboraAVPlayerAdapter

class SignInViewController: UIViewController {
    
    @IBOutlet weak var socialViewHeight: NSLayoutConstraint!
    @IBOutlet weak var SocialView: UIView!
    @IBOutlet weak var privacyPolicyButton: UIButton!
    @IBOutlet weak var termsOfUseButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var enterMobileTextField: UITextField!
    @IBOutlet weak var termsOfUsesLbl: UILabel!
    @IBOutlet weak var editIconImageView: UIImageView!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var socialStackView: UIStackView!
    @IBOutlet weak var andTheTermsOf: UILabel!
    @IBOutlet weak var appleLoginButton: UIButton!
    @IBOutlet weak var googleLoginButton: UIButton!
    @IBOutlet weak var facebookLoginButton: UIButton!
    @IBOutlet weak var countryPickerWidth: NSLayoutConstraint!
    @IBOutlet weak var countryPickerBGView: UIView!
    @IBOutlet weak var countryPickerButton: UIButton!
    
    @IBOutlet weak var termsOfUserTextView: UITextView!
    @IBOutlet weak var otherOptionLabel: UILabel!
    @IBOutlet weak var emailView: UIView!
    @IBOutlet weak var headerLogo: UIImageView!
    @IBOutlet weak var headerLabel: UILabel!
    
    
    @IBOutlet weak var orLabel: UILabel!
    
    
    @IBOutlet weak var orLeftLabel: UILabel!
    
    @IBOutlet weak var orRightLabel: UILabel!
    var isComingFromSubscription : Bool = false
    
    
    
    
    let cpvInternal = CountryPickerView()
    
    
    let signInConfig = GIDConfiguration.init(clientID: "1027902787393-k4kuoomra200628427k1oh6re8diejsp.apps.googleusercontent.com")
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "SignIn")
//        termsOfUserTextView.delegate = self
        self.socialViewHeight.constant = 150
        privacyPolicyButton.isHidden = false
        termsOfUseButton.isHidden = false
        andTheTermsOf.isHidden = false
        otherOptionLabel.isHidden = false
        termsOfUsesLbl.isHidden = false
//        termsOfUserTextView.isHidden = true
        
//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
//        termsOfUsesLbl.addGestureRecognizer(tapGesture)
//        termsOfUsesLbl.isUserInteractionEnabled = true
        
        if let config = Globals.appConfig?.Form.first?.signin{
            self.headerLabel.text = config.title
            if config.mobile_login.is_allow == 1{
                self.editIconImageView.af_setImage(withURL: URL(string: config.mobile_login.ios ?? "")!)
                self.enterMobileTextField.placeholder = (config.mobile_login.placeholder ?? "Please Enter Valid Email or Number")
            }
        }
        if Network.reachability?.status == .unreachable {
            print("Hello")
        }else{
//            let htmlString = Globals.appConfig?.Form.first?.signin.term_conditon.text
//            // termsOfUserTextView.text = htmlString
//            // Convert the HTML string to an attributed string
//            if let attributedString = try? NSAttributedString(
//                data: htmlString!.data(using: .utf8)!,
//                options: [.documentType: NSAttributedString.DocumentType.html],
//                documentAttributes: nil
//            )
//            {
//                termsOfUsesLbl.attributedText = attributedString
//                print(termsOfUsesLbl.attributedText)
//            }
//            termsOfUsesLbl.font = termsOfUsesLbl.font!.withSize(16)
//            termsOfUsesLbl.textAlignment = .center
//
//            let attributedString = NSMutableAttributedString(string: termsOfUsesLbl.text!,attributes: [
//                NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue
//            ])
//            attributedString.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 0, length: 32))
//            attributedString.addAttribute(NSAttributedString.Key.underlineColor, value: UIColor.clear, range: NSRange(location: 0, length: 32))
//            attributedString.addAttribute(.foregroundColor, value: UIColor.systemGray2, range: NSRange(location: 0, length: 32))
//            attributedString.addAttribute(.foregroundColor, value: UIColor.white, range: NSRange(location: 32, length: 12))
//            attributedString.addAttribute(.foregroundColor, value: UIColor.systemGray2, range: NSRange(location: 45, length: 8))
//            attributedString.addAttribute(.foregroundColor, value: UIColor.white, range: NSRange(location: 54, length: 14))
//            attributedString.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 54, length: 14))
//            attributedString.addAttribute(NSAttributedString.Key.underlineColor, value: UIColor.white, range: NSRange(location: 54, length: 14))
//            attributedString.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 44, length: 10))
//            attributedString.addAttribute(NSAttributedString.Key.underlineColor, value: UIColor.clear, range: NSRange(location: 44, length: 10))
//            attributedString.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 32, length: 11))
//            attributedString.addAttribute(NSAttributedString.Key.underlineColor, value: UIColor.white, range: NSRange(location: 32, length: 12))
//            //attributedString.addAttributes([.link: "https://www.altbalaji.com/privacy-policy"], range: NSRange(location: 54, length: 14))
//            //attributedString.addAttributes([.link: "https://www.altbalaji.com/termsofUs"], range: NSRange(location: 32, length: 12))
//            termsOfUsesLbl.attributedText = attributedString
//
            if let config = Globals.appConfigMessages?.messages{
                otherOptionLabel.text = config.first?.messageSignInWithSocialAccount
            }
            if let config = Globals.appConfigPopups?.PopupList.first?.parentalEmailVerify {
                //self.submitButton.text = config.text
                if config.submit_btn?.is_allow == 1{
                    submitButton.setTitle(config.submit_btn?.text, for: .normal)
                }
            }
            
            if let config = Globals.appConfig?.Form.first?.signin{
                if let urlString = config.logo.ios, let svg = URL(string: urlString), config.logo.is_allow == 1 {
                    do {
//                        let data = try Data(contentsOf: svg)
//                        let receivedImage: SVGKImage = SVGKImage(data: data)
                        
//                        headerLogo.setImageWithURLAlamofire(urlString, placeholderImageName: "")
                    } catch {
                        print("Error loading SVG data: \(error.localizedDescription)")
                        // Handle the error, e.g., set a default image or log the issue
                    }
                }
            }
            if let config = Globals.appConfig?.Form.first?.signin{
                if config.social_login.device_allow.ios == 1{
                    self.socialViewHeight.constant = 150
                    if let config = Globals.appConfig?.Form.first?.signin{
                        let googleLogImage = UIImage(data: try! Data(contentsOf: URL(string: config.social_login.social[0]?.ios ?? "")!))
                       
                        
                        if config.social_login.is_allow == 1{
                            if config.social_login.device_allow.ios == 1{
                                googleLoginButton.setImage(googleLogImage, for: .normal)
                                googleLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                            }else{
                                googleLoginButton.isHidden = true
                            }
                        }
                         else if (config.social_login.social[0]?.is_allow != 1){
                            self.googleLoginButton.isHidden = true
                        }
                    }
                    if let config = Globals.appConfig?.Form.first?.signin{
                        let facebookLogImage = UIImage(data: try! Data(contentsOf: URL(string: config.social_login.social[1]?.ios ?? "")!))
                        
                        if config.social_login.is_allow == 1{
                            if config.social_login.device_allow.ios == 1{
                                
                                
                                facebookLoginButton.setImage(facebookLogImage, for: .normal)
                                facebookLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                            }else{
                                facebookLoginButton.isHidden = true
                            }
                    }
                        else if (config.social_login.social[1]?.is_allow != 1){
                            self.facebookLoginButton.isHidden = true
                        }
                    }
                    if let config = Globals.appConfig?.Form.first?.signin{
                        
                        
                        if let appleLogImage = UIImage(contentsOfFile: config.social_login.social[2]?.ios ?? ""){
                        
                            if config.social_login.is_allow == 1{
                                if config.social_login.device_allow.ios == 1{
                                    
                                    
                                    appleLoginButton.setImage(appleLogImage, for: .normal)
                                    appleLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                                }
                            }else{
                                appleLoginButton.isHidden = true
                            }
                        } else if (config.social_login.social[2]?.is_allow != 1){
                            self.appleLoginButton.isHidden = true
                        }
                    }
                    
                }else{
                    self.socialStackView.isHidden = true
                    self.socialViewHeight.constant = 0
                    self.SocialView.isHidden = true
                    self.otherOptionLabel.isHidden = true
                    self.orLabel.isHidden = true
                    self.orLeftLabel.isHidden = true
                    self.orRightLabel.isHidden = true
                }
            }
        }
        emailView.layer.cornerRadius = 5
        submitButton.layer.cornerRadius = 8
        emailView.layer.cornerRadius = 8
        emailView.layer.borderWidth = 1.0
        emailView.layer.borderColor = UIColor.white.cgColor
        
        appleLoginButton.layer.cornerRadius = 8
        facebookLoginButton.layer.cornerRadius = 8
        googleLoginButton.layer.cornerRadius = 8
        cpvInternal.delegate = self
        enterMobileTextField.delegate = self

        self.countryPickerWidth.constant = 0
        countryPickerBGView.isHidden = true
        
        self.navigationController?.navigationBar.isHidden = true
        
        let color = UIColor.white
        let placeholder = enterMobileTextField.placeholder ?? "" //There should be a placeholder set in storyboard or elsewhere string or pass empty
        enterMobileTextField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [NSAttributedString.Key.foregroundColor : color])
       // signUpClickHandling()
        
        let iconTap = UITapGestureRecognizer(target: self, action: #selector(startEditing(_:)))
        editIconImageView.addGestureRecognizer(iconTap)
    }
    
    @objc func startEditing(_ gesture: UITapGestureRecognizer){
        enterMobileTextField.becomeFirstResponder()
    }
    
//    @objc func handleTap(_ gesture: UITapGestureRecognizer) {
//        guard let text = termsOfUsesLbl.text else { return }
//        let termsAndCondition = (text as NSString).range(of: "Terms of Use")
//        let prohibitedItem = (text as NSString).range(of: "Privacy Policy")
//        print(termsAndCondition)
//        print(prohibitedItem)
//        if gesture.didTapAttributedTextInLabel(label: termsOfUsesLbl, inRange: termsAndCondition) {
//            let storyboard = UIStoryboard(name: "Login", bundle: nil)
//            let vc = storyboard.instantiateViewController(withIdentifier: "TermsOfUseViewController") as! TermsOfUseViewController
//            self.navigationController?.pushViewController(vc, animated: true)
//        }else if gesture.didTapAttributedTextInLabel(label: termsOfUsesLbl, inRange: prohibitedItem){
//            let storyboard = UIStoryboard(name: "Login", bundle: nil)
//            let vc = storyboard.instantiateViewController(withIdentifier: "PrivacyPolicyViewController") as! PrivacyPolicyViewController
//            self.navigationController?.pushViewController(vc, animated: true)
//        }
//
//    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.submitButton.isUserInteractionEnabled = true
        getAppRegionConfigs()

    }
    @IBAction func countryPickerAction(_ sender: Any) {
//        if let nav = navigationController {
//            cpvInternal.showCountriesList(from: nav)
//        }
    }
    
//    @IBAction func submitButtonAction(_ sender: UIButton) {
//        self.submitButton.isUserInteractionEnabled = false
//
//        if Globals.globalSettings.is_mobile_login == 1, let email = enterMobileTextField.text {
//            let expectedLength = (self.countryPickerButton.titleLabel?.text == "+91") ?
//                Globals.globalSettings.india_mobile_length :
//                Globals.globalSettings.ROW_mobile_length
//
//            if email.count != expectedLength {
//                Utils.showAlert(message: "Please Enter Valid Mobile Number", completion: nil)
//                self.submitButton.isUserInteractionEnabled = true
//            } else {
//                normalLogin()
//            }
//        } else {
//            normalLogin()
//        }
//    }
    @IBAction func submitButtonAction(_ sender: UIButton) {
        
        sender.isEnabled = false
                   
        defer {
           DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
           sender.isEnabled = true
           }
        }
        
        
        self.submitButton.isUserInteractionEnabled = false

        if let mobileText = enterMobileTextField.text, enterMobileTextField.text!.isNumeric {
            // Match country code with Globals.appCountries
            if let selectedCountryCode = self.countryPickerButton.titleLabel?.text,
               let selectedCountry = Globals.appCountries.first(where: { $0.dial_code == selectedCountryCode }) {

                let expectedLength = selectedCountry.mobile_length

                if mobileText.count > expectedLength {
                    Utils.showAlert(message: "Please Enter a Valid Mobile Number for \(selectedCountry.name)", completion: nil)
                    self.submitButton.isUserInteractionEnabled = true
                } else {
                    let smsMaxHourLimit = selectedCountry.sms_max_hour_limit
                    
                    // Retrieve the stored value from UserDefaults
                    var storedSmsMaxHourLimit = UserDefaults.standard.integer(forKey: "smsMaxHourLimit")
                    
                    if storedSmsMaxHourLimit == smsMaxHourLimit {
                        // Check if stored timestamp is within the hour limit
                        if let storedTimestamp = UserDefaults.standard.object(forKey: "smsMaxHourLimitTimestamp") as? Date {
                            let currentTime = Date()
                            let timeDifference = currentTime.timeIntervalSince(storedTimestamp)
                            
                            if timeDifference < TimeInterval(smsMaxHourLimit * 3600) {
                                // Show alert and do not call normalLogin
                                Utils.showAlert(message: "You have reached the maximum number of OTPs sent per hour. Please wait for \(smsMaxHourLimit) hours.", completion: nil)
                                return
                            } else {
                                // Remove stored timestamp and value if the time limit has passed
                                UserDefaults.standard.removeObject(forKey: "smsMaxHourLimitTimestamp")
                                UserDefaults.standard.removeObject(forKey: "smsMaxHourLimit")
                                normalLogin()
                            }
                        }
                    } else {
                        // Increment the stored value and update UserDefaults
                        storedSmsMaxHourLimit += 1
//                        Utils.showMessagePop(message: "You’ve reached the maximum limit for sending OTPs. Please try again later.", type: 1)
//                        self.submitButton.isUserInteractionEnabled = true
                    }

                    // Update the timestamp in UserDefaults
                    UserDefaults.standard.set(Date(), forKey: "smsMaxHourLimitTimestamp")

                    // Update the stored value
                    UserDefaults.standard.set(storedSmsMaxHourLimit, forKey: "smsMaxHourLimit")

                    // Call normalLogin
                    normalLogin()
                }
            }
        } else {
            normalLogin()
        }
    }



    func normalLogin() {
        if enterMobileTextField.text!.isNumeric {
            self.lookUp(emailId: enterMobileTextField.text ?? "", name: nil, signUpType: .normal, type: "phone") {
                DispatchQueue.main.async {
                    LoginRequest().hitOtpRequest(phone : self.enterMobileTextField.text ?? "", countryCode: self.countryPickerButton.titleLabel?.text ?? ""){ (response) in
                        DispatchQueue.main.async {
                            let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "OtpVerificationViewController") as? OtpVerificationViewController
                            vc?.loginUserModel = response
                            vc?.countryCode = self.countryPickerButton.titleLabel?.text ?? ""
                            vc?.labelText = self.enterMobileTextField.text
                            if let navigationController = self.navigationController {
                                navigationController.pushViewController(vc!, animated: true)
                            } else {
                                // If not embedded in a UINavigationController, present modally
                                vc?.modalPresentationStyle = .fullScreen
                                self.present(vc!, animated: true, completion: nil)
                            }
                        }
                    }
                    self.submitButton.isUserInteractionEnabled = true
                }
            }
        }else {
            if !AppHelper.isValidEmail(email: enterMobileTextField.text ?? "") {
                Utils.showAlert(message: "Please Enter Valid Email ID", completion: nil)
                self.submitButton.isUserInteractionEnabled = true

            }else {
                guard let email = enterMobileTextField.text else {
                    self.submitButton.isUserInteractionEnabled = true
                    return
                }
                self.lookUp(emailId: email, name: nil, signUpType: .normal, type: "email") {
                    DispatchQueue.main.async {
                        let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "EmailLoginViewController") as? EmailLoginViewController
                        vc?.isAlreadyRegistered = true
                        vc?.email = email
                        vc?.isfromConroller = "Signin"
                        if let navigationController = self.navigationController {
                            navigationController.pushViewController(vc!, animated: true)
                        } else {
                            // If not embedded in a UINavigationController, present modally
                            vc?.modalPresentationStyle = .fullScreen
                            self.present(vc!, animated: true, completion: nil)
                        }

                    }
                }
            }
        }
    }

    @IBAction func privacyPolicyButtonAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PrivacyPolicyViewController") as! PrivacyPolicyViewController
        if let navigationController = self.navigationController {
            navigationController.pushViewController(vc, animated: true)
        } else {
            // If not embedded in a UINavigationController, present modally
            vc.modalPresentationStyle = .fullScreen
            self.present(vc, animated: true, completion: nil)
        }
//        guard let url = URL(string: "https://www.altbalaji.com/privacy-policy") else { return }
//        UIApplication.shared.open(url)
    }
    
    @IBAction func termsOfUseButtonAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "TermsOfUseViewController") as! TermsOfUseViewController
        if let navigationController = self.navigationController {
            navigationController.pushViewController(vc, animated: true)
        } else {
            // If not embedded in a UINavigationController, present modally
            vc.modalPresentationStyle = .fullScreen
            self.present(vc, animated: true, completion: nil)
        }
//        guard let url = URL(string: "https://www.altbalaji.com/termsofUse") else { return }
//        UIApplication.shared.open(url)
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
//        if (navigationController != nil) {
//            if (self.tabBarController as? CustomTabBarController)?.selectHome() == nil {
////                self.dismissMe(animated: true)
//                navigationController?.popViewController(animated: true)
//            }
//            else {
//                (self.tabBarController as? CustomTabBarController)!.selectHome()
//            }
//        }
//        else{
            self.dismissMe(animated: true)
//        }
    }
    @IBAction func appleLoginButton(_ sender: Any) {
        Globals.loadTime = Date().currentTimeMillis()
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    @IBAction func fbLoginButtonAction(_ sender: Any) {
        Globals.loadTime = Date().currentTimeMillis()
        facebookLogin()
    }
    
    @IBAction func googleButtonAction(_ sender: Any) {
        Globals.loadTime = Date().currentTimeMillis()
        googleLogin()
    }
    
    
    func getAppRegionConfigs() {
        
        DispatchQueue.global().async {
            
            if let url = URL(string: ServerEndPoints.COUNTRY_CONFIGURATION_JSON) {
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let config = try JSONDecoder().decode(ModelRegion.self, from: data) as? ModelRegion
                        
                        print("get countries and states JSONDecoder - \(String(describing: config))")
                        if let state = config?.state
                        {
                            Globals.appStates = state
                        }
                        if let countries = config?.country
                        {
                            Globals.appCountries = countries
                        }
                        if let global_setting = config?.global_setting
                        {
                            Globals.globalSettings = global_setting
                        }

                    }
                    catch {
                        print("get countries and states JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in get countries and states - \( error)")
                }
            }
        }
        
    }

    
}

extension SignInViewController : UITextFieldDelegate
{
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        self.view.endEditing(false)
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == self.enterMobileTextField{
            let string = self.enterMobileTextField.text
            if ((string?.isValidEmail) != nil){
                if let config = Globals.appConfig?.Form.first?.signin{
                    
                }
            }else if ((string?.isValidPhone) != nil){
                
            }
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

extension SignInViewController: ASAuthorizationControllerDelegate {

     // ASAuthorizationControllerDelegate function for authorization failed

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {

        print(error.localizedDescription)

    }

       // ASAuthorizationControllerDelegate function for successful authorization

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {

        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
                      
            if let credentails = KeychainHelper.saveAppleCredential(appleIDCredential, key: appleIDCredential.user) {
                lookUp(emailId: credentails.email, name: credentails.name, signUpType: .apple, type: "", alreadyLoginAction: {[weak self] in
                    self?.appleLogin(userId: appleIDCredential.user, email: credentails.email)
                })
            }
            else {
                Utils.showAlert(message: "Unable to fetch account detail.\nPlease go to iPhone Settings > Apple ID > Password & Security > App Using Apple ID > MASTII App. Then click on Stop Using Apple ID. Then retry Apple Login.", completion: nil)
            }
//            LoginRequest().hitAppleLoginRequest(userId : appleId){ (response) in
//                guard let resp = response else{return}
//                let userData = NSKeyedArchiver.archivedData(withRootObject: resp)
//                UserDefaults.standard.set(userData, forKey: "userData")
//                UserDefaults.standard.set(true, forKey: "isAgeGroup18")
//
//                DispatchQueue.main.async {
//                    SceneDelegate.getSceneDelegate().showDashboard()
//                }
//            }
            //Write your code

        }
//        else if let passwordCredential = authorization.credential as? ASPasswordCredential {
//            let appleUsername = passwordCredential.user
//            let applePassword = passwordCredential.password
//        }

    }

}
extension SignInViewController: ASAuthorizationControllerPresentationContextProviding {

    //For present window

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {

        return self.view.window!

    }

}
extension SignInViewController: CountryPickerViewDelegate {
    func countryPickerView(_ countryPickerView: CountryPickerView, didSelectCountry country: Country) {
        // Only countryPickerInternal has it's delegate set
        let title = "Selected Country"
        let message = "Name: \(country.name) \nCode: \(country.code) \nPhone: \(country.phoneCode)"
        self.countryPickerButton.setTitle("\(country.phoneCode)", for: .normal)
    }
}

extension SignInViewController : UITextViewDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01, execute: {

            let isEmailLogin = Globals.globalSettings.is_email_login
            let isMobileLogin = Globals.globalSettings.is_mobile_login

            if isEmailLogin == 1 && !textField.text!.isNumeric {
                // Condition 1: is_email_login is 1 and text field is numeric (email text entry)
                self.countryPickerWidth.constant = 0
                self.countryPickerBGView.isHidden = true
                self.countryPickerButton.isHidden = true
            } else if isMobileLogin == 1 && textField.text!.isNumeric {
                // Condition 2: is_mobile_login is 1 and text field is numeric (mobile text entry)
                self.countryPickerWidth.constant = 72
                self.countryPickerBGView.isHidden = false
                self.countryPickerButton.isHidden = false
            } else {
                // Default condition
                self.countryPickerWidth.constant = 0
                self.countryPickerBGView.isHidden = true
                self.countryPickerButton.isHidden = true
            }

        })


        if let char = string.cString(using: String.Encoding.utf8) {
            let isBackSpace = strcmp(char, "\\b")
            if isBackSpace == -92 {
                print("Backspace was pressed")
            } else {
                if Globals.globalSettings.is_mobile_login == 1, textField.text!.isNumeric {
                    if self.countryPickerButton.titleLabel?.text == "+91" {
                        // Set length as per india_mobile_length under global_setting
                        return textField.text?.count ?? 0 < Globals.globalSettings.india_mobile_length
                    } else {
                        // Set length as ROW_mobile_length under global_setting
                        return textField.text?.count ?? 0 < Globals.globalSettings.ROW_mobile_length
                    }
                }

            }
        }
        return true
    }


    func showDefaultIconOfUser(path : String, name: String, vc: EmailLoginViewController) {
        
        
        DispatchQueue.global().async {
        Download().getImage(path: path) { data in
            
            if let d = data {
                
                DispatchQueue.main.async {
                    if let image = UIImage(data: d) {
                        if name == "Google"{
                            vc.googleLoginButton.setImage(image, for: .normal)
                        }else if name == "Facebook"{
                            vc.facebookLoginButton.setImage(image, for: .normal)
                        }else if name == "Apple"{
                            vc.appleLoginButton.setImage(image, for: .normal)
                        }
                    }
                    else {
                        print("NO image")
                    }
                }
            }
            else {
                print("NO data")
            }
        }
        }
    }
    
}


extension SignInViewController {
//    func facebookLogin() {
//        let loginManager = LoginManager()
//        if let _ = AccessToken.current {
//            loginManager.logOut()
//        }else {
//            loginManager.logIn(permissions: ["public_profile", "email"], from: self) { [weak self] (result, error) in
//                guard self != nil else {return}
//                guard error == nil else {
//                    // Error occurred
//                    print(error!.localizedDescription)
//                    return
//                }
//                guard let result = result, !result.isCancelled else {
//                    print("User cancelled login")
//                    return
//                }
//                GraphRequest(graphPath: "me", parameters: ["fields":"email,name"]).start { connection, result, error in
//                    if let result = result as? NSDictionary,
//                       let email = result["email"] as? String {
//                        print("Fetched Result: \(result)")
//
//                        let name = NameDetail(firstName: result["name"] as? String)
//                        self?.lookUp(emailId: email, name: name, signUpType: .facebook, type: "", alreadyLoginAction: {
//                            LoginRequest().hitFacebookLoginRequest(userData : result){ (response) in
//                                guard let resp = response else{return}
//                                let dimensions = ["signin-type" : "Social"]
//                                let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
//                                let values = ["loadtimes" : NSNumber(value: loadtime)]
////                                GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
////                                let userData = NSKeyedArchiver.archivedData(withRootObject: resp)
////                                UserDefaults.standard.set(userData, forKey: "userData")
////                                Globals.loggedInUser = response
////                                UserDefaults.standard.set(true, forKey: "isAgeGroup18")
//
////                                DispatchQueue.main.async {
////                                    SceneDelegate.getSceneDelegate().showDashboard()
////                                }
//                            }
//                        })
//                    }
//                }
//            }
//        }
//    }
    func facebookLogin() {
        let loginManager = LoginManager()
        
        // Perform login action without immediately logging out
        loginManager.logIn(permissions: ["public_profile", "email"], from: self) { [weak self] (result, error) in
            guard let self = self else { return }
            
            // Check for errors
            if let error = error {
                print("Error during Facebook login: \(error.localizedDescription)")
                return
            }
            
            // Handle canceled login
            guard let result = result, !result.isCancelled else {
                print("User cancelled login")
                return
            }
            
            // Token should now be available; proceed with GraphRequest
//            GraphRequest(graphPath: "me", parameters: ["fields": "email,name"]).start { connection, result, error in
//                if let error = error {
//                    print("GraphRequest error: \(error.localizedDescription)")
//                    return
//                }
//
//                // Handle the result of the GraphRequest
//                if let result = result as? NSDictionary,
//                   let email = result["id"] as? String,
//                   let nameString = result["name"] as? String {
//                    print("Fetched Result: \(result)")
//
//                    // Create name details and proceed with lookUp
//                    let name = NameDetail(firstName: nameString)
//                    self.lookUp(emailId: email, name: name, signUpType: .facebook, type: "", alreadyLoginAction: {
//                        LoginRequest().hitFacebookLoginRequest(userData: result) { response in
//                            guard let resp = response else { return }
//
//                            // Process response, e.g., save to user defaults or log in
//                            let dimensions = ["signin-type": "Social"]
//                            let loadTime = Date().currentTimeMillis() - (Globals.loadTime ?? 0)
//                            let values = ["loadtimes": NSNumber(value: loadTime)]
//
//                            // Save or handle login response as needed
//                            DispatchQueue.main.async {
//                                SceneDelegate.getSceneDelegate().showDashboard()
//                            }
//                        }
//                    })
//                }
//            }
            GraphRequest(graphPath: "me", parameters: ["fields": "email,name,id"]).start { connection, result, error in
                if let error = error {
                    print("GraphRequest error: \(error.localizedDescription)")
                    return
                }
                
                if let result = result as? NSDictionary {
                    if let email = result["email"] as? String {
                        // Proceed with email-based login
                        print("Email: \(email)")
                        let name = NameDetail(firstName: result["name"] as? String)
                        self.enterMobileTextField.text = email
                        self.lookUp(emailId: email, name: name, signUpType: .facebook, type: "", alreadyLoginAction: {
                            // Your login logic here
                            
                            LoginRequest().hitFacebookLoginRequest(userData: result, isComingFromSubscription: self.isComingFromSubscription) { response in
                                guard let resp = response else { return }
                                Globals.loggedInUser = response
                                
                            }
                            print(" Your login logic here")
                        })
                    }
                    
                    
//                    else if let facebookId = result["id"] as? String {
//                        // If email is not available, use Facebook ID
//                        print("Facebook ID: \(facebookId)")
//                        let name = NameDetail(firstName: result["name"] as? String)
//                        self.lookUp(emailId: facebookId, name: name, signUpType: .facebook, type: "", alreadyLoginAction: {
//                            // Your login logic here
//                        })
//                    }
                    
                    
                    else if let facebookId = result["id"] as? String {
                        // If email is not available, use Facebook ID
                        print("Facebook ID: \(facebookId)")
                        let name = NameDetail(firstName: result["name"] as? String)
                        
                        // Create an alert controller to ask for the email
                        let alertController = UIAlertController(title: "Enter Email", message: "Please enter your email address to continue", preferredStyle: .alert)
                        // Add a text field to the alert
                        alertController.addTextField { textField in
                            textField.placeholder = "Email"
                            textField.keyboardType = .emailAddress
                            textField.autocapitalizationType = .none
                        }
                        // Add "Continue" action
                        let continueAction = UIAlertAction(title: "Continue", style: .default) { _ in
                            // Get the entered email
                            if let email = alertController.textFields?.first?.text, !email.isEmpty {
                                // Call lookUp with the entered email and Facebook ID
                                self.lookUp(emailId: email, name: name, signUpType: .facebook, type: "", alreadyLoginAction: {
                                    // Your login logic here
                                })
                            } else {
                                // Handle case where email is not entered
                                print("Email is required")
                            }
                        }
                        
                        // Add "Cancel" action
                        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
                        
                        alertController.addAction(continueAction)
                        alertController.addAction(cancelAction)
                        
                        // Present the alert
                        self.present(alertController, animated: true, completion: nil)
                    }

                    else {
                        print("No email or ID available.")
                    }
                }
            }

        }
    }

    
    func googleLogin() {
        GIDSignIn.sharedInstance.configuration = signInConfig

        GIDSignIn.sharedInstance.signIn(
            withPresenting: self) { signInResult, error in
              guard let result = signInResult else {
                // Inspect error
                return
              }
              // If sign in succeeded, display the app's main content View.
               let user = result.user
                print(result.user.profile?.imageURL(withDimension: 120))
                
               if let email = result.user.profile?.email
               {
                   let name = NameDetail(firstName: user.profile?.givenName,  lastName: user.profile?.familyName)
                   print(name)
                   self.lookUp(emailId: email, name: name,  signUpType: .google, type: "", alreadyLoginAction: {
                       LoginRequest().hitSocialLoginRequest(user : user,isComingFromSubscription: self.isComingFromSubscription){ (response) in
                           guard response != nil else{return}
                           Globals.loggedInUser = response
                           let dimensions = ["signin-type" : "Social"]
                           let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                           let values = ["loadtimes" : NSNumber(value: loadtime)]
//                           GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                           //Globals.loggedInUser?.image = result.user.profile?.imageURL(withDimension: 120)?.absoluteString ?? ""

                           //print(Globals.loggedInUser?.image)
                           
                           var login_type = ""
                           if Globals.isloggedIn {
                               if Globals.isSubscribe {
                                   login_type = "Subscribed"
                               }
                               else {
                                   login_type = "Registered"
                               }
                           } else {
                               login_type = "Anonymous"
                           }
                           let currentDate = Date()
                           let dateFormatter = DateFormatter()
                           dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
                           let formattedDate = dateFormatter.string(from: currentDate)

                           let logInAttributes: [String: Any] = [
                               "login_type": login_type,
                               "date": formattedDate, // Replace with the actual date in ISO TZ format
                               "os_version": UIDevice.current.systemVersion
                           ]
               //            AnalyticsHandler.trackMoEngageEvent(eventName: "LogIn_Status", attributes: logInAttributes)

                           
                           DispatchQueue.main.async {
                               SceneDelegate.getSceneDelegate().showDashboard()
                           }
                       }
                   })
               }
            }

    }
    
    func appleLogin(userId: String, email: String) {
        LoginRequest().hitAppleLoginRequest(userId: userId, email: email, isComingFromSubscription: isComingFromSubscription, completion: { (response) in
            guard response != nil else{return}
            print("userId",userId)
            print("email",email)
            print("response",response)
                
                let dimensions = ["signin-type" : "Social"]
                let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                let values = ["loadtimes" : NSNumber(value: loadtime)]
                Globals.loggedInUser = response
//                GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                //Globals.loggedInUser?.image = result.user.profile?.imageURL(withDimension: 120)?.absoluteString ?? ""
                
                //print(Globals.loggedInUser?.image)
                
                var login_type = ""
                if Globals.isloggedIn {
                    if Globals.isSubscribe {
                        login_type = "Subscribed"
                    }
                    else {
                        login_type = "Registered"
                    }
                } else {
                    login_type = "Anonymous"
                }
                let currentDate = Date()
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
                let formattedDate = dateFormatter.string(from: currentDate)
                
                let logInAttributes: [String: Any] = [
                    "login_type": login_type,
                    "date": formattedDate, // Replace with the actual date in ISO TZ format
                    "os_version": UIDevice.current.systemVersion
                ]
           //     AnalyticsHandler.trackMoEngageEvent(eventName: "LogIn_Status", attributes: logInAttributes)
//            let delayInSeconds = 2.0
//            DispatchQueue.main.asyncAfter(deadline: .now() + delayInSeconds) {
//
//
//                DispatchQueue.main.async {
//                    SceneDelegate.getSceneDelegate().showDashboard()
//                }
//            }
        })
    }
    
    func lookUp(emailId: String, name: NameDetail?, signUpType: SignUpType, type: String, alreadyLoginAction: @escaping(()->())) {

        LoginRequest().hitLookRequest(contact: emailId, type: type) {[weak self] (status, message) in
            print(status)
            DispatchQueue.main.async {
                if status {
                    switch signUpType {
                    case .normal:
                        alreadyLoginAction()
                    case .apple, .google, .facebook:
                        alreadyLoginAction()
                    }
                }else {
//                    if signUpType == .google{
//                        GIDSignIn.sharedInstance.signIn(
//                            withPresenting: self!) { signInResult, error in
//                                guard let result = signInResult else {
//                                    return
//                                }
//                                let user = result.user
//                                LoginRequest().hitSocialLoginRequest(user : user){ (response) in
//                                    guard response != nil else{return}
//                                    Globals.loggedInUser = response
//                                    let dimensions = ["signin-type" : "Social"]
//                                    let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
//                                    let values = ["loadtimes" : NSNumber(value: loadtime)]
//                                    var login_type = ""
//                                    if Globals.isloggedIn {
//                                        if Globals.isSubscribe {
//                                            login_type = "Subscribed"
//                                        }
//                                        else {
//                                            login_type = "Registered"
//                                        }
//                                    } else {
//                                        login_type = "Anonymous"
//                                    }
//                                    let currentDate = Date()
//                                    let dateFormatter = DateFormatter()
//                                    dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
//                                    let formattedDate = dateFormatter.string(from: currentDate)
//
//                                    let logInAttributes: [String: Any] = [
//                                        "login_type": login_type,
//                                        "date": formattedDate,
//                                        "os_version": UIDevice.current.systemVersion
//                                    ]
//                                    DispatchQueue.main.async {
//                                        SceneDelegate.getSceneDelegate().showDashboard()
//                                    }
//                                }
//                            }
//                    }
                    
                    
                    //MARK:
                    
//                    if signUpType == .google {
//                        GIDSignIn.sharedInstance.restorePreviousSignIn { user, error in
//                            if let error = error {
//                                // Handle the error or show the sign-in popup as a fallback if required
//                                print("Silent sign-in failed: \(error.localizedDescription)")
//                                return
//                            }
//
//                            guard let user = user else {
//                                // Handle the case where the user is not available
//                                print("User not found")
//                                return
//                            }
//
//                            // User is successfully restored. Proceed with the login request.
//                            LoginRequest().hitSocialLoginRequest(user: user,isComingFromSubscription: self?.isComingFromSubscription ?? false) { response in
//                                guard response != nil else { return }
//                                Globals.loggedInUser = response
//
//                                let dimensions = ["signin-type": "Social"]
//                                let loadtime = Date().currentTimeMillis() - (Globals.loadTime ?? 0)
//                                let values = ["loadtimes": NSNumber(value: loadtime)]
//
//                                var login_type = ""
//                                if Globals.isloggedIn {
//                                    login_type = Globals.isSubscribe ? "Subscribed" : "Registered"
//                                } else {
//                                    login_type = "Anonymous"
//                                }
//
//                                let currentDate = Date()
//                                let dateFormatter = DateFormatter()
//                                dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
//                                let formattedDate = dateFormatter.string(from: currentDate)
//
//                                let logInAttributes: [String: Any] = [
//                                    "login_type": login_type,
//                                    "date": formattedDate,
//                                    "os_version": UIDevice.current.systemVersion
//                                ]
//
//                                DispatchQueue.main.async {
//                                    SceneDelegate.getSceneDelegate().showDashboard()
//                                }
//                            }
//                        }
//                    }

                    
//                    else{
                    let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SignUpViewController") as? SignUpViewController
                    vc?.email = emailId
                    vc?.name = name
                    if emailId.isNumeric{
                        vc?.type = "phone"
                    }
                    vc?.countryCode = self?.countryPickerButton.titleLabel?.text ?? ""
                    vc?.signUpType = signUpType
                    if let navigationController = self?.navigationController {
                        navigationController.pushViewController(vc!, animated: true)
                    } else {
                        // If not embedded in a UINavigationController, present modally
                        vc?.modalPresentationStyle = .fullScreen
                        self?.present(vc!, animated: true, completion: nil)
                    }
//                }
                    
                }
            }
        }
    }
    

}

extension String {
   var isValidEmail: Bool {
      let regularExpressionForEmail = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
      let testEmail = NSPredicate(format:"SELF MATCHES %@", regularExpressionForEmail)
      return testEmail.evaluate(with: self)
   }
   var isValidPhone: Bool {
      let regularExpressionForPhone = "^[7-9][0-9]{9}$"
      let testPhone = NSPredicate(format:"SELF MATCHES %@", regularExpressionForPhone)
      return testPhone.evaluate(with: self)
   }
}

