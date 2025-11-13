//
//  SubscriptontEnterDetailViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 03/10/22.
//

import UIKit
import CountryPickerView
import GoogleSignIn
import AuthenticationServices
import FBSDKLoginKit
import SVGKit
import YouboraLib
import YouboraAVPlayerAdapter

class SubscriptontEnterDetailViewController: UIViewController {
    @IBOutlet weak var appleLoginButton: UIButton!
    @IBOutlet weak var emailView: UIView!
    @IBOutlet weak var googleLoginButton: UIButton!
    @IBOutlet weak var socialStackView: UIStackView!
    @IBOutlet weak var facebookLoginButton: UIButton!
    @IBOutlet weak var countryPickerWidth: NSLayoutConstraint!
    @IBOutlet weak var countryPickerBGView: UIView!
    @IBOutlet weak var countryPickerButton: UIButton!
    @IBOutlet weak var enterMobileTextField: UITextField!
    @IBOutlet weak var submitButton: UIButton!
    
    @IBOutlet weak var otherOptionLabel: UILabel!
    @IBOutlet weak var editIconImageView: UIImageView!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var headerLogo: UIImageView!
    
    @IBOutlet weak var socialViewHeight: NSLayoutConstraint!
    @IBOutlet weak var socialView: UIView!
    
    @IBOutlet weak var orLabel: UILabel!
    
    @IBOutlet weak var orLeftLabel: UILabel!
    
    @IBOutlet weak var orRightLabel: UILabel!
    
    let cpvInternal1 = CountryPickerView()
    var countryCode : String = "+91"
    var package: Package_list?
    let signInConfig = GIDConfiguration.init(clientID: "1027902787393-k4kuoomra200628427k1oh6re8diejsp.apps.googleusercontent.com")
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "SignIn")
        self.emailView.layer.borderColor = UIColor.lightGray.cgColor
        self.emailView.layer.borderWidth = 2
        self.emailView.layer.cornerRadius = 10
        if let config = Globals.appConfig?.Form.first?.signin{
            self.headerLabel.text = config.title
            if config.mobile_login.is_allow == 1{
                self.editIconImageView.af_setImage(withURL: URL(string: config.mobile_login.ios ?? "")!)
                self.enterMobileTextField.placeholder = config.mobile_login.placeholder
            }
            
        }
        if let config = Globals.appConfigMessages?.messages{
            otherOptionLabel.text = config.first?.messageSignInWithSocialAccount
        }
        if let config = Globals.appConfig?.Form.first?.signin{
            let svg = URL(string: config.logo.ios ?? "")
            if config.logo.is_allow == 1{
                //let data = try? Data(contentsOf: svg!)
                //let receivedimage: SVGKImage = SVGKImage(data: data)
                //headerLogo.setImageWithURLAlamofire(svg, placeholderImageName: "")
            }
        
        }
        
        
        //MARK: Condition Added by Sandeep
        
        if let config = Globals.appConfig?.Form.first?.signin{
           
            if config.social_login.is_allow == 1{
                if config.social_login.device_allow.ios == 1{
                    self.socialView.isHidden = false
                    self.socialViewHeight.constant = 140
                    if let googleLoginBtn = config.social_login.social[0]{
                        if googleLoginBtn.is_allow == 1{
                            googleLoginButton.isHidden = false
                            googleLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                            if let googleLogImage = UIImage(data: try! Data(contentsOf: URL(string: config.social_login.social[0]?.ios ?? "")!)){
                                googleLoginButton.setImage(googleLogImage, for: .normal)
                            }
                        }
                        else{
                            googleLoginButton.isHidden = true
                        }
                    }
                    else{
                        googleLoginButton.isHidden = true
                    }
                    
                    if let faceBookLoginBtn = config.social_login.social[1]{
                        if faceBookLoginBtn.is_allow == 1{
                            facebookLoginButton.isHidden = false
                            facebookLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                            if let faceBookLogImage = UIImage(data: try! Data(contentsOf: URL(string: config.social_login.social[1]?.ios ?? "")!)){
                                facebookLoginButton.setImage(faceBookLogImage, for: .normal)
                            }
                        }
                        else{
                            facebookLoginButton.isHidden = true
                        }
                    }
                    else{
                        facebookLoginButton.isHidden = true
                    }
                    
                    if let AppleLoginBtn = config.social_login.social[2]{
                        if AppleLoginBtn.is_allow == 1{
                            appleLoginButton.isHidden = false
                            appleLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                            if let AppleLoginBtn = UIImage(data: try! Data(contentsOf: URL(string: config.social_login.social[2]?.ios ?? "")!)){
                                appleLoginButton.setImage(AppleLoginBtn, for: .normal)
                            }
                        }
                        else{
                            appleLoginButton.isHidden = true
                        }
                    }
                    else{
                        appleLoginButton.isHidden = true
                    }
                }
                else{
                    socialStackView.isHidden = true
                    otherOptionLabel.isHidden = true
                    socialView.isHidden = true
                    socialViewHeight.constant = 0
                    orLabel.isHidden = true
                    orLeftLabel.isHidden = true
                    orRightLabel.isHidden = true
                    
                    
                    
                }
            }
            
            else{
                socialStackView.isHidden = true
                socialView.isHidden = true
                socialViewHeight.constant = 0
                otherOptionLabel.isHidden = true
                orLabel.isHidden = true
                orLeftLabel.isHidden = true
                orRightLabel.isHidden = true
            }
            
        }
            else{
              
               self.socialStackView.isHidden = true
                socialView.isHidden = true
                socialViewHeight.constant = 0
                self.otherOptionLabel.isHidden = true
                orLabel.isHidden = true
                orLeftLabel.isHidden = true
                orRightLabel.isHidden = true
            }
        
        
        facebookLoginButton.layer.cornerRadius = 8
        appleLoginButton.layer.cornerRadius = 8
        googleLoginButton.layer.cornerRadius = 8
        submitButton.layer.cornerRadius = 5
        emailView.layer.cornerRadius = 5
        cpvInternal1.delegate = self
        enterMobileTextField.delegate = self

        self.countryPickerWidth.constant = 0
        countryPickerBGView.isHidden = true
        
        self.navigationController?.navigationBar.isHidden = true
        
        let color = UIColor.lightGray
        let placeholder = enterMobileTextField.placeholder ?? "" //There should be a placeholder set in storyboard or elsewhere string or pass empty
        enterMobileTextField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [NSAttributedString.Key.foregroundColor : color])

        let iconTap = UITapGestureRecognizer(target: self, action: #selector(startEditing(_:)))
        editIconImageView.addGestureRecognizer(iconTap)
        
        let dimensions = ["Pack-Type" : self.package?.s_package?.p_price ?? ""]
        let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
        let values = ["loadtimes" : NSNumber(value: loadtime)]
//        GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Pack-Selection", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
    }
    
    @objc func startEditing(_ gesture: UITapGestureRecognizer){
        enterMobileTextField.becomeFirstResponder()
    }
    
    
    @IBAction func submitButtonAction(_ sender: UIButton) {
//        self.submitButton.isUserInteractionEnabled = true
        
        if enterMobileTextField.text!.isNumeric {
            guard let email = enterMobileTextField.text else {return}
            if self.countryPickerButton.titleLabel?.text == "+91" {
                if email.count != 10 {
                    Utils.showAlert(message: "Please Enter Valid Mobile Number", completion: nil)
                    self.submitButton.isUserInteractionEnabled = true

                }else {
                    normalLogin()
                }
            }else {
                if email.count != 15 {
                    Utils.showAlert(message: "Please Enter Valid Mobile Number", completion: nil)
                    self.submitButton.isUserInteractionEnabled = true

                }else {
                    normalLogin()
                }
            }
        }else {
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
                            vc?.isCommingFromSubscription = true
                            vc?.package = self.package
                            self.navigationController?.pushViewController(vc!, animated: true)
                        }
                    }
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
                        vc?.package = self.package
                        vc?.isfromConroller = "subscription"
                        vc?.isComingFromSubscription = true
                        print("email", email)
                        
                        self.navigationController?.pushViewController(vc!, animated: true)
                    }
                }
            }
        }
    }
    
    @IBAction func countryPickerActionButton(_ sender: UIButton) {
        if let nav = navigationController {
            cpvInternal1.showCountriesList(from: nav)
        }
    }
    
    @IBAction func termsOfUseButtonAction(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "TermsOfUseViewController") as! TermsOfUseViewController
        self.navigationController?.pushViewController(vc, animated: true)
//        guard let url = URL(string: "https://www.altbalaji.com/termsofUse") else { return }
//        UIApplication.shared.open(url)
    }
    @IBAction func privacyPolicyButtonAction(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PrivacyPolicyViewController") as! PrivacyPolicyViewController
        self.navigationController?.pushViewController(vc, animated: true)
//        guard let url = URL(string: "https://www.altbalaji.com/privacy-policy") else { return }
//        UIApplication.shared.open(url)
    }
    @IBAction func appleLoginButton(_ sender: UIButton) {
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    @IBAction func fbLoginButtonAction(_ sender: UIButton) {
        facebookLogin()
    }
    @IBAction func googleButtonAction(_ sender: UIButton) {
        googleLogin()
    }

    
    @IBAction func backButton(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func moveToPaymentScreen() {
        let story = UIStoryboard(name: "Login", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController") as! SubscriptionViewController
        screen.iscomingFromSubscription = true
        screen.SelectedPackagemodel = package
        self.navigationController?.pushViewController(screen, animated: true)
    }
    
    @IBAction func countryPickerAction(_ sender: Any) {
        if let nav = navigationController {
            cpvInternal1.showCountriesList(from: nav)
        }
    }
}

extension SubscriptontEnterDetailViewController: CountryPickerViewDelegate {
    func countryPickerView(_ countryPickerView: CountryPickerView, didSelectCountry country: Country) {
        // Only countryPickerInternal has it's delegate set
        let title = "Selected Country"
        let message = "Name: \(country.name) \nCode: \(country.code) \nPhone: \(country.phoneCode)"
        print (title, message)
        self.countryCode = "\(country.phoneCode)"
        self.countryPickerButton.setTitle("\(country.phoneCode)", for: .normal)
    }
}

extension SubscriptontEnterDetailViewController : UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        self.view.endEditing(false)
        return true
    }
    
}

extension SubscriptontEnterDetailViewController : UITextViewDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01, execute: {
            
            if (self.enterMobileTextField.text!.isNumeric ) {
                
                self.countryPickerWidth.constant = 72
                self.countryPickerBGView.isHidden = false
                self.countryPickerButton.isHidden = false
                self.countryPickerButton.isUserInteractionEnabled = false
            }
            else {
                self.countryPickerWidth.constant = 0
                self.countryPickerBGView.isHidden = true
                self.countryPickerButton.isHidden = true
//                DispatchQueue.main.async {
//                    let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "EmailLoginViewController") as? EmailLoginViewController
////                    vc?.isAlreadyRegistered = true
//
//                    vc?.email = self.enterMobileTextField.text ?? ""
//                    self.navigationController?.pushViewController(vc!, animated: true)
//                }
            }
            
        })
        
        if let char = string.cString(using: String.Encoding.utf8) {
            let isBackSpace = strcmp(char, "\\b")
            if (isBackSpace == -92) {
                print("Backspace was pressed")
            }else{
                if enterMobileTextField.text!.isNumeric{
                    if self.countryPickerButton.titleLabel?.text == "+91"{
                        return self.enterMobileTextField.text?.count ?? 0 < 10
                    }else{
                        return self.enterMobileTextField.text?.count ?? 0 < 15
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

extension UITextField {
    func setLeftPaddingPoints(_ amount:CGFloat){
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }
    func setRightPaddingPoints(_ amount:CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.rightView = paddingView
        self.rightViewMode = .always
    }
}

extension SubscriptontEnterDetailViewController {
    func facebookLogin() {
        let loginManager = LoginManager()
        if let _ = AccessToken.current {
            loginManager.logOut()
        }else {
            loginManager.logIn(permissions: ["public_profile", "email"], from: self) { [weak self] (result, error) in
                guard self != nil else {return}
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
                    if let result = result as? NSDictionary,
                       let email = result["email"] as? String {
                        print("Fetched Result: \(result)")
                        
                        let name = NameDetail(firstName: result["name"] as? String)
                        self?.lookUp(emailId: email, name: name, signUpType: .facebook, type: "", alreadyLoginAction: {
                            LoginRequest().hitFacebookLoginRequest(userData : result, isComingFromSubscription: true){ (response) in
                                guard let resp = response else{return}
                                Globals.loggedInUser = resp
                                
                                
                                //                                let userData = NSKeyedArchiver.archivedData(withRootObject: resp)
                                //                                UserDefaults.standard.set(userData, forKey: "userData")
                                //                                Globals.loggedInUser = response
                                //                                UserDefaults.standard.set(true, forKey: "isAgeGroup18")
                                
                                //                                DispatchQueue.main.async {
                                //                                    SceneDelegate.getSceneDelegate().showDashboard()
                                //                                }
                                
                                DispatchQueue.main.async {
                                    SceneDelegate.getSceneDelegate().showDashboard()
                                }
                            }
                        })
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
                if let email = result.user.profile?.email
                {
                    let name = NameDetail(firstName: user.profile?.givenName, lastName: user.profile?.familyName)
                    self.lookUp(emailId: email, name: name, signUpType: .google, type: "", alreadyLoginAction: {
                        LoginRequest().hitSocialLoginRequest(user : user,isComingFromSubscription: true){ (response) in
                            guard response != nil else{return}
                            Globals.loggedInUser = response
                            DispatchQueue.main.async {
                                SceneDelegate.getSceneDelegate().showDashboard()
                            }
                        }
                    })
                }
            }
        
    }
    
    func appleLogin(userId: String, email: String) {
        LoginRequest().hitAppleLoginRequest(userId: userId, email: email, isComingFromSubscription: true, completion: { (response) in
            guard response != nil else{return}
            print("userId",userId)
            print("email",email)
            print("response",response)
            //            DispatchQueue.main.async {
            //                let userData = NSKeyedArchiver.archivedData(withRootObject: response)
            //                UserDefaults.standard.set(userData, forKey: "userData")
            Globals.loggedInUser = response
            //                UserDefaults.standard.set(true, forKey: "isAgeGroup18")
            //                SceneDelegate.getSceneDelegate().showDashboard()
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
                    let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SignUpViewController") as? SignUpViewController
                    vc?.email = emailId
                    vc?.name = name
                    if emailId.isNumeric{
                        vc?.type = "phone"
                    }
                    vc?.countryCode = self?.countryPickerButton.titleLabel?.text ?? ""
                    vc?.signUpType = signUpType
                    vc?.fromConroller = "Subscription"
                    vc?.package = self?.package
                    vc?.isComingFromSubscription = true
                    self?.navigationController?.pushViewController(vc!, animated: true)
                }
            }
        }
    }
}
extension SubscriptontEnterDetailViewController: ASAuthorizationControllerDelegate {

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
extension SubscriptontEnterDetailViewController: ASAuthorizationControllerPresentationContextProviding {

    //For present window

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {

        return self.view.window!

    }

}


