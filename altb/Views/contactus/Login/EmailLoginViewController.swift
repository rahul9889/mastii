//
//  EmailLoginViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 30/09/22.
//

import UIKit
import FBSDKLoginKit
import GoogleSignIn
import AuthenticationServices
import YouboraLib
import YouboraAVPlayerAdapter
import FirebaseAnalytics

class EmailLoginViewController: UIViewController {
    
    @IBOutlet weak var soicalViewHeight: NSLayoutConstraint!
    @IBOutlet weak var socialView: UIView!
    @IBOutlet weak var incorectPasswordLabel: UILabel!
    @IBOutlet weak var dOBTextField: UITextField!
    @IBOutlet weak var dOBBUtton: UIButton!
    @IBOutlet weak var facebookLoginButton: UIButton!
    @IBOutlet weak var googleLoginButton: UIButton!
    @IBOutlet weak var appleLoginButton: UIButton!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var eyeButton: UIButton!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var socialStackView: UIStackView!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var termsOfUseLbl: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var DOBConstant: NSLayoutConstraint!
    @IBOutlet weak var DOBBGView: UIView!
    
    @IBOutlet weak var passwordErrorLabel: UILabel!
    @IBOutlet weak var emailErrorLabel: UILabel!
    @IBOutlet weak var forgotPasswordButton: UIButton!
    var isComingFromSubscription : Bool = false
    
    var isAlreadyRegistered = false
    var email : String = ""
    var location: LocationModel?
    var package: Package_list?
    var isfromConroller = ""
    let signInConfig = GIDConfiguration.init(clientID: "1027902787393-k4kuoomra200628427k1oh6re8diejsp.apps.googleusercontent.com")
    
    override func viewDidLoad() {
        super.viewDidLoad()
       getAppConfigs()
        socialStackView.isHidden = false
        facebookLoginButton.layer.cornerRadius = 8
        googleLoginButton.layer.cornerRadius = 8
                appleLoginButton.layer.cornerRadius = 8
        submitButton.layer.cornerRadius = 8
        emailTextField.text = email
        emailTextField.isUserInteractionEnabled = true
        incorectPasswordLabel.isHidden = true
        
        emailTextField.layer.cornerRadius = 8
        emailTextField.layer.borderColor = UIColor.white.cgColor
        emailTextField.layer.borderWidth = 1.0
        passwordTextField.layer.cornerRadius = 8
        passwordTextField.layer.borderColor = UIColor.white.cgColor
        passwordTextField.layer.borderWidth = 1.0
        
        
        let color = UIColor.white
        let placeholder = emailTextField.placeholder ?? "" //There should be a placeholder set in storyboard or elsewhere string or pass empty
        emailTextField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [NSAttributedString.Key.foregroundColor : color])
        //let color = UIColor.black
        let color2 = UIColor.white
        let placeholder2 = passwordTextField.placeholder ?? "" //There should be a placeholder set in storyboard or elsewhere string or pass empty
        passwordTextField.attributedPlaceholder = NSAttributedString(string: placeholder2, attributes: [NSAttributedString.Key.foregroundColor : color2])
        
        if isAlreadyRegistered {
            DOBConstant.constant = 0
            DOBBGView.isHidden = true
        }else {
            DOBConstant.constant = 48
            DOBBGView.isHidden = true        //MARK: false
        }
        
        if let config = Globals.appConfig?.Form.first?.signin{
            self.passwordTextField.placeholder = config.email_login.password_placeholder
            self.emailTextField.placeholder = config.email_login.placeholder
            if config.forgot_password == 1{
                self.forgotPasswordButton.isHidden = false
            }else{
                self.forgotPasswordButton.isHidden = true
            }
            if config.social_login.is_allow == 1{
               
                if config.social_login.device_allow.ios == 1{
                    self.socialView.isHidden = false
                    self.soicalViewHeight.constant = 135
                    //                self.socialStackView.isHidden = true
                    if (config.social_login.social[0]?.is_allow != 1){
                        self.googleLoginButton.isHidden = true
                    }else{
                        self.googleLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                        self.showSocialIconOfUser(path: config.social_login.social[0]?.ios ?? "", name: "Google", vc: self)
                        self.googleLoginButton.isHidden = false
                    }
                    if (config.social_login.social[1]?.is_allow != 1){
                        self.facebookLoginButton.isHidden = true
                    }else{
                        self.facebookLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                        self.showSocialIconOfUser(path: config.social_login.social[1]?.ios ?? "", name: "Facebook", vc: self)
                        self.facebookLoginButton.isHidden = false
                    }
                    if (config.social_login.social[2]?.is_allow != 1){
                        self.appleLoginButton.isHidden = true
                    }else{
                        self.appleLoginButton.layer.backgroundColor = UIColor.clear.cgColor
                        self.appleLoginButton.isHidden = false
                        self.showSocialIconOfUser(path: config.social_login.social[2]?.ios ?? "", name: "Apple", vc: self)
                    }
                }else{
                    self.socialStackView.isHidden = true
                    self.socialView.isHidden = true
                    self.soicalViewHeight.constant = 0
                }
            }
            else{
                self.socialStackView.isHidden = true
                self.socialView.isHidden = true
                self.soicalViewHeight.constant = 0
            }
        }
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getCurrentLocation()
    }
    
    func getCurrentLocation() {
        Subscription().getLocationDetail(){[weak self] (model) in
            DispatchQueue.main.async {
                self?.location = model
            }
        }
    }
    func getAppConfigs() {
        
        DispatchQueue.global().async {
            
            if let url = URL(string: ServerEndPoints.APP_CONFIGURATION_JSON) {
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let config = try JSONDecoder().decode(ModelConfigurations.self, from: data)
                        print("getAppConfigs JSONDecoder - \(config)")
                        Globals.appConfig = config
                        if var menu = config.App.first?.menu {
                            if Globals.isSubscribe == true
                            {
                                let index = menu.firstIndex { item in
                                    return item.name.uppercased() == "SUBSCRIBE"
                                }
                                if let i = index {
                                    let item = menu[i]
                                    item.name = "Subscription"
                                    menu[i] = item
                                }
                            }
                            
                            if Globals.isloggedIn == false {
                                menu = menu.filter { $0.name.uppercased() != "DOWNLOADS" }
                            }

                            
//                            self.menuItems.appOptions.removeAll()
                            let allowedMenuItems = menu.filter { $0.is_allow == 1 }
                            
                            // Update the menu items and reload the table view
//                            self.menuItems.appOptions = allowedMenuItems
                           
                        }
                        if let icon = config.App.first?.user_logo {
                            
                          //  self.showDefaultIconOfUser(path: icon, returnCompletion: <#(UIImage) -> ()#>)
                        }
                       // self.showHeaderImage()
                    }
                    catch {
                        print("getAppConfigs JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in getAppConfigs - \( error)")
                }
            }
        }
        
    }
    
    @IBAction func termsOfUseButtonAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "TermsOfUseViewController") as! TermsOfUseViewController
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func privacyPolicyButtonAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PrivacyPolicyViewController") as! PrivacyPolicyViewController
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func submitButtonAction(_ sender: UIButton) {
        
        sender.isEnabled = false
                   
        defer {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
        sender.isEnabled = true
        }
        }
        
        
        Globals.loadTime = Date().currentTimeMillis()
        guard let password = passwordTextField.text else {return}
        guard let email = emailTextField.text else {return}
        
        let locationName = location?.regionName ?? ""
        
        //        if locationName.count == 0   {
        //            Toast.showToast(message: "Required field empty", controller: UIApplication.topViewController()!)
        //        }
        //        else {
        
        let lat = location?.latitude == nil ? "" : String(location!.latitude!)
        let longitude = location?.longitude == nil ? "" : String(location!.longitude!)
        
        
        LoginRequest().hitLoginRequest(email : email,
                                       password: password,
                                       name: nil,
                                       gender: "",
                                       location: locationName,
                                       dob: "",
                                       latitude: lat,
                                       longitude: longitude,
                                       isAlreadyLoginUser: self.isAlreadyRegistered, isChecked: false, isComingFromSubscription: self.isComingFromSubscription){ (response) in
            
            DispatchQueue.main.async {
                
                if response == nil {
                    self.view.endEditing(true)
                    Toast.show(message: "Oops! That's not your email or password", controller: self)
//                    let alert = UIAlertController(title: "Error", message: "Oops! That's not your email or password", preferredStyle: UIAlertController.Style.alert)
//                        alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//                        self.present(alert, animated: true, completion: nil)

                    let analyticsManager = AnalyticsManager.shared
                    analyticsManager.logEvent(eventId: "LOGIN_FAIL", parameters: [
                        "user-Id": "\(Globals.loggedInUser?.id ?? 0)",
                        "Device": "ios" as NSObject
                    ])
                    
                }else {
                    if let res = response {
                        LoginRequest().getSubscriptionDetailNew(res: res) { success in
                            if success{
                                if self.isfromConroller == "Signin"{
                                    DispatchQueue.main.async {
                                        let dimensions = ["signin-type" : "Email"]
                                        let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                        let values = ["loadtimes" : NSNumber(value: loadtime)]
//                                        GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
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
                   //                     AnalyticsHandler.trackMoEngageEvent(eventName: "LogIn_Status", attributes: logInAttributes)
                                        
                                        SceneDelegate.getSceneDelegate().showDashboard()
                                    }
                                }else{
                                    DispatchQueue.main.async {
                                        let dimensions = ["signin-type" : "Email"]
                                        let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                        let values = ["loadtimes" : NSNumber(value: loadtime)]
//                                        GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                        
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
                         //               AnalyticsHandler.trackMoEngageEvent(eventName: "LogIn_Status", attributes: logInAttributes)

                                        self.moveToPaymentScreen()
                                    }
                                }
                            }else{
                                DispatchQueue.main.async {
                                    let dimensions = ["signin-type" : "Email"]
                                    let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                    let values = ["loadtimes" : NSNumber(value: loadtime)]
//                                    GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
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
                                    
                                    SceneDelegate.getSceneDelegate().showDashboard()
                                    
                                    
                                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "SubscribeInfoNotification"), object: nil, userInfo: nil)
                                }
                            }
                        }
                    }
                    else {
                        DispatchQueue.main.async {
                            //                                if self.fromConroller == "Subscription" {
                            //                                    DispatchQueue.main.async {
                            //                                        let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscriptionEnterGenderViewController") as? SubscriptionEnterGenderViewController
                            //                                        self.navigationController?.pushViewController(vc!, animated: true)
                            //                                    }
                            //                                }else if self.fromConroller == "Signin" {
                            let dimensions = ["signin-type" : "Email"]
                            let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                            let values = ["loadtimes" : NSNumber(value: loadtime)]
//                            GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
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
                          //  AnalyticsHandler.trackMoEngageEvent(eventName: "LogIn_Status", attributes: logInAttributes)
                            
                            SceneDelegate.getSceneDelegate().showDashboard()
                            //                                }
                        }
                    }
                    let analyticsManager = AnalyticsManager.shared
                    analyticsManager.logEvent(eventId: "LOGIN", parameters: [
                        "user-Id": "\(Globals.loggedInUser?.id ?? 0)",
                        "Device": "ios" as NSObject
                    ])
                }
            }
        }
        //        }
    }
    
    func moveToPaymentScreen() {
        let story = UIStoryboard(name: "Login", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController") as! SubscriptionViewController
        screen.iscomingFromSubscription = true
        screen.SelectedPackagemodel = package
        self.navigationController?.pushViewController(screen, animated: true)
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
        
    }
    
    @IBAction func appleLoginButtonAction(_ sender: Any) {
        Globals.loadTime = Date().currentTimeMillis()
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    @IBAction func googleLoginButtonAction(_ sender: Any) {
        Globals.loadTime = Date().currentTimeMillis()
        googleLogin()
    }
    
    @IBAction func FbLoginButtonAction(_ sender: Any) {
        Globals.loadTime = Date().currentTimeMillis()
        facebookLogin()
    }
    
    @IBAction func forgotPasswordButtonAction(_ sender: UIButton) {
        
        sender.isEnabled = false
                   
        defer {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
        sender.isEnabled = true
        }
        }
        if self.email.count > 0 {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "ForrgotPasswordViewController") as! ForrgotPasswordViewController
            vc.email = self.email
            vc.isComingFromSubscription = self.isComingFromSubscription
            self.navigationController?.pushViewController(vc, animated: true)
        }
        else {
            
        }
    }
    
    @IBAction func editEmailButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func dOBButtonAction(_ sender: Any) {
        DatePickerDialog().show("Choose Date of Birth", doneButtonTitle: "OK", cancelButtonTitle: "CANCEL", datePickerMode: .date) { date in
            if let dt = date {
                let formatter = DateFormatter()
                formatter.dateFormat = "MM/dd/yyyy"
                self.dOBTextField.text = formatter.string(from: dt)
            }
        }
    }
    
    @IBAction func passwordEyeButtonAction(_ sender: Any) {
        if let config = Globals.appConfig?.Form.first?.signin{
            if config.email_login.is_allow == 1{
                if eyeButton.isSelected {
                    eyeButton.isSelected = false
                    let image = self.showDefaultIconOfUser(path: config.email_login.invisible_ios ?? "") { image in
                        DispatchQueue.main.async {
                            self.eyeButton.setImage(UIImage(named: "eye-closed"), for: .normal)
                            //                            self.eyeButton.setImage(image, for: .normal)
                            self.passwordTextField.isSecureTextEntry = true
                        }
                    }
                    
                }else {
                    eyeButton.isSelected = true
                    let image = self.showDefaultIconOfUser(path: config.email_login.invisible_ios ?? "") { image in
                        DispatchQueue.main.async {
                            self.eyeButton.setImage(UIImage(named: "eye-on"), for: .normal)
                            //                            self.eyeButton.setImage(image, for: .normal)
                            self.passwordTextField.isSecureTextEntry = false
                        }
                    }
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
    
    
    //    func showDefaultIconOfUser(path : String) -> UIImage{
    //
    //    }
    
}
extension EmailLoginViewController: ASAuthorizationControllerDelegate {
    
    // ASAuthorizationControllerDelegate function for authorization failed
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        
        print(error.localizedDescription)
        
    }
    
    // ASAuthorizationControllerDelegate function for successful authorization
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            
            if let credentails = KeychainHelper.saveAppleCredential(appleIDCredential, key: appleIDCredential.user) {
                
                LoginRequest().hitAppleLoginRequest(userId : appleIDCredential.user, email: credentails.email, isComingFromSubscription: isComingFromSubscription){ (response) in
                    guard let resp = response else{return}
                    //                    let userData = NSKeyedArchiver.archivedData(withRootObject: resp)
                    //                    UserDefaults.standard.set(userData, forKey: "userData")
                    //                    UserDefaults.standard.set(true, forKey: "isAgeGroup18")
                    //
                    //                    DispatchQueue.main.async {
                    //                        SceneDelegate.getSceneDelegate().showDashboard()
                    //                    }
                }
            }
            else {
                Utils.showAlert(message: "Unable to fetch account detail.\nPlease go to iPhone Settings > Apple ID > Password & Security > App Using Apple ID > MASTII App. Then click on Stop Using Apple ID. Then retry Apple Login.", completion: nil)
            }
        } else if let passwordCredential = authorization.credential as? ASPasswordCredential {
            
            let appleUsername = passwordCredential.user
            let applePassword = passwordCredential.password
        }
        
    }
    
}
extension EmailLoginViewController: ASAuthorizationControllerPresentationContextProviding {
    
    //For present window
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        
        return self.view.window!
        
    }
    
}
extension EmailLoginViewController {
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
                    if let result = result as? NSDictionary{
                        print("Fetched Result: \(result)")
                        
                        let fbanalyticsManager = AnalyticsManager.shared
                        fbanalyticsManager.logFbEvent(eventId: "fb_mobile_complete_registration", parameters: [
                            "user-Id": "\(Globals.loggedInUser?.id ?? 0)",
                            "Device": "ios" as NSObject
                            
                        ])
                        
                        LoginRequest().hitFacebookLoginRequest(userData : result,isComingFromSubscription: self?.isComingFromSubscription ?? false){ (response) in
                            guard let resp = response else{return}
                            let dimensions = ["signin-type" : "Social"]
                            let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                            let values = ["loadtimes" : NSNumber(value: loadtime)]
//                            GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                            //                            let userData = NSKeyedArchiver.archivedData(withRootObject: resp)
                            //                            UserDefaults.standard.set(userData, forKey: "userData")
                            //                            UserDefaults.standard.set(true, forKey: "isAgeGroup18")
                            //
                            //                            Globals.loggedInUser = response
                            //
                            //                            DispatchQueue.main.async {
                            //                                SceneDelegate.getSceneDelegate().showDashboard()
                            //                            }
                        }
                    }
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
                    vc?.isComingFromSubscription = self?.isComingFromSubscription ?? false
                    vc?.package = self?.package
                    self?.navigationController?.pushViewController(vc!, animated: true)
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
                print(Globals.loggedInUser?.image)
                if let email = result.user.profile?.email
                {
                    let name = NameDetail(firstName: user.profile?.givenName, lastName: user.profile?.familyName)
                    print(name)
                    self.lookUp(emailId: email, name: name,  signUpType: .google, alreadyLoginAction: {
                        LoginRequest().hitSocialLoginRequest(user : user,isComingFromSubscription: self.isComingFromSubscription){ (response) in
                            guard response != nil else{return}
                            Globals.loggedInUser = response
                            Globals.loggedInUser?.image = result.user.profile?.imageURL(withDimension: 120)?.absoluteString ?? ""
                            
                            print(Globals.loggedInUser?.image)
                            
                            DispatchQueue.main.async {
                                let dimensions = ["signin-type" : "Social"]
                                let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                let values = ["loadtimes" : NSNumber(value: loadtime)]
//                                GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                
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
                     //           AnalyticsHandler.trackMoEngageEvent(eventName: "LogIn_Status", attributes: logInAttributes)
                                
                                SceneDelegate.getSceneDelegate().showDashboard()
                            }
                        }
                    })
                }
            }
        
    }
    
    func showSocialIconOfUser(path : String, name: String, vc: EmailLoginViewController) {
        
        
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
extension Date {
    //    var age: Int {
    //        return Calendar.current.dateComponents([.year], from: self, to: Date()).year!
    //    }
}

extension EmailLoginViewController: UITextFieldDelegate{
    
    func textFieldDidEndEditing(_ textField: UITextField, reason: UITextField.DidEndEditingReason) {
        if textField == emailTextField{
            if textField.text?.count == 0{
                self.emailErrorLabel.isHidden = false
                self.emailErrorLabel.text = "Please enter email"
            } else {
                if !((textField.text)?.isValidEmail ?? false){
                    self.emailErrorLabel.isHidden = false
                    self.emailErrorLabel.text = "Please enter valid email"
                }else{
                    self.emailErrorLabel.isHidden = true
                }
            }
            
        }else if textField == passwordTextField{
            if textField.text?.count == 0{
                self.passwordErrorLabel.isHidden = false
                self.passwordErrorLabel.text = "Please enter password"
            }else{
                self.passwordErrorLabel.isHidden = true
            }
        }
    }
    
}

