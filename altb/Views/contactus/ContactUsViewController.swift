//
//  ContactUsViewController.swift
//
//  Created by Raju Panwar on 27/9/22.
//

import UIKit
import PhotosUI
import Deviice
import CoreTelephony
//import ELCImagePickerController


class ContactUsViewController: UIViewController {
    
    @IBOutlet weak var viewFAQs: UIView!
    @IBOutlet weak var viewContactUs: UIView!
    @IBOutlet weak var tableViewFAQ: UITableView!
    @IBOutlet weak var sideMenuBtn: UIBarButtonItem!
    @IBOutlet weak var topMenuBG: UIView!
    
    @IBOutlet weak var newEmailView: UIView!
    @IBOutlet weak var activityIndicatorView: UIActivityIndicatorView!
    @IBOutlet weak var bgSelectQuery: UIView!
    @IBOutlet weak var bgPaymentMode: UIView!
    @IBOutlet weak var buttonSelectQuery: UIButton!
    @IBOutlet weak var buttonPaymentMode: UIButton!
    
    @IBOutlet weak var newTxtEmail: UITextField!
    @IBOutlet weak var txtFieldEnterEmail: UITextField!
    @IBOutlet weak var dropIcon: UIImageView!
    
    @IBOutlet weak var contactBottomView: UIView!
    @IBOutlet weak var labelHeader: UILabel!
    
    @IBOutlet weak var buttonAttach: UIButton!
    @IBOutlet weak var buttonSubmit: UIButton!
    @IBOutlet weak var textViewQuestion: UITextView!
    @IBOutlet weak var labelStartTyping: UILabel!
    @IBOutlet weak var labelCharacterCount: UILabel!
    @IBOutlet weak var labelQuestion: UILabel!
    @IBOutlet weak var labelDisclaimer: UILabel!
    
    @IBOutlet weak var bgOtherPaymentMode: UIView!
    @IBOutlet weak var buttonOtherPaymentMode: UIButton!
    
    @IBOutlet weak var contactUsBottomConstraints : NSLayoutConstraint!
    @IBOutlet weak var imageAttachedHeightConstraints : NSLayoutConstraint!
    var permission = PermissionScreenConstants()
    var params = [[String: Any]]()
    var submitData = ContactUsDataModel()
    
    var selectedImages = [UIImage]()
    var selectedImageUrls = [String]()
    var selectedImageUrl : URL?
    var imagePicker = UIImagePickerController()
    var isParentView = true
    
    let dropDown = DropDown()
    
    var fAQConfig = FAQConfig()
    var parentfAQConfig = [FAQConfig?]()
    var expendedIndicies = Array<Int>()
    
    private var paymentMode = ""
    private var queryType = ""
    private var question = ""
    var isParentContactusView = true
    private var otherPaymentMode = ""
    var base64String = [String]()
    
    
    
    //    private var paymentMode = ""
    
    let codeSegmented = CustomSegmentedControl()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.activityIndicatorView.isHidden = true
        
        if let config = Globals.appConfig?.Form.first?.contactus{
            self.labelCharacterCount.text = "0/\(config.payment_subscription.question.word_limit)"
        }
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "Contact Us")
        
        buttonAttach.layer.cornerRadius = 7
        buttonSubmit.layer.cornerRadius = 7
        textViewQuestion.layer.cornerRadius = 10
        bgSelectQuery.layer.cornerRadius = 7
        bgPaymentMode.layer.cornerRadius = 7
        newEmailView.layer.cornerRadius = 7
        
        imageAttachedHeightConstraints.constant = 0
        
        self.txtFieldEnterEmail.isHidden = true
        self.txtFieldEnterEmail.setLeftPaddingPoints(25)
        self.newTxtEmail.setLeftPaddingPoints(25)
        self.buttonPaymentMode.isHidden = false
        self.contactBottomView.isHidden = true
        
        viewFAQs.isHidden = false
        viewContactUs.isHidden = true
        view.bringSubviewToFront(viewFAQs)
        
        
        codeSegmented.backgroundColor = .clear
        codeSegmented.delegate = self
        topMenuBG.addSubview(codeSegmented)
        DispatchQueue.main.async {
            self.codeSegmented.frame = CGRect(x: 0, y: 0, width: self.topMenuBG.frame.width, height: self.topMenuBG.frame.height - 2)
            
            self.codeSegmented.setButtonTitles(buttonTitles: ["FAQS","Contact Us"])
        }
        
        tableViewFAQ.register(UINib(nibName: "FAQsTableCell", bundle: nil), forCellReuseIdentifier: "FAQsTableCell")
        
        tableViewFAQ.register(UINib(nibName: "FAQTableViewCell", bundle: nil), forCellReuseIdentifier: "FAQTableViewCell")
        
        
        DispatchQueue.main.async {
            
            if let config = Globals.appConfig?.Form.first?.contactus {
                //                print(config.other.attach_screenshot.placeholder)
                if config.heading2.is_allow != 0{
                    self.labelHeader.text = config.heading2.text
                }
                self.buttonAttach.setTitle(config.other.attach_screenshot.placeholder, for: .normal)
                self.labelQuestion.text = config.other.question.placeholder
                self.labelDisclaimer.text = config.other.disclaimer.text
                if config.other.is_allow != 0{
                    self.buttonPaymentMode.setTitle(config.other.text, for: .normal)
                }
                if config.payment_subscription.is_allow != 0{
                    self.buttonSelectQuery.setTitle(config.payment_subscription.text, for: .normal)
                }
            }
        }
        var frame = CGRect.zero
        frame.size.height = .leastNormalMagnitude
        tableViewFAQ.tableHeaderView = UIView(frame: frame)
        let customBackButton = UIBarButtonItem(image: UIImage(named: "ic_back") , style: .plain, target: self, action: #selector(back(sender:)))
        customBackButton.imageInsets = UIEdgeInsets(top: 2, left: -8, bottom: 0, right: 0)
        navigationItem.leftBarButtonItem = customBackButton
        
        if Globals.isloggedIn{
            if let email = Globals.loggedInUser?.email{
                self.txtFieldEnterEmail.text = email
                self.newTxtEmail.text = email
            }
        }
    }
    
    
    
    @objc func back(sender: UIBarButtonItem) {
        if self.codeSegmented.selectedIndex == 0{
            if isParentView == false {
                isParentView = true
                self.prepareFAQList(indx: 0)
            }else{
                self.navigationController?.popViewController(animated: true)
            }
        }else {
            if isParentContactusView == false{
                self.newEmailView.isHidden = true
                isParentContactusView = true
                self.contactBottomView.isHidden = true
                self.prepareContactUsList()
            }else{
                self.navigationController?.popViewController(animated: true)
            }
        }
        if !bgOtherPaymentMode.isHidden{
            bgOtherPaymentMode.isHidden = true
        }
        
    }
    
    @IBAction func buttonOtherPaymentAction(_ sender: Any) {
        if permission.optionSelected == "Payment"{
            if let config = Globals.appConfig?.Form.first?.contactus {
                if config.payment_subscription.other_payment_dropdown.is_allow != 0{
                    self.buttonOtherPaymentMode.setTitle(config.payment_subscription.other_payment_dropdown.placeholder, for: .normal)
                }
//                let list = config.payment_subscription.other_payment_dropdown.values.map{$0.text}
//                displayDropDown(options: list, buttonView: buttonOtherPaymentMode, paymentMode: true)
            }
        }
    }
    
    func prepareContactUsList(){
        DispatchQueue.main.async {
            
            if let config = Globals.appConfig?.Form.first?.contactus {
                //                print(config.other.attach_screenshot.placeholder)
                if config.heading2.is_allow != 0{
                    self.labelHeader.text = config.heading2.text
                }
                self.buttonAttach.setTitle(config.other.attach_screenshot.placeholder, for: .normal)
                self.labelQuestion.text = config.other.question.placeholder
                self.labelDisclaimer.text = config.other.disclaimer.text
                if config.other.is_allow != 0{
                    self.buttonPaymentMode.setTitle(config.other.text, for: .normal)
                }
                if config.payment_subscription.is_allow != 0{
                    self.buttonSelectQuery.setTitle(config.payment_subscription.text, for: .normal)
                }
                self.dropIcon.isHidden = false
                self.buttonPaymentMode.isHidden = false
                self.txtFieldEnterEmail.isHidden = true
                self.permission.optionSelected = ""
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.prepareFAQList(indx: 0)
    }
    
    @IBAction func selectQuery(_ button : UIButton) {
        if permission.optionSelected != "Other"{
            if Globals.isloggedIn == false
            {
                Utils.showMessagePop(message: "", type: 0)
                
                return
            }else{
                if permission.optionSelected == ""{
                    if let config = Globals.appConfig?.Form.first?.contactus {
                        if config.payment_subscription.payment_dropdown.is_allow != 0{
                            self.buttonPaymentMode.setTitle(config.payment_subscription.payment_dropdown.placeholder, for: .normal)
                        }
                        if config.payment_subscription.query_dropdown.is_allow != 0{
                            self.buttonSelectQuery.setTitle(config.payment_subscription.query_dropdown.placeholder, for: .normal)
                        }
                        self.labelHeader.text = config.payment_subscription.text
                        self.labelHeader.textAlignment = .left
                        
                        self.newEmailView.isHidden = false
                        self.newTxtEmail.textColor = .white
                        self.newTxtEmail.attributedPlaceholder = NSAttributedString(
                            string: "  \(config.other.email.placeholder)",
                            attributes: [NSAttributedString.Key.foregroundColor: UIColor.white]
                        )
                    }
                    permission.optionSelected = "Payment"
                    self.contactBottomView.isHidden = false
                    self.isParentContactusView = false
                }else if permission.optionSelected == "Payment"{
                    if let config = Globals.appConfig?.Form.first?.contactus {
//                        let list = config.payment_subscription.query_dropdown.dropdown.values.map{$0.text}
//                        displayDropDown(options: list, buttonView: buttonSelectQuery, paymentMode: false)
                    }
                }else if permission.optionSelected == "Other"{
                    if let config = Globals.appConfig?.Form.first?.contactus {
                        let list = config.other.query_dropdown.dropdown.values.map{$0.text}
                        displayDropDown(options: list, buttonView: buttonSelectQuery, paymentMode: true)
                    }
                }
            }
        }else{
            if let config = Globals.appConfig?.Form.first?.contactus {
                let list = config.other.query_dropdown.dropdown.values.map{$0.text}
                displayDropDown(options: list, buttonView: buttonSelectQuery, paymentMode: true)
            }
        }
        
        self.view.endEditing(true)
        //        let list = [
        //            "Not able to logxin",
        //            "My credentials are not working",
        //            "I am not able to subscribe my account",
        //            "My balance is deducted but subscription is failed.",
        //            "Not able to upgrade."
        //        ]
        
    }
    
    @IBAction func selectPaymentMode(_ button : UIButton) {
        
        //        if Globals.isloggedIn == false
        //        {
        //            Utils.showMessagePop(message: "", type: 0)
        //
        //            return
        //        }
        
        
        
        if permission.optionSelected == ""{
            permission.optionSelected = "Other"
            if let config = Globals.appConfig?.Form.first?.contactus {
                if config.other.email.is_allow != 0{
                    self.dropIcon.isHidden = true
                    self.buttonPaymentMode.isHidden = true
                    self.txtFieldEnterEmail.isHidden = false
                    self.txtFieldEnterEmail.textColor = .white
                    self.txtFieldEnterEmail.attributedPlaceholder = NSAttributedString(
                        string: "  \(config.other.email.placeholder)",
                        attributes: [NSAttributedString.Key.foregroundColor: UIColor.white]
                    )
                }
                if Globals.isloggedIn{
                    if let email = Globals.loggedInUser?.email{
                        self.txtFieldEnterEmail.text = email
                        self.newTxtEmail.text = email

                    }
                    if Globals.loggedInUser?.email == "" {
                        if let user_email = Globals.loggedInUser?.email
                        {
                            Globals.loggedInUser?.email = self.txtFieldEnterEmail.text ?? ""
                        }
                    }
                }
                if config.other.query_dropdown.is_allow != 0{
                    self.buttonSelectQuery.setTitle(config.other.query_dropdown.placeholder, for: .normal)
                }
                self.labelHeader.text = config.other.text
                self.labelHeader.textAlignment = .left
            }
            self.contactBottomView.isHidden = false
            self.isParentContactusView = false
        }else if permission.optionSelected == "Payment"{
            if let config = Globals.appConfig?.Form.first?.contactus {
//                let list = config.payment_subscription.payment_dropdown.dropdown.values.map{$0.text}
//                displayDropDown(options: list, buttonView: buttonPaymentMode, paymentMode: true)
            }
        }
        
        self.view.endEditing(true)
        //        let list = [
        //            "UPI",
        //            "Net banking",
        //            "Debit card",
        //            "Credit card",
        //            "Amazon pay"
        //        ]
        //        if permission.optionSelected == "Payment"{
        //
        //        }
    }
    
    func displayDropDown(options: Array<String>, buttonView : UIButton, paymentMode: Bool) {
        
        dropDown.dataSource = options
        dropDown.anchorView = buttonView // UIView or UIBarButtonItem
        dropDown.topOffset = CGPoint(x: 0, y:(buttonView.bounds.height))
        dropDown.bottomOffset = CGPoint(x: 0, y:(buttonView.bounds.height + 2))
        dropDown.width = buttonView.bounds.width
        dropDown.cellHeight = 35
        
        dropDown.backgroundColor = .darkGray
        dropDown.textColor = .white
        dropDown.dimmedBackgroundColor = UIColor(white: 0, alpha: 0.5)
        
        
        dropDown.selectionAction = { (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            if ( paymentMode ) {
                self.paymentMode = item
                
            }
            else {
                self.queryType = item
            }
            if options.count > 1 && options.contains("Other"){
                if item == options[options.count-1]{
                    self.bgOtherPaymentMode.isHidden = false
                    self.otherPaymentMode = item
                    if let config = Globals.appConfig?.Form.first?.contactus {
                        if config.payment_subscription.other_payment_dropdown.is_allow != 0{
                            self.buttonOtherPaymentMode.setTitle(config.payment_subscription.other_payment_dropdown.placeholder, for: .normal)
                        }
                    }
                }else{
                    self.bgOtherPaymentMode.isHidden = true
                }
            }
            buttonView.setTitle(item, for: .normal)
            
        }
        dropDown.show()
    }
    
    
    @IBAction func attachScreenshot(_ button : UIButton) {
        //        if Globals.isloggedIn == false
        //        {
        //            Utils.showMessagePop(message: "", type: 0)
        //
        //            return
        //        }
        self.view.endEditing(true)
        PHPhotoLibrary.requestAuthorization { (status) in
            if (status == .authorized) {
                DispatchQueue.main.async {
                    self.setPicture()
                }
            }
            else if (status == .denied) {
                // Photo library access denied, prompt the user to go to settings
                self.showSettingsAlert()
            }
            else{
               
           }
        }
    }
    func showSettingsAlert() {
        let alertController = UIAlertController(
            title: "Photo Library Access Denied",
            message: "Please go to Settings and enable access to the Photo Library for this app.",
            preferredStyle: .alert
        )

        let settingsAction = UIAlertAction(title: "Settings", style: .default) { (action) in
            if let appSettings = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(appSettings, options: [:], completionHandler: nil)
            }
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)

        alertController.addAction(settingsAction)
        alertController.addAction(cancelAction)

        DispatchQueue.main.async {
            self.present(alertController, animated: true, completion: nil)
        }
    }


    func formSubmissionParamData(){
        let conditionMirror = Mirror(reflecting: self.submitData)
        
        for (key, value) in conditionMirror.children{
            if key != "attached_screen_shot"{
                let data = ["key": key!, "value": value, "type": "text"]
                params.append(data)
            }else{
                if (value as? [String])?.count ?? 0 > 0{
                    for val in (value as! [String]){
                        let data = ["key": "\(key!)[]", "src": val, "type": "file"]
                        params.append(data)
                    }
                }
            }
        }
        print(params)
    }
    
    
    func newContactUsParams() -> [String: Any] {
        var createTicketFields = [String: Any]()
        
        var email = ""
        var description = ""
        var carrierName = ""
        
        let networkInfo = CTTelephonyNetworkInfo()
        if let carrier = networkInfo.serviceSubscriberCellularProviders?.values.first?.carrierName {
            print("Carrier Name: \(carrier)")
            carrierName = carrier
        }
        
        // Replace with your logic for email, description, and carrierName
        
        if let emailText = self.txtFieldEnterEmail.text, !emailText.isEmpty, AppHelper.isValidEmail(email: emailText) {
            email = emailText
        } else if let newEmailText = self.newTxtEmail.text, !newEmailText.isEmpty, AppHelper.isValidEmail(email: newEmailText) {
                email = newEmailText
        } else if let loggedInUser = Globals.loggedInUser, loggedInUser.login_type == "email" || loggedInUser.login_type == "social" {
            email = loggedInUser.email 
        }
        
        if let descriptionText = self.textViewQuestion.text {
            description = descriptionText
        }
        
        var query_type = "Payment Or Subscription Query"  // Replace with your logic
        var sub_query_type = "Payment Or Subscription Query"  // Replace with your logic
        var other_payment_gateway = self.otherPaymentMode
        
        if self.permission.optionSelected == "Other" {
            query_type = "Other Query"
            sub_query_type = "Other Query"
            other_payment_gateway = ""
        }
        if let title = self.buttonSelectQuery.title(for: .normal) {
            print("Button title: \(title)")
            createTicketFields["subject"] = title  // Replace with your logic
        } else {
            createTicketFields["subject"] = self.paymentMode  // Replace with your logic
        }
//        if let phone = Globals.loggedInUser?.contact_no {
//            if phone.count > 0 {
//                let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
//
//                createTicketFields["contact_no"] = "for \(userName)"
//            }
//        }
        
        if self.paymentMode == self.buttonSelectQuery.title(for: .normal) {
            if Globals.loggedInUser?.contact_no != "" {
                createTicketFields["description"] = "\(description)"
            }
            else {
                createTicketFields["description"] = "\(description)"
            }
        }
        else {
            if Globals.loggedInUser?.contact_no != "" {
                createTicketFields["description"] = "\(description)"
            }
            else {
                createTicketFields["description"] = "\(description)"
            }
        }
        createTicketFields["email"] = email
        createTicketFields["status"] = 2
        createTicketFields["priority"] = 1
        
        let version = Bundle.main.infoDictionary!["CFBundleShortVersionString"] as? String
        let build = Bundle.main.object(forInfoDictionaryKey: kCFBundleVersionKey as String) as? String
        let appVersion = "\(version ?? "") (\(build ?? ""))" as AnyObject
        let appName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        let mobile_OS_Version = UIDevice.current.systemVersion
        let timeZone : String? = NSTimeZone.local.abbreviation() ?? ""

        let customDictionary:[String:Any] = ["user_platform"           : "iOS",
                                             "app_version"             : appVersion,
                                             "app_name"                : appName,
                                             "contact_no"              : "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")",
                                             "device_make"             : "Apple",
                                             "mobile_os_version"       : mobile_OS_Version,
                                             "device_model"            : Deviice.current.model,
                                             "account_type"            : Globals.isSubscribe ? "Subscribed" : "Anonymous",
                                             "mobile_carrier_nametype" : carrierName,
                                             "user_timezone"           : timeZone ?? "",
                                             "input"                   : "1",
                                             "query_type"          : sub_query_type,
                                             "web_browser_name"        : "",
                                             "web_browser_version"     : "",
                                             "payment_gateway"         : self.paymentMode,
                                             "other_payment_gateway"   : other_payment_gateway,
                                             "query_sub_type"          : queryType
        ]
        createTicketFields["custom_fields"] = customDictionary

        
        var attachmentsData: [Data] = []

        for image in self.selectedImages {
            if let imageData = image.jpegData(compressionQuality: 0.5) {
                attachmentsData.append(imageData)
            }
        }

        createTicketFields["attached_screen_shot[]"] = attachmentsData
        return createTicketFields
    }
    
    
    @IBAction func submitContactUs(_ button : UIButton) {
        if permission.optionSelected != "Other" {
            if Globals.isloggedIn == false
            {
                Utils.showMessagePop(message: "", type: 0)
                return
            }
        }
        
//        if let email = Globals.loggedInUser?.email, !email.isEmpty {
//            // If the loggedInUser email is not empty, set all three values to it
//            self.txtFieldEnterEmail.text = email
//            newTxtEmail.text = email
////            Globals.loggedInUser?.email = email
//        } else if let newEmail = newTxtEmail.text, !newEmail.isEmpty {
//            // If newTxtEmail.text has a value, set all three values to it
//            self.txtFieldEnterEmail.text = newEmail
//            newTxtEmail.text = newEmail
////            Globals.loggedInUser?.email = newEmail
//        } else if let enteredEmail = txtFieldEnterEmail.text, !enteredEmail.isEmpty {
//            // If txtFieldEnterEmail.text has a value, set all three values to it
//            newTxtEmail.text = enteredEmail
//            self.txtFieldEnterEmail.text = enteredEmail
////            Globals.loggedInUser?.email = enteredEmail
//        }
//        else if txtFieldEnterEmail.text?.isValidEmail == false && newTxtEmail.text?.isValidEmail == false{
//            self.txtFieldEnterEmail.text = ""
//            self.newTxtEmail.text = ""
//            Utils.showAlert(message: "Please add valid email id", completion: nil)
//            return
//        }
//        else{
//            self.txtFieldEnterEmail.text = ""
//            self.newTxtEmail.text = ""
//            Utils.showAlert(message: "Please add email id", completion: nil)
//            return
//        }


        self.view.endEditing(true)
        
        for image in self.selectedImages {
            if let data = image.jpegData(compressionQuality: 0.5) {
                
                base64String.append(data.base64EncodedString(options: .lineLength64Characters))
            }
        }
        //        txtFieldEnterEmail
        if permission.optionSelected == "Other"{
            question = textViewQuestion.text
            if (self.paymentMode.isEmpty ) {
                Utils.showAlert(message: "Select your queries.", completion: nil)
            }else {
                if let user = Globals.loggedInUser {
                    if (txtFieldEnterEmail.text?.count ?? 0 > 0){
                        if AppHelper.isValidEmail(email: txtFieldEnterEmail.text ?? "") || AppHelper.isValidEmail(email: newTxtEmail.text ?? ""){
                            if (self.selectedImageUrls.count > 0) {
                                submitData = ContactUsDataModel(account_type: "anonymous", attached_screen_shot: self.selectedImageUrls, app_version: Bundle.main.appVersionShort, payment_gateway: queryType, subject: paymentMode, user_platform: "iOS", web_browser_render_engine: "", description: textViewQuestion.text, query_type: "Other Query", priority: "1", query_sub_type: "Other Query", user_timezone: "\(Calendar.current.timeZone)", app_name: "MASTII", input: "1", web_browser_version: "", web_browser_name: "", web_browser_feature_silverlight: "", web_browser_language: "", web_browser_cookies: "", other_payment_gateway: "", email: txtFieldEnterEmail.text ?? "", status: "2")
                                self.formSubmissionParamData()
                                
                                DispatchQueue.main.async {
                                    //                                                            DispatchQueue.main.async {
                                    //                                                                self.view.bringSubviewToFront(self.activityIndicatorView)
                                    self.buttonSubmit.isUserInteractionEnabled = false
                                    self.activityIndicatorView.isHidden = false
                                    
                                    self.activityIndicatorView.startAnimating()
                                    //                                                            }
                                    let joinedBase64String = self.base64String.joined(separator: ", ") // Use an appropriate separator
                                    
                                    Utils.sendFreshDestSupport(email: user.email, query: self.queryType, subQuery: self.paymentMode, desc: self.question, file: self.selectedImages, parameters: self.newContactUsParams()) { success in
                                        if success{
                                            DispatchQueue.main.async {
                                                self.buttonSubmit.isUserInteractionEnabled = true

                                                self.activityIndicatorView.stopAnimating()
                                                let story = UIStoryboard(name: "Login", bundle: nil)
                                                if let vc = story.instantiateViewController(withIdentifier: "ContactResponseViewController") as? ContactResponseViewController {
                                                    vc.modalPresentationStyle = .overCurrentContext
                                                    vc.modalTransitionStyle = .crossDissolve
                                                    vc.popupType = "contact_us_success"
                                                    
                                                    UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                                        
                                                        print("testing...")
                                                    })
                                                }
                                            }
                                        }else{
                                            Utils.showAlert(message: "Something went wrong.", completion: nil)
                                        }
                                    }
                                    self.sendQuariesToOurServer()
                                }
                            }else{
                                Utils.showAlert(message: "Please Attach screenshot", completion: nil)
                            }
                        }else{
                            self.txtFieldEnterEmail.text = ""
                            self.newTxtEmail.text = ""
                            Utils.showAlert(message: "Please enter valid Email", completion: nil)
                        }
                    }else{
                        self.txtFieldEnterEmail.text = ""
                        self.newTxtEmail.text = ""
                        Utils.showAlert(message: "Please enter Email", completion: nil)
                    }
                }else{
                    if (txtFieldEnterEmail.text?.count ?? 0 > 0){
                        if AppHelper.isValidEmail(email: txtFieldEnterEmail.text ?? "") || AppHelper.isValidEmail(email: newTxtEmail.text ?? ""){
                            if (self.selectedImageUrls.count > 0) {
                                submitData = ContactUsDataModel(account_type: "anonymous", attached_screen_shot: self.selectedImageUrls, app_version: Bundle.main.appVersionShort, payment_gateway: queryType, subject: paymentMode, user_platform: "iOS", web_browser_render_engine: "", description: textViewQuestion.text, query_type: "Other Query", priority: "1", query_sub_type: "Other Query", user_timezone: "\(Calendar.current.timeZone)", app_name: "MASTII", input: "1", web_browser_version: "", web_browser_name: "", web_browser_feature_silverlight: "", web_browser_language: "", web_browser_cookies: "", other_payment_gateway: "", email: txtFieldEnterEmail.text ?? "", status: "2")
                                self.formSubmissionParamData()
                                
                                DispatchQueue.main.async {
                                    DispatchQueue.main.async {
                                        self.activityIndicatorView.isHidden = false
                                        self.activityIndicatorView.startAnimating()
                                    }
                                    self.buttonSubmit.isUserInteractionEnabled = false

                                    //                                                            DispatchQueue.main.async {
                                    //                                                                self.view.bringSubviewToFront(self.activityIndicatorView)
                                    self.activityIndicatorView.isHidden = false
                                    self.activityIndicatorView.startAnimating()
                                    //                                                            }
                                    let joinedBase64String = self.base64String.joined(separator: ", ") // Use an appropriate separator
                                    Utils.sendFreshDestSupport(email: self.txtFieldEnterEmail.text ?? "", query: self.queryType, subQuery: self.paymentMode, desc: self.question, file: self.selectedImages ,parameters: self.newContactUsParams()) { success in
                                        if success{
                                            DispatchQueue.main.async {
                                                self.buttonSubmit.isUserInteractionEnabled = true

                                                self.activityIndicatorView.stopAnimating()
                                                
                                                let story = UIStoryboard(name: "Login", bundle: nil)
                                                if let vc = story.instantiateViewController(withIdentifier: "ContactResponseViewController") as? ContactResponseViewController {
                                                    vc.modalPresentationStyle = .overCurrentContext
                                                    vc.modalTransitionStyle = .crossDissolve
                                                    vc.popupType = "contact_us_success"
                                                    
                                                    UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                                        
                                                        print("testing...")
                                                    })
                                                }
                                            }
                                        }else{
                                            Utils.showAlert(message: "Something went wrong.", completion: nil)
                                        }
                                    }
                                }
                                
                                //                    DispatchQueue.global().async {
                                //                        {
                                //
                                //                            Utils.sendFreshDestSupport(email: self.txtFieldEnterEmail.text ?? "", query: self.queryType, subQuery: self.paymentMode, desc: self.question, file: self.selectedImageUrl?.absoluteString ?? "")
                                //
                                //                            HomeRequest().sendContactUs(payment_mode: self.paymentMode, query_type: self.queryType, question: self.question, email: user.email, uid: "\(user.id)", pic: base64String) { (bool, error) in
                                //
                                //                                if let e = error {
                                //                                    Utils.showAlert(message: e, completion: nil)
                                //                                }
                                //                                else if ( bool ) {
                                //
                                //                                    Utils.showMessagePop(message: "Feedback submitted successfully", type: 2)
                                //                                    if let config = Globals.appConfig?.Form.first?.contactus {
                                //
                                //                                        DispatchQueue.main.async {
                                //
                                //                                            self.buttonPaymentMode.setTitle(config.payment_subscription.payment_dropdown.placeholder, for: .normal)
                                //
                                //                                            self.buttonSelectQuery.setTitle(config.payment_subscription.query_dropdown.placeholder, for: .normal)
                                //                                            self.selectedImages = [UIImage]()
                                //                                            self.imageAttachedHeightConstraints.constant = 0
                                //                                            if self.permission.optionSelected == "Other"{
                                //                                                self.labelCharacterCount.text = "0 / \(config.other.question.word_limit)"
                                //                                            }else if self.permission.optionSelected == "Payment"{
                                //                                                self.labelCharacterCount.text = "0 / \(config.payment_subscription.question.word_limit)"
                                //                                            }
                                //                                            self.labelStartTyping.text = "Start to write"
                                //                                            self.textViewQuestion.text = ""
                                //                                            self.paymentMode = ""
                                //                                            self.queryType = ""
                                //                                            self.question = ""
                                //                                        }
                                //                                    }
                                //                                }
                                //                         }
                                //                        }
                                //
                            }else{
                                Utils.showAlert(message: "Please Attach screenshot", completion: nil)
                            }
                        }else{
                            self.txtFieldEnterEmail.text = ""
                            self.newTxtEmail.text = ""
                            Utils.showAlert(message: "Please enter valid Email", completion: nil)
                        }
                    }else{
                        self.txtFieldEnterEmail.text = ""
                        self.newTxtEmail.text = ""
                        Utils.showAlert(message: "Please enter Email", completion: nil)
                    }
                }
            }
            
        }else{
            question = textViewQuestion.text
            if (self.queryType.isEmpty) {
                Utils.showAlert(message: "Select your queries.", completion: nil)
            }else {
                if let user = Globals.loggedInUser {
                    if (self.paymentMode.isEmpty) {
                        Utils.showAlert(message: "Select Payment Method.", completion: nil)
                    }else{
                        if (newTxtEmail.text?.count ?? 0 > 0){
                            if AppHelper.isValidEmail(email: txtFieldEnterEmail.text ?? "") || AppHelper.isValidEmail(email: newTxtEmail.text ?? ""){
                                if (self.selectedImageUrls.count > 0) {
                                    submitData = ContactUsDataModel(account_type: "anonymous", attached_screen_shot: self.selectedImageUrls, app_version: Bundle.main.appVersionShort, payment_gateway: queryType, subject: paymentMode, user_platform: "iOS", web_browser_render_engine: "", description: textViewQuestion.text, query_type: self.queryType, priority: "1", query_sub_type: "Payment Or Subscription Query", user_timezone: "\(Calendar.current.timeZone)", app_name: "MASTII", input: "1", web_browser_version: "", web_browser_name: "", web_browser_feature_silverlight: "", web_browser_language: "", web_browser_cookies: "", other_payment_gateway: otherPaymentMode, email: newTxtEmail.text ?? "", status: "2")
                                    self.formSubmissionParamData()
                                    
                                    DispatchQueue.main.async {
                                        self.buttonSubmit.isUserInteractionEnabled = false
                                        
                                        //                                                        DispatchQueue.main.async {
                                        //                                                            self.view.bringSubviewToFront(self.activityIndicatorView)
                                        self.activityIndicatorView.isHidden = false
                                        self.activityIndicatorView.startAnimating()
                                        //                                                        }
                                        let joinedBase64String = self.base64String.joined(separator: ", ") // Use an appropriate separator
                                        
                                        Utils.sendFreshDestSupport(email: user.email, query: self.queryType, subQuery: self.paymentMode, desc: self.question, file: self.selectedImages , parameters: self.newContactUsParams()) { success in
                                           
                                            if success{
                                                DispatchQueue.main.async {
                                                    
                                                    self.activityIndicatorView.stopAnimating()
                                                    self.sendQuariesToOurServer()
                                                    self.buttonSubmit.isUserInteractionEnabled = true
                                                    
                                                    let story = UIStoryboard(name: "Login", bundle: nil)
                                                    if let vc = story.instantiateViewController(withIdentifier: "ContactResponseViewController") as? ContactResponseViewController {
                                                        vc.modalPresentationStyle = .overCurrentContext
                                                        vc.modalTransitionStyle = .crossDissolve
                                                        vc.popupType = "contact_us_success"
                                                        
                                                        UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                                            
                                                            print("testing...")
                                                        })
                                                    }
                                                }
                                            }else{
                                                Utils.showAlert(message: "Something went wrong.", completion: nil)
                                            }
                                        }
                                        
                                        //                        HomeRequest().sendContactUs(payment_mode: self.paymentMode, query_type: self.queryType, question: self.question, email: user.email, uid: "\(user.id)", pic: base64String) { (bool, error) in
                                        //
                                        //                            if let e = error {
                                        //                                Utils.showAlert(message: e, completion: nil)
                                        //                            }
                                        //                            else if ( bool ) {
                                        //
                                        //                                Utils.showMessagePop(message: "Feedback submitted successfully", type: 2)
                                        //                                if let config = Globals.appConfig?.Form.first?.contactus {
                                        //
                                        //                                    DispatchQueue.main.async {
                                        //
                                        //                                        self.buttonPaymentMode.setTitle(config.payment_subscription.payment_dropdown.placeholder, for: .normal)
                                        //
                                        //                                        self.buttonSelectQuery.setTitle(config.payment_subscription.query_dropdown.placeholder, for: .normal)
                                        //                                        self.selectedImages = [UIImage]()
                                        //                                        self.imageAttachedHeightConstraints.constant = 0
                                        //                                        if self.permission.optionSelected == "Other"{
                                        //                                            self.labelCharacterCount.text = "0 / \(config.other.question.word_limit)"
                                        //                                        }else if self.permission.optionSelected == "Payment"{
                                        //                                            self.labelCharacterCount.text = "0 / \(config.payment_subscription.question.word_limit)"
                                        //                                        }
                                        //                                        self.labelStartTyping.text = "Start to write"
                                        //                                        self.textViewQuestion.text = ""
                                        //                                        self.paymentMode = ""
                                        //                                        self.queryType = ""
                                        //                                        self.question = ""
                                        //                                    }
                                        //                                }
                                        //                            }
                                        //                     }
                                    }
                                }else{
                                    Utils.showAlert(message: "Please Attach screenshot", completion: nil)
                                }
                            }
                            else{
                                self.txtFieldEnterEmail.text = ""
                                self.newTxtEmail.text = ""
                                Utils.showAlert(message: "Please enter valid Email", completion: nil)
                            }
                        }
                        else{
                            self.txtFieldEnterEmail.text = ""
                            self.newTxtEmail.text = ""
                            Utils.showAlert(message: "Please enter Email", completion: nil)
                        }
                    }
                }
            }
            
        }
    }
    
    func sendQuariesToOurServer(){
        
        var base64String = [String]()
        for image in self.selectedImages {
            if let data = image.jpegData(compressionQuality: 0.5) {
                
                base64String.append(data.base64EncodedString(options: .lineLength64Characters))
            }
        }
        if let user = Globals.loggedInUser {
            HomeRequest().sendContactUs(payment_mode: self.paymentMode, query_type: self.queryType, question: self.question, email: user.email, uid: "\(user.id)", pic: base64String) { (bool, error) in
                
                if let e = error {
                    Utils.showAlert(message: e, completion: nil)
                }
                else if ( bool ) {
                    
                    Utils.showMessagePop(message: "Feedback submitted successfully", type: 2)
                    if let config = Globals.appConfig?.Form.first?.contactus {
                        
                        DispatchQueue.main.async {
                            
                            self.buttonPaymentMode.setTitle(config.payment_subscription.payment_dropdown.placeholder, for: .normal)
                            
                            self.buttonSelectQuery.setTitle(config.payment_subscription.query_dropdown.placeholder, for: .normal)
                            self.selectedImages = [UIImage]()
                            self.imageAttachedHeightConstraints.constant = 0
                            if self.permission.optionSelected == "Other"{
                                self.labelCharacterCount.text = "0 / \(config.other.question.word_limit)"
                            }else if self.permission.optionSelected == "Payment"{
                                self.labelCharacterCount.text = "0 / \(config.payment_subscription.question.word_limit)"
                            }
                            self.labelStartTyping.text = "Start to write"
                            self.textViewQuestion.text = ""
                            self.paymentMode = ""
                            self.queryType = ""
                            self.question = ""
                        }
                    }
                }
            }
        }
    }
    
    func prepareFAQList(indx: Int?) {
        
        if isParentView{
            if let faq = Globals.appInnerConfig?.Form.first?.faq {
                if faq != nil {
                    parentfAQConfig = faq.filter { (faq) -> Bool in
                        faq?.is_allow == 1
                    }
                    DispatchQueue.main.async {
                        self.tableViewFAQ.reloadData()
                    }
                }
            }
            
            
        }else{
            if let faq = Globals.appInnerConfig?.Form.first?.faq[indx ?? 0] {
                if faq != nil {
                    fAQConfig = faq
                    DispatchQueue.main.async {
                        self.tableViewFAQ.reloadData()
                    }
                }
            }
        }
        
        
        
    }
}

extension ContactUsViewController: UITextViewDelegate {
    
    func textViewDidChange(_ textView: UITextView) {
        //        if ( textView.text.count > 0) {
        //            labelStartTyping.text = ""
        //        }
        //        else {
        //            labelStartTyping.text = "Start to write"
        //        }
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        //        if Globals.isloggedIn == false
        //        {
        //            self.view.endEditing(true)
        //            Utils.showMessagePop(message: "", type: 0)
        //
        //            return
        //        }
        labelStartTyping.text = ""
        UIView.animate(withDuration: 0.35) {
            self.contactUsBottomConstraints.constant = 230
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if ( textView.text.count == 0) {
            labelStartTyping.text = "Start to write"
        }
        UIView.animate(withDuration: 0.35) {
            self.contactUsBottomConstraints.constant = 10
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        //        if text.contains(UIPasteboard.general.string ?? "") {
        //            return false
        //        }
        if ( (textView.text.count + text.count ) > 600) {
            return false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let config = Globals.appConfig?.Form.first?.contactus{
                if self.permission.optionSelected == "Payment"{
                    self.labelCharacterCount.text = "\( textView.text.count ) / \(config.payment_subscription.question.word_limit)"
                }else if self.permission.optionSelected == "Other"{
                    self.labelCharacterCount.text = "\( textView.text.count ) / \(config.other.question.word_limit)"
                }
            }
            self.question = textView.text
        }
        //        labelCharacterCount.text = "\( textView.text.count + text.count ) / 600"
        return true
    }
    
    @IBAction func hideKeyboard() {
        self.view.endEditing(true)
    }
}

extension ContactUsViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate, PHPickerViewControllerDelegate {
    
    func setPicture() {
        
        if UIImagePickerController.isSourceTypeAvailable(.photoLibrary){
            var config = PHPickerConfiguration()
            
            if let appConfig = Globals.appConfig?.Form.first?.contactus.payment_subscription.attach_screenshot {
                //print ("no_of_attachment : \(appConfig.no_of_attachment)")
                config.selectionLimit = appConfig.no_of_attachment
            }
            else {
                config.selectionLimit = 1
            }
            config.filter = PHPickerFilter.images
            
            let barApperance = UINavigationBar.appearance()
            barApperance.tintColor = .systemBlue
            let pickerViewController = PHPickerViewController(configuration: config)
            pickerViewController.delegate = self
            self.present(pickerViewController, animated: true, completion: nil)
            //            let imagepicker = UIImagePickerController()
            //            imagepicker.delegate = self
            //            self.present(imagepicker, animated: true)
        }
        
        
        /*if UIImagePickerController.isSourceTypeAvailable(.photoLibrary){
         imagePicker.delegate = self
         imagePicker.sourceType = .photoLibrary
         imagePicker.allowsEditing = false
         imagePicker.navigationBar.isTranslucent = false
         //imagePicker.navigationBar.barTintColor = UIColor.black
         
         
         let barApperance = UINavigationBar.appearance()
         barApperance.tintColor = .systemBlue
         
         present(imagePicker, animated: true, completion: nil)
         }*/
    }

    
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true, completion: nil)
        self.activityIndicatorView.isHidden = false
        self.activityIndicatorView.startAnimating()
        
        for result in results {
            let itemProvider: NSItemProvider = result.itemProvider
            
            if itemProvider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                itemProvider.loadObject(ofClass: UIImage.self) { (object, error) in
                    if let image = object as? UIImage {
                        self.selectedImages.append(image)
                        self.selectedImageUrls.append(contentsOf: ["opop"])
                    }
                    
                    // Check if all results have been processed
                    if self.selectedImages.count == results.count {
                        DispatchQueue.main.async {
                            self.imageAttachedHeightConstraints.constant = 15
                            self.activityIndicatorView.stopAnimating()
                            self.activityIndicatorView.isHidden = true
                        }
                    }
                }
            }
        }
    }




    
    func saveImageLocally(_ remoteURL: URL) -> URL? {
        let fileManager = FileManager.default
        
        do {
            // Example: Save in the Documents directory
            let documentsDirectory = try fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
            
            let localURL = documentsDirectory.appendingPathComponent(remoteURL.lastPathComponent)
            
            if !fileManager.fileExists(atPath: localURL.path) {
                try fileManager.copyItem(at: remoteURL, to: localURL)
            }
            
            return localURL
        } catch {
            print("Error saving image locally: \(error)")
            return nil
        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        if let img = info[.originalImage] as? UIImage {
            
            self.selectedImages.append(img)
            DispatchQueue.main.async {
                self.imageAttachedHeightConstraints.constant = 15
            }
            if let imageURL = info[.imageURL] as? URL {
                selectedImageUrl = imageURL
                print("didFinishPickingMediaWithInfo - \(selectedImageUrl)")
                self.selectedImageUrls.append(imageURL.absoluteString)
            }
        }
        
        picker.dismiss(animated: true, completion: nil)
    }
    
}

extension ContactUsViewController : CustomSegmentedControlDelegate {
    func change(to index: Int) {
        print("Next index is - \(index)")
        if (index == 0) {            // FAQs
            viewFAQs.isHidden = false
            viewContactUs.isHidden = true
            view.bringSubviewToFront(viewFAQs)
        }
        else if ( index == 1) {        // Contact Us
            
            viewFAQs.isHidden = true
            viewContactUs.isHidden = false
            view.bringSubviewToFront(viewContactUs)
        }
    }
}

extension ContactUsViewController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        if isParentView{
            return parentfAQConfig.count
            
        }else{
            let  fAQConfigData = fAQConfig.data.filter { (faq) -> Bool in
                faq.status == 1
            }
            return fAQConfigData.count
            
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if isParentView{
            if let cell = tableView.dequeueReusableCell(withIdentifier: "FAQTableViewCell", for: indexPath) as? FAQTableViewCell {
                
                let item = parentfAQConfig[indexPath.section]
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.textProperties.alignment = .natural
                    config.textProperties.color = .white
                    config.textProperties.font = UIFont.systemFont(ofSize: 16)
                } else {
                    // Fallback on earlier versions
                }
                
                cell.lblFaqTitle.text = item?.type
                
                DispatchQueue.main.async {
                    cell.imgFAQ.setImageWithURLAlamofire(item?.ios, placeholderImageName: "")
                }
                
                
                return cell
            }
            else {
                let cell = UITableViewCell(style: .default, reuseIdentifier: "FAQTableViewCell")
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.text = "item.title : no item"
                    cell.contentConfiguration = config
                } else {
                    // Fallback on earlier versions
                    cell.textLabel?.text = "item.title : no item"
                }
                
                return cell
            }
            
        }else{
            if let cell = tableView.dequeueReusableCell(withIdentifier: "FAQsTableCell", for: indexPath) as? FAQsTableCell {
                let  fAQConfigData = fAQConfig.data.filter { (faq) -> Bool in
                    faq.status == 1
                }
                let item = fAQConfigData[indexPath.section]
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.textProperties.alignment = .natural
                    config.textProperties.color = .white
                    config.textProperties.font = UIFont.systemFont(ofSize: 16)
                } else {
                    // Fallback on earlier versions
                }
                
                cell.labelTitle.text = item.question
                cell.labelDetail.text = item.answer
                if (expendedIndicies.contains(indexPath.section)) {
                    cell.detailView.isHidden = false
                }
                else {
                    cell.detailView.isHidden = true
                }
                if ( cell.detailView.isHidden ) {
                    cell.arrowDetail.image = UIImage(named: "ic_arrow_down")
                }
                else {
                    cell.arrowDetail.image = UIImage(named: "ic_arrow_up")
                }
                
                return cell
            }
            else {
                let cell = UITableViewCell(style: .default, reuseIdentifier: "FAQsTableCell")
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.text = "item.title : no item"
                    cell.contentConfiguration = config
                } else {
                    // Fallback on earlier versions
                    cell.textLabel?.text = "item.title : no item"
                }
                
                return cell
            }
            
        }
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        //        if ( expendedIndexPath == indexPath) {
        //            expendedIndexPath = IndexPath(row: 0, section: -1)
        //        }
        //        else {
        //            self.expendedIndexPath = indexPath
        //        }
        //        let indexSet = IndexSet(integersIn: 0..<tableView.numberOfSections)
        //        tableViewFAQ.reloadSections(indexSet, with: .automatic)
        
        print("isParentView",isParentView)
        if !isParentView{
            tableView.deselectRow(at: indexPath, animated: false)
            if (expendedIndicies.contains(indexPath.section)) {
                if let index = expendedIndicies.firstIndex(of: indexPath.section) {
                    expendedIndicies.remove(at: index)
                }
            }
            else {
                
                expendedIndicies.removeAll()
                expendedIndicies.append(indexPath.section)
            }
            tableView.reloadData()
            //   tableView.reloadSections(IndexSet(integer: indexPath.section), with: .automatic)
        }else{
            isParentView = false
            print("isParentView true: ",isParentView)
            self.prepareFAQList(indx: indexPath.section)
        }
        
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        print("viewWillDisappear called")
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        print("viewWillDisappear called")
    }
}

//extension ContactUsViewController: ELCImagePickerControllerDelegate{
//
//    func elcImagePickerController(_ picker: ELCImagePickerController!, didFinishPickingMediaWithInfo info: [Any]!) {
//        print("Hello")
//    }
//
//    func elcImagePickerControllerDidCancel(_ picker: ELCImagePickerController!) {
//        print("Hello")
//    }
//
//
//}
