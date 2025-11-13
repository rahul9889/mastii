//
//  SignUpViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 14/12/22.
//

import UIKit
import SVGKit
import GoogleSignIn
import AuthenticationServices
import FBSDKLoginKit
import YouboraLib
import YouboraAVPlayerAdapter

enum SignUpType {
    case normal
    case apple
    case google
    case facebook
}
class SignUpViewController: UIViewController {
    
    @IBOutlet weak var emailTextField: UITextField!
    
    @IBOutlet weak var countryViewWidth: NSLayoutConstraint!
    @IBOutlet weak var termAndConditionLabel: UILabel!
    @IBOutlet weak var dobIconImageView: UIImageView!
    @IBOutlet weak var editIconButton: UIButton!
    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var viewFoeEmail: UIView!
    @IBOutlet weak var viewForDob: UIView!
    @IBOutlet weak var viewForPassword: UIView?
    
    @IBOutlet weak var viewForPassword2: UIView!
    
    @IBOutlet weak var passwordEyeButton2: UIButton!
    
    @IBOutlet weak var passwordTextField2: UITextField!
    
    
    
    @IBOutlet weak var passwordEyeButton: UIButton!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var countryPickerWidth: NSLayoutConstraint!
    @IBOutlet weak var countryPickerBGView: UIView!
    @IBOutlet weak var countryPickerButton: UIButton!
    @IBOutlet weak var dOBTextField: UITextField!
    
    @IBOutlet weak var otherOptionLabel: UILabel!
    @IBOutlet weak var labelAnd: UILabel!
    @IBOutlet weak var termsOfUseLabelBtn: UIButton!
    @IBOutlet weak var privacyPolicylabelBtn: UIButton!
    @IBOutlet weak var termsOfUseButton: UIButton!
    @IBOutlet weak var termOfUseView: UIView!
    @IBOutlet weak var confirmButton: UIButton!
    @IBOutlet weak var passwordErrorLabel: UILabel!
    @IBOutlet weak var forgotPasswordButton: UIButton!
    @IBOutlet weak var orView: UIView!
    @IBOutlet weak var socialAccountLabel: UILabel!
    @IBOutlet weak var socialStackView: UIStackView!
    @IBOutlet weak var privacyPolicyView: UIView!
    
    @IBOutlet weak var appleLoginButton: UIButton!
    @IBOutlet weak var facebookLoginButton: UIButton!
    @IBOutlet weak var googleLoginButton: UIButton!
    var location: LocationModel?
    var lookupStatus: Bool = false
    var fromConroller = ""
    var name: NameDetail?
    var type = ""
    var email : String = ""
    var dob : String = ""
    var countryCode = ""
    var signUpType : SignUpType = .normal
    var package: Package_list?
    var isComingFromSubscription : Bool = false
    let signInConfig = GIDConfiguration.init(clientID: "1027902787393-k4kuoomra200628427k1oh6re8diejsp.apps.googleusercontent.com")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        forgotPasswordButton.isHidden = true
        viewForDob.isHidden = true
        labelAnd.isHidden = true
        termsOfUseLabelBtn.isHidden = true
        privacyPolicylabelBtn.isHidden = true
        emailTextField.text = email
        googleLoginButton.layer.cornerRadius = 5
        facebookLoginButton.layer.cornerRadius = 5
        appleLoginButton.layer.cornerRadius = 5
        viewForPassword?.layer.cornerRadius = 5
        viewForPassword?.layer.cornerRadius = 8
        viewForPassword?.layer.borderColor = UIColor.white.cgColor
        viewForPassword?.layer.borderWidth = 1.0
        viewForPassword2?.layer.cornerRadius = 5
        viewForPassword2?.layer.cornerRadius = 8
        viewForPassword2?.layer.borderColor = UIColor.white.cgColor
        viewForPassword2?.layer.borderWidth = 1.0
        viewFoeEmail?.layer.cornerRadius = 5
        viewFoeEmail?.layer.cornerRadius = 8
        viewFoeEmail?.layer.borderColor = UIColor.white.cgColor
        viewFoeEmail?.layer.borderWidth = 1.0
        viewForDob.layer.cornerRadius = 5
        viewForDob?.layer.cornerRadius = 8
        viewForDob?.layer.borderColor = UIColor.white.cgColor
        viewForDob?.layer.borderWidth = 1.0
        passwordTextField.delegate = self
        passwordTextField2.delegate = self
        emailTextField.delegate = self
        dOBTextField.delegate = self
//        self.forgotPasswordButton.isHidden = false
        self.orView.isHidden = false
        self.socialAccountLabel.isHidden = false
        self.socialStackView.isHidden = false
        self.privacyPolicyView.isHidden = false
        //        self.countryPickerBGView.isHidden = true
        //        countryViewWidth.constant = 0
        // setUpUI()
        
        if Network.reachability?.status == .unreachable{}else{
            setUpUI()
        }
        if Network.reachability?.status == .unreachable{}else{
            if let config = Globals.appConfig?.Form.first?.signin{
                let svg = URL(string: config.logo.ios ?? "")
                if config.logo.is_allow == 1{
//                    let data = try? Data(contentsOf: svg!)
//                    let receivedimage: SVGKImage = SVGKImage(data: data)
//                    logoImageView.setImageWithURLAlamofire(svg, placeholderImageName: "")
                }
                
            }
        }
        if let config = Globals.appConfigMessages?.messages{
            otherOptionLabel.text = config.first?.messageSignInWithSocialAccount
        }
        
        if let config = Globals.appConfigMessages?.messages{
            self.confirmButton.setTitle(config.first?.buttonPinValidate, for: .normal)
        }
        if self.countryCode != "" {
            self.countryPickerButton.setTitle(self.countryCode, for: .normal)
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewForDob.isHidden = true
    }
    
    
    
    
    
    
    
    
    @IBAction func editButtonAction(_ sender: Any) {
        
        self.navigationController?.popViewController(animated: true)
    }
    
    
    
    func setUpUI() {
        if let config = Globals.appConfig?.Form.first?.signup{
            self.headerLabel.text = config.title
            if config.email.is_allow == 1{
                
                let color = UIColor.white
                let placeholder = config.email.placeholder
                emailTextField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [NSAttributedString.Key.foregroundColor : color])
                
                let image = self.showDefaultIconOfUser(path: config.email.ios ?? "") { image in
                    DispatchQueue.main.async {
                        self.editIconButton.setImage(image, for: .normal)
                    }
                }
            }
            if config.password.is_allow == 1{
                
                let color = UIColor.white
                let placeholder = config.password.placeholder
                passwordTextField.attributedPlaceholder = NSAttributedString(string: "Please Enter Password", attributes: [NSAttributedString.Key.foregroundColor : color])
                passwordTextField2.attributedPlaceholder = NSAttributedString(string: "Please Confirm Password", attributes: [NSAttributedString.Key.foregroundColor : color])
                let image = self.showDefaultIconOfUser(path: config.password.invisible_ios ) { image in
                    DispatchQueue.main.async {
                        self.passwordEyeButton.setImage(UIImage(named: "eye-closed"), for: .normal)
                        self.passwordEyeButton2.setImage(UIImage(named: "eye-closed"), for: .normal)
                        
                        //                        self.passwordEyeButton.setImage(image, for: .normal)
                        self.passwordTextField.isSecureTextEntry = true
                        self.passwordTextField2.isSecureTextEntry = true
                    }
                }
//                self.passwordEyeButton.setImage(UIImage(named: "eye-closed"), for: .normal)
//                self.passwordEyeButton2.setImage(UIImage(named: "eye-closed"), for: .normal)
//
//                //                        self.passwordEyeButton.setImage(image, for: .normal)
//                self.passwordTextField.isSecureTextEntry = true
//                self.passwordTextField2.isSecureTextEntry = true
            }
            
            if let config = Globals.appConfig?.Form.first?.signin{
                if config.social_login.is_allow == 1{
                    if config.social_login.device_allow.ios == 1{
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
                        
                        orView.isHidden = true
                        
                        
                    }
                }
                
                else{
                    socialStackView.isHidden = true
                    otherOptionLabel.isHidden = true
                    orView.isHidden = true
                }
                
            }
                else{
                  
                   self.socialStackView.isHidden = true
                    self.otherOptionLabel.isHidden = true
                    orView.isHidden = true
                }
            /*
            
            if let config = Globals.appConfig?.Form.first?.signin{
                let facebookLogImage = UIImage(data: try! Data(contentsOf: URL(string: config.social_login.social[1]?.ios ?? "")!))
                
                if config.social_login.is_allow == 1{
                    if config.social_login.device_allow.ios == 1{
                        facebookLoginButton.setImage(facebookLogImage, for: .normal)
                        facebookLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                    }else{
                        facebookLoginButton.isHidden = true
                        otherOptionLabel.isHidden = true
                    }
                }
                else if (config.social_login.social[1]?.is_allow != 1){
                    self.facebookLoginButton.isHidden = true
                }
            }else{
                orView.isHidden = true
            }
            if let config = Globals.appConfig?.Form.first?.signin{
                if let appleLogImage = UIImage(contentsOfFile: config.social_login.social[2]?.ios ?? ""){
                
                    if config.social_login.is_allow == 1{
                        if config.social_login.device_allow.ios == 1{
                            appleLoginButton.setImage(appleLogImage, for: .normal)
                            appleLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                        }else{
                            otherOptionLabel.isHidden = true
                            appleLoginButton.isHidden = true
                        }
                    }
                } else if (config.social_login.social[2]?.is_allow != 1){
                    self.appleLoginButton.isHidden = true
                }
            }
            else{
                orView.isHidden = true
            }
            if let config = Globals.appConfig?.Form.first?.signin{
                let googleLogImage = UIImage(data: try! Data(contentsOf: URL(string: config.social_login.social[0]?.ios ?? "")!))
                
                if config.social_login.is_allow == 1{
                    if config.social_login.device_allow.ios == 1{
                        googleLoginButton.setImage(googleLogImage, for: .normal)
                        googleLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                    }else{
                        otherOptionLabel.isHidden = true
                        
                        googleLoginButton.isHidden = true
                    }
                } else if (config.social_login.social[0]?.is_allow != 1){
                    self.googleLoginButton.isHidden = true
                }
            }
            else{
                orView.isHidden = true
            }
             */
            if config.dob.is_allow == 1{
                self.dOBTextField.placeholder = config.dob.placeholder
                let image = self.showDefaultIconOfUser(path: config.dob.ios) { image in
                    DispatchQueue.main.async {
                        self.dobIconImageView.image = image
                    }
                }
            }
        }
        confirmButton.layer.cornerRadius = 8
        termsOfUseButton.layer.cornerRadius = 2
        emailTextField.text = email
        self.termsOfUseButton.setImage(UIImage(named: "sTick"), for: .normal)
        self.termsOfUseButton.isSelected = true
        switch signUpType {
        case .apple, .google :
            emailTextField.isUserInteractionEnabled = false
           viewForPassword?.isHidden = false
            viewForPassword2?.isHidden = false
        case .facebook:
            emailTextField.isUserInteractionEnabled = false
            viewForPassword?.isHidden = false
            viewForPassword2?.isHidden = false
        case .normal:
            emailTextField.isUserInteractionEnabled = true
            viewForPassword?.isHidden = false
        }
        
        if type == "phone"{
            viewForPassword?.isHidden = true
            viewForPassword2.isHidden = true
            countryPickerWidth.constant = 72
            forgotPasswordButton.isHidden = true
            
        }else{
            countryPickerBGView.isHidden = true
            countryPickerWidth.constant = 0
        }
        self.getCurrentLocation()
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func forgotPasswordButton(_ sender: UIButton) {
        if self.email.count > 0 {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "ForrgotPasswordViewController") as! ForrgotPasswordViewController
            vc.email = self.email
            self.navigationController?.pushViewController(vc, animated: true)
        }
        else {
            
        }
    }
    @IBAction func googleLoginButton(_ sender: UIButton) {
        Globals.loadTime = Date().currentTimeMillis()
        googleLogin()
    }
    @IBAction func facebookLoginButton(_ sender: UIButton) {
        Globals.loadTime = Date().currentTimeMillis()
        facebookLogin()
    }
    
    @IBAction func appleLoginButton(_ sender: UIButton) {
        Globals.loadTime = Date().currentTimeMillis()
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
        
    }
    
    
    @IBAction func showpasswordButtonAction(_ sender: Any) {
        if passwordEyeButton.isSelected {
            passwordEyeButton.isSelected = false
            self.passwordEyeButton.setImage(UIImage(named: "eye-closed"), for: .normal)
            self.passwordTextField.isSecureTextEntry = true
        }else {
            passwordEyeButton.isSelected = true
            self.passwordEyeButton.setImage(UIImage(named: "eye-on"), for: .normal)
            self.passwordTextField.isSecureTextEntry = false
        }
    }
    @IBAction func showpasswordButtonAction2(_ sender: Any) {
        if passwordEyeButton2.isSelected {
            passwordEyeButton2.isSelected = false
            self.passwordEyeButton2.setImage(UIImage(named: "eye-closed"), for: .normal)
            self.passwordTextField2.isSecureTextEntry = true
        }else {
            passwordEyeButton2.isSelected = true
            self.passwordEyeButton2.setImage(UIImage(named: "eye-on"), for: .normal)
            self.passwordTextField2.isSecureTextEntry = false
        }
    }
    
    @IBAction func DOBBUttonAction(_ sender: Any) {
        DatePickerDialog().show("Choose Date of Birth", doneButtonTitle: "OK", cancelButtonTitle: "CANCEL", datePickerMode: .date) {[weak self] date in
            guard let self = self else {return}
            if let dt = date {
                guard let eligbleDate = Calendar.current.date(byAdding: .year, value: -18, to: Date()) else {return}
                if dt > eligbleDate {
                    Utils.showAlert(message: "You must be over 18 years old", completion: nil)
                }else {
                    let apiDOB_Formatter = DateFormatter()
                    apiDOB_Formatter.dateFormat = "dd-MM-yyyy"
                    self.dob = apiDOB_Formatter.string(from: dt)
                    
                    let formatter = DateFormatter()
                    formatter.dateFormat = "MM/dd/yyyy"
                    self.dOBTextField.text = formatter.string(from: dt)
                }
            }
        }
    }
    @IBAction func tickTOUandPPButtonAction(_ sender: Any) {
        if termsOfUseButton.isSelected {
            self.termsOfUseButton.setImage(UIImage(named: ""), for: .normal)
            self.termsOfUseButton.isSelected = false
        }else {
            self.termsOfUseButton.setImage(UIImage(named: "sTick"), for: .normal)
            self.termsOfUseButton.isSelected = true
            
        }
    }
    @IBAction func termsOfUseButtonAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "TermsOfUseViewController") as! TermsOfUseViewController
        self.navigationController?.pushViewController(vc, animated: true)
        //        guard let url = URL(string: "https://www.altbalaji.com/termsofUs") else { return }
        //        UIApplication.shared.open(url)
    }
    
    @IBAction func privacyPloicy(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PrivacyPolicyViewController") as! PrivacyPolicyViewController
        self.navigationController?.pushViewController(vc, animated: true)
        //        guard let url = URL(string: "https://www.altbalaji.com/privacy-policy") else { return }
        //        UIApplication.shared.open(url)
    }
    @IBAction func termsOfUse(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "TermsOfUseViewController") as! TermsOfUseViewController
        self.navigationController?.pushViewController(vc, animated: true)
        //        guard let url = URL(string: "https://www.altbalaji.com/termsofUs") else { return }
        //        UIApplication.shared.open(url)
    }
    @IBAction func privacyPolicyButtonAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PrivacyPolicyViewController") as! PrivacyPolicyViewController
        self.navigationController?.pushViewController(vc, animated: true)
        //        guard let url = URL(string: "https://www.altbalaji.com/privacy-policy") else { return }
        //        UIApplication.shared.open(url)
    }
    @IBAction func confirmButtonAction(_ sender: Any) {
        Globals.loadTime = Date().currentTimeMillis()
        self.view.endEditing(true)
        if self.emailTextField.text?.isNumeric ?? false{
            if self.lookupStatus == true{
                DispatchQueue.main.async {
                    LoginRequest().hitOtpRequest(phone : self.email, countryCode: self.countryCode){ (response) in
                        DispatchQueue.main.async {
                            let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "OtpVerificationViewController") as? OtpVerificationViewController
                            vc?.loginUserModel = response
                            vc?.countryCode = self.countryCode
                            vc?.labelText = self.email
                            self.navigationController?.pushViewController(vc!, animated: true)
                        }
                    }
                }
            }else{
                if emailTextField.text?.isNumeric ?? false{
                    if !AppHelper.isValidPhone(phone: emailTextField.text ?? "")  && signUpType == .normal{
                        Utils.showMessagePop(message: "Please enter phone number", type: 1)
                    }
//                    else if passwordTextField2.text == ""{
//                        Toast.showToast(message: "Please enter your password", controller: UIApplication.topViewController()!)
//
//                        //Utils.showMessagePop(message: "Please enter your date of birth", type: 1)
//                    }
                    //                    else if dOBTextField.text == ""{
                    //                        Toast.showToast(message: "Please enter your date of birth", controller: UIApplication.topViewController()!)
                    //
                    //                        //Utils.showMessagePop(message: "Please enter your date of birth", type: 1)
                    //                    }
                    else if !termsOfUseButton.isSelected {
                        Toast.showToast(message: "Please agree all the conditions", controller: UIApplication.topViewController()!)
                        
                        //Utils.showMessagePop(message: "Please agree all the conditions", type: 1)
                    }else {
                        if self.fromConroller == "Subscription"{
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SubscriptionEnterGenderViewController") as! SubscriptionEnterGenderViewController
                            vc.user_id = emailTextField.text ?? ""
                            //                    vc.user_password = passwordTextField.text ?? ""
                            vc.dob = dob
                            //                    vc.name = name
                            vc.codeCountry = self.countryCode
                            vc.signUpType = signUpType
                            vc.package = package
                            vc.isComingFromSubscription = self.isComingFromSubscription
                            self.navigationController?.pushViewController(vc, animated: true)
                        }else{
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SignUpDetailsViewController") as! SignUpDetailsViewController
                            vc.email = emailTextField.text ?? ""
                            vc.countryCode = countryCode
                            //                    vc.password = passwordTextField.text ?? ""
                            vc.dob = dob
                            //                    vc.name = name
                            vc.signUpType = signUpType
                            vc.package = package
                            vc.isComingFromSubscription = self.isComingFromSubscription
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                }
            }
        } else {
            if self.lookupStatus == true{
                let locationName = location?.regionName ?? ""
                
                if locationName.count == 0   {
                    Toast.showToast(message: "Required field empty", controller: UIApplication.topViewController()!)
                }
                else {
                    
//                    if passwordTextField.text == passwordTextField2.text{
                        
                        let lat = location?.latitude == nil ? "" : String(location!.latitude!)
                        let longitude = location?.longitude == nil ? "" : String(location!.longitude!)
                        
                        
                        LoginRequest().hitLoginRequest(email : email,
                                                       password: passwordTextField.text ?? "",
                                                       name: nil,
                                                       gender: "",
                                                       location: locationName,
                                                       dob: "",
                                                       latitude: lat,
                                                       longitude: longitude,
                                                       isAlreadyLoginUser: self.lookupStatus, isChecked: false, isComingFromSubscription: isComingFromSubscription){ (response) in
                            
                            DispatchQueue.main.async { [self] in
                                if response == nil {
                                    Toast.show(message: "Oops! That's not your email or password", controller: self)
                                    
                                }else {
                                    if let res = response {
                                        LoginRequest().getSubscriptionDetail(res: res, isComingFromSubscription: isComingFromSubscription)
                                    }
                                    else {
                                        DispatchQueue.main.async {
                                            let dimensions = ["signup-type" : "Email"]
                                            let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                            let values = ["loadtimes" : NSNumber(value: loadtime)]
                                      //      GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signup", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                            //                                if self.fromConroller == "Subscription" {
                                            //                                    DispatchQueue.main.async {
                                            //                                        let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscriptionEnterGenderViewController") as? SubscriptionEnterGenderViewController
                                            //                                        self.navigationController?.pushViewController(vc!, animated: true)
                                            //                                    }
                                            //                                }else if self.fromConroller == "Signin" {
                                            SceneDelegate.getSceneDelegate().showDashboard()
                                            //                                }
                                        }
                                    }
                                }
                            }
                        }
//                    }
//                    else{
//                        Toast.show(message: "Please check your password again.", controller: self)
//                    }
                }
                
                
                //
                //                    let lat = location?.latitude == nil ? "" : String(location!.latitude!)
                //                    let longitude = location?.longitude == nil ? "" : String(location!.longitude!)
                //
                //
                //                    LoginRequest().hitLoginRequest(email : email,
                //                                                   password: passwordTextField.text ?? "",
                //                                                   name: nil,
                //                                                   gender: "",
                //                                                   location: locationName,
                //                                                   dob: "",
                //                                                   latitude: lat,
                //                                                   longitude: longitude,
                //                                                   isAlreadyLoginUser: self.lookupStatus, isChecked: false){ (response) in
                //
                //                        DispatchQueue.main.async {
                //                            if response == nil {
                //                                Toast.show(message: "Oops! That's not your email or password", controller: self)
                //
                //                            }else {
                //                                if let res = response {
                //                                    LoginRequest().getSubscriptionDetail(res: res)
                //                                }
                //                                else {
                //                                    DispatchQueue.main.async {
                //                                        let dimensions = ["signup-type" : "Email"]
                //                                        let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                //                                        let values = ["loadtimes" : NSNumber(value: loadtime)]
                //                                        GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signup", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                //        //                                if self.fromConroller == "Subscription" {
                //        //                                    DispatchQueue.main.async {
                //        //                                        let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscriptionEnterGenderViewController") as? SubscriptionEnterGenderViewController
                //        //                                        self.navigationController?.pushViewController(vc!, animated: true)
                //        //                                    }
                //        //                                }else if self.fromConroller == "Signin" {
                //                                            SceneDelegate.getSceneDelegate().showDashboard()
                //        //                                }
                //                                    }
                //                                }
                //                            }
                //                        }
                //                    }
                //                }
                
                
                
                
                
            }else{
                
                
                
                if passwordTextField.text == passwordTextField2.text{
                    
                    
                    if !AppHelper.isValidEmail(email: emailTextField.text ?? "") && signUpType == .normal {
                        Utils.showMessagePop(message: "Please enter Email", type: 1)
                    }else if !AppHelper.isValidPassword(password: passwordTextField.text ?? "")  && signUpType == .normal {
                        passwordErrorLabel.text = Globals.appConfig?.Others?.password_policy?.description ?? "Error in password validation."
                        passwordErrorLabel.isHidden = false
                        
                        //            Toast.showToast(message: Globals.appConfig?.Others?.password_policy?.description ?? "Error in password validation.", controller: UIApplication.topViewController()!)
                        //            Toast.showToast(message: "Your password must contain at least 8 character and include at least one UPPERCASE letter, one LOWERCASE letter,one NUMBER and one SPECIAL CHARACTER. (A-Z, a-z, 0-9, @$%&amp; #_?)", controller: UIApplication.topViewController()!)
                        //Utils.showMessagePop(message: "Your password must contain at least 8 character and include at least one UPPERCASE letter, one LOWERCASE letter,one NUMBER and one SPECIAL CHARACTER. (A-Z, a-z, 0-9, @$%&amp; #_?)", type: 1)
                    }
                    else if passwordTextField2.text == ""{
                        Toast.showToast(message: "Please enter your password", controller: UIApplication.topViewController()!)
                        
                        //Utils.showMessagePop(message: "Please enter your date of birth", type: 1)
                    }
                    //                else if dOBTextField.text == ""{
                    //                    Toast.showToast(message: "Please enter your date of birth", controller: UIApplication.topViewController()!)
                    //
                    //                    //Utils.showMessagePop(message: "Please enter your date of birth", type: 1)
                    //                }
                    else if !termsOfUseButton.isSelected {
                        Toast.showToast(message: "Please agree all the conditions", controller: UIApplication.topViewController()!)
                        
                        //Utils.showMessagePop(message: "Please agree all the conditions", type: 1)
                    }else {
                        
                        
                        
                            let analyticsManager = AnalyticsManager.shared
                            analyticsManager.logEvent(eventId: "Login", parameters: [
                                "user-Id": "\(Globals.loggedInUser?.id ?? 0)",
                                "method": emailTextField.text ?? "",
                                "Device": "ios" as NSObject
                            ])
                        
                        
                        
                        if self.fromConroller == "Subscription"{
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SubscriptionEnterGenderViewController") as! SubscriptionEnterGenderViewController
                            vc.user_id = emailTextField.text ?? ""
                            vc.user_password = passwordTextField.text ?? ""
                            vc.dob = dob
                            vc.name = name
                            vc.codeCountry = self.countryCode
                            vc.signUpType = signUpType
                            vc.package = package
                            vc.isComingFromSubscription = self.isComingFromSubscription
                            self.navigationController?.pushViewController(vc, animated: true)
                        }else{
                            
                            
                            
                            let analyticsManager = AnalyticsManager.shared
                            analyticsManager.logEvent(eventId: "Login", parameters: [
                                "user-Id": "\(Globals.loggedInUser?.id ?? 0)",
                                "method": emailTextField.text ?? "",
                                "Device": "ios" as NSObject
                            ])
                            
                            
                            
                            
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SignUpDetailsViewController") as! SignUpDetailsViewController
                            vc.email = emailTextField.text ?? ""
                            vc.password = passwordTextField.text ?? ""
                            vc.dob = dob
                            vc.name = name
                            vc.signUpType = signUpType
                            vc.isComingFromSubscription = self.isComingFromSubscription
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                }
                
                else{
                    Toast.show(message: "Your password is not correct", controller: UIApplication.topViewController()!)
                    
                }
                
            }
        }
    }
    
    func showDefaultIconOfUser (path : String, returnCompletion: @escaping (UIImage) -> () ){
        
        DispatchQueue.global().async {
            Download().getImage(path: path) { data in
                
                if let d = data {
                    
                    DispatchQueue.main.async {
                        if let image = UIImage(data: d) {
                            returnCompletion(image)
                        }
                        else {
                            let image = UIImage()
                            returnCompletion(image)
                        }
                    }
                }
                else {
                    print("NO data")
                }
            }
        }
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
    
}

extension SignUpViewController : UITextFieldDelegate {
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if ( textField == passwordTextField ) {
            passwordErrorLabel.text = ""
            passwordErrorLabel.isHidden = true
        }
    }
    func textFieldDidEndEditing(_ textField: UITextField, reason: UITextField.DidEndEditingReason) {
        if textField == emailTextField {
            var type = ""
            if textField.text?.isNumeric ?? false{
                type = "phone"
                viewForPassword?.isHidden = true
            }else{
                type = "email"
                viewForPassword?.isHidden = false
            }
            LoginRequest().hitLookRequest(contact: textField.text ?? "", type: type) { status, message in
                self.lookupStatus = status
                if status{
                    DispatchQueue.main.async {
                        self.email = self.emailTextField.text!
                        self.dOBTextField.isHidden = true
                        self.viewForDob.isHidden = true
                        self.dobIconImageView.isHidden = true
                        self.termsOfUseButton.isHidden = true
                        self.termAndConditionLabel.isHidden = true
                        self.labelAnd.isHidden = true
                        self.privacyPolicylabelBtn.isHidden = true
                        self.termsOfUseLabelBtn.isHidden = true
                        self.termOfUseView.isHidden = true
                        self.forgotPasswordButton.isHidden = false
                        self.orView.isHidden = false
                        self.socialAccountLabel.isHidden = false
                        self.socialStackView.isHidden = false
                        self.privacyPolicyView.isHidden = false
                    }
                }else{
                    DispatchQueue.main.async {
                        self.termsOfUseButton.isHidden = false
                        self.dOBTextField.isHidden = true   //MARK: False
                        self.viewForDob.isHidden = true     //MARK: False
                        self.dobIconImageView.isHidden = true
                        self.termAndConditionLabel.isHidden = false
                        self.labelAnd.isHidden = false
                        self.privacyPolicylabelBtn.isHidden = false
                        self.termsOfUseLabelBtn.isHidden = false
                        self.termOfUseView.isHidden = false
                        self.forgotPasswordButton.isHidden = true
                        self.orView.isHidden = true
                        self.socialAccountLabel.isHidden = true
                        self.socialStackView.isHidden = true
                        self.privacyPolicyView.isHidden = true
                    }
                }
            }
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == emailTextField{
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01, execute: {
                if (self.emailTextField.text!.isNumeric ) {
                    
                    self.countryPickerWidth.constant = 72
                    self.countryPickerBGView.isHidden = false
                    self.countryPickerButton.isHidden = false
                    
                }
                else {
                    self.countryPickerWidth.constant = 0
                    self.countryPickerBGView.isHidden = true
                    self.countryPickerButton.isHidden = true
                }
                
            })
        }
        if let char = string.cString(using: String.Encoding.utf8) {
            let isBackSpace = strcmp(char, "\\b")
            if (isBackSpace == -92) {
                print("Backspace was pressed")
            }else{
                if emailTextField.text!.isNumeric{
                    if self.countryPickerButton.titleLabel?.text == "+91"{
                        return self.emailTextField.text?.count ?? 0 < 10
                    }else{
                        return self.emailTextField.text?.count ?? 0 < 15
                    }
                }
            }
        }
        return true
    }
    
}
extension SignUpViewController {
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
                        self?.lookUp(emailId: email, name: name, signUpType: .facebook, alreadyLoginAction: {
                            LoginRequest().hitFacebookLoginRequest(userData : result, isComingFromSubscription: self?.isComingFromSubscription ?? false){ (response) in
                                guard let resp = response else{return}
                                let dimensions = ["signup-type" : "Social"]
                                let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                let values = ["loadtimes" : NSNumber(value: loadtime)]
                           //     GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signup", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                //                                let userData = NSKeyedArchiver.archivedData(withRootObject: resp)
                                //                                UserDefaults.standard.set(userData, forKey: "userData")
                                //                                Globals.loggedInUser = response
                                //                                UserDefaults.standard.set(true, forKey: "isAgeGroup18")
                                
                                //                                DispatchQueue.main.async {
                                //                                    SceneDelegate.getSceneDelegate().showDashboard()
                                //                                }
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
                    self.lookUp(emailId: email, name: name, signUpType: .google, alreadyLoginAction: {
                        LoginRequest().hitSocialLoginRequest(user : user,isComingFromSubscription: self.isComingFromSubscription){ (response) in
                            guard response != nil else{return}
                            Globals.loggedInUser = response
                            DispatchQueue.main.async {
                                let dimensions = ["signup-type" : "Social"]
                                let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                let values = ["loadtimes" : NSNumber(value: loadtime)]
                              //  GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signup", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                SceneDelegate.getSceneDelegate().showDashboard()
                            }
                        }
                    })
                }
            }
        
    }
    
    func getCurrentLocation() {
        Subscription().getLocationDetail(){[weak self] (model) in
            DispatchQueue.main.async {
                self?.location = model
            }
        }
    }
    
    func appleLogin(userId: String, email: String) {
        LoginRequest().hitAppleLoginRequest(userId: userId, email: email, isComingFromSubscription: self.isComingFromSubscription, completion: { (response) in
            guard response != nil else{return}
            print("userId",userId)
            print("email",email)
            print("response",response)
            
            let dimensions = ["signup-type" : "Social"]
            let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
            let values = ["loadtimes" : NSNumber(value: loadtime)]
            //GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signup", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
            //            DispatchQueue.main.async {
            //                let userData = NSKeyedArchiver.archivedData(withRootObject: response)
            //                UserDefaults.standard.set(userData, forKey: "userData")
            Globals.loggedInUser = response
            //                UserDefaults.standard.set(true, forKey: "isAgeGroup18")
            //                SceneDelegate.getSceneDelegate().showDashboard()
            //            }
        })
    }
    
}
extension SignUpViewController: ASAuthorizationControllerDelegate {
    
    // ASAuthorizationControllerDelegate function for authorization failed
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        
        print(error.localizedDescription)
        
    }
    
    // ASAuthorizationControllerDelegate function for successful authorization
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            
            if let credentails = KeychainHelper.saveAppleCredential(appleIDCredential, key: appleIDCredential.user) {
                lookUp(emailId: credentails.email, name: credentails.name, signUpType: .apple, alreadyLoginAction: {[weak self] in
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
extension SignUpViewController: ASAuthorizationControllerPresentationContextProviding {
    
    //For present window
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        
        return self.view.window!
        
    }
    
}
