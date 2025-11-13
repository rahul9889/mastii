//
//  DeleteAccountViewController.swift
//  altb
//
//  Created by Rajeev Sharma on 04/10/22.
//

import UIKit
import SwiftyGif
import Deviice
import CoreTelephony

class DeleteAccountViewController: UIViewController {
    @IBOutlet weak var label1 : UILabel!
    @IBOutlet weak var label2 : UILabel!
    @IBOutlet weak var label3 : UILabel!

    @IBOutlet weak var labelEmailAddress : UILabel!
    @IBOutlet weak var textFieldEmail : UITextField!

    @IBOutlet weak var labelReasonToDelete : UILabel!

    @IBOutlet weak var buttonReasonToDelete: UIButton!
    
    @IBOutlet weak var mobileStackView: UIStackView!
    @IBOutlet weak var labelMobileNumberTitle : UILabel!
    @IBOutlet weak var labelMobileNumber : UILabel!

    @IBOutlet weak var reCAPTCHAView : UIView!
    var verifyReCAPTCHAView :Bool = false
    let logoAnimationView = GoogleRechaptchaAnimationView()
    @IBOutlet weak var reCAPTCHAButton : UIButton!

    @IBOutlet weak var submitBtnOutlet: RoundedButton!
    
    
    @IBOutlet weak var reasonTextView: UITextView!
    
    
    
    
    private var usePush = true
    private var deletionReason : String = ""

    let dropDown = DropDown()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        label1.isHidden = true
        label2.isHidden = true
        label3.isHidden = true
        labelReasonToDelete.isHidden = true
        reasonTextView.layer.borderWidth = 1
        reasonTextView.layer.borderColor = UIColor.white.cgColor
        reasonTextView.layer.cornerRadius = 5
        buttonReasonToDelete.isHidden = true
        mobileStackView.isHidden = true
        
        
        
        
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: Globals.appConfig?.App[0].delete_account?.heading ?? "DELETE MY ACCOUNT")
        
        reCAPTCHAView.addSubview(logoAnimationView)
        logoAnimationView.pinEdgesToSuperView()
        logoAnimationView.logoGifImageView.delegate = self
        logoAnimationView.logoGifImageView.stopAnimatingGif()

        reCAPTCHAView.sendSubviewToBack(logoAnimationView)
        reCAPTCHAView.bringSubviewToFront(reCAPTCHAButton)

        let contentText = Globals.appConfig?.App[0].delete_account?.content.text
        
        self.label1.text = ""

        self.label2.text =  ""
//        self.label3.attributedText = contentText!.htmlAttributedString()
        self.labelEmailAddress.text = Globals.appConfig?.App[0].delete_account?.email.text
        self.textFieldEmail.placeholder = Globals.appConfig?.App[0].delete_account?.email.placeholder
        self.labelReasonToDelete.text = Globals.appConfig?.App[0].delete_account?.delete_reason.text
//        let attributedText = NSAttributedString(string: (Globals.appConfig?.App[0].delete_account?.delete_reason.placeholder)!, attributes: [NSAttributedString.Key.font: UIFont(name: "GothamHTF-Book", size: 13)!])
//        self.buttonReasonToDelete.setAttributedTitle(attributedText, for: .normal)
        
        self.textFieldEmail.attributedPlaceholder = NSAttributedString(
            string: "Enter your email address",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray]
        )
        if let user_email = Globals.loggedInUser?.email
        {
            if (user_email.isEmpty == false) {
                self.textFieldEmail.text = user_email
                self.textFieldEmail.isUserInteractionEnabled = false
            }
            else {
                self.textFieldEmail.isUserInteractionEnabled = true
            }
            
        }
        else {
            self.textFieldEmail.isUserInteractionEnabled = true
        }
        
        if let user_mob_no = Globals.loggedInUser?.contact_no
        {
            let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
            self.labelMobileNumber.text = userName
        }
        else {
            self.labelMobileNumber.text = ""
        }

        let tap = UITapGestureRecognizer(target: self, action: #selector(keyboardDismissTapped(_:)))
        self.view.addGestureRecognizer(tap)
        
    }
    
    @objc func keyboardDismissTapped(_ sender: UITapGestureRecognizer) {
        self.view.endEditing(true)
    }

    func adjustUITextViewHeight(arg : UITextView) {
        arg.translatesAutoresizingMaskIntoConstraints = true
        arg.sizeToFit()
        arg.isScrollEnabled = false
    }
    
    @IBAction func verifyRecaptchaButtonAction(_ button : UIButton) {
        
        logoAnimationView.logoGifImageView.startAnimatingGif()
        reCAPTCHAView.bringSubviewToFront(logoAnimationView)
        reCAPTCHAView.bringSubviewToFront(reCAPTCHAButton)
    }
    
    @IBAction func resetButtonAction(_ button : UIButton) {
        
        self.view.endEditing(true)
        
        let attributedText = NSAttributedString(string: (Globals.appConfig?.App[0].delete_account?.delete_reason.placeholder)!, attributes: [NSAttributedString.Key.font: UIFont(name: "GothamHTF-Book", size: 13)!])
        self.buttonReasonToDelete.setAttributedTitle(attributedText, for: .normal)
    }
    
    @IBAction func submitButtonAction(_ button : UIButton) {
        
        button.isEnabled = false
                   
        defer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
        button.isEnabled = true
           }
        }
        
//        submitBtnOutlet.isUserInteractionEnabled = false
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
//            self.submitBtnOutlet.isUserInteractionEnabled = true
//        }
        
        
        self.view.endEditing(true)
        if self.textFieldEmail.text == "" || self.textFieldEmail.text == nil {
            Utils.showMessagePop(message: "Please Enter Email ID", type: 1)
            return
        }
        if self.textFieldEmail.text?.isValidEmail == false{
            Utils.showMessagePop(message: "Please Enter Valid Email ID", type: 1)
            return
        }
        if let email = self.textFieldEmail.text
        {
            if Globals.loggedInUser?.email == "" {
                if let user_email = Globals.loggedInUser?.email
                {
                  Globals.loggedInUser?.email = textFieldEmail.text ?? ""
                }
            }
            if Globals.loggedInUser?.is_mail_verify == "0" || Globals.loggedInUser?.is_mail_verify == "" || Globals.loggedInUser?.is_mail_verify == nil {
                NotificationCenter.default.addObserver(self, selector: #selector(deteleAccountAction), name: NSNotification.Name(rawValue: "DeleteMyAccountNotification"), object: nil)

                let story = UIStoryboard(name: "Settings", bundle: nil)
                if let vc = story.instantiateViewController(withIdentifier: "EmailVerifyPopupViewController") as? EmailVerifyPopupViewController {
                    vc.modalPresentationStyle = .overCurrentContext
                    vc.modalTransitionStyle = .crossDissolve
                      let config = Globals.appConfigPopups?.PopupList.first?.profile_submit_alert_1
                      if config?.description?.is_allow == 1{
                        vc.message = config?.description?.text ?? ""
                        }
                    UIApplication.topViewController()?.present(vc, animated: true, completion: {

                    })
                }
            }
      
//            else if self.deletionReason.isEmpty {
//                if let config = Globals.appConfigPopups?.PopupList.first?.profile_submit_alert_2{
//                    if config.description?.is_allow == 1{
//                        Utils.showMessagePop(message: config.description?.text ?? "", type: 1)
//                    }
//                }
//                return
//            }
            else if email.count == 0 {
                if let config = Globals.appConfigPopups?.PopupList.first?.profile_submit_alert_2{
                    if config.description?.is_allow == 1{
                        Utils.showMessagePop(message: config.description?.text2 ?? "", type: 1)
                    }
                }
                return
            }
            else if !AppHelper.isValidEmail(email: email) {
                Utils.showMessagePop(message: "Please Enter Valid Email ID", type: 1)
                return
            }
            else if email != Globals.loggedInUser?.email {
                UserDefaults.standard.set(email, forKey: "EmailId")
                UserDefaults.standard.synchronize()
                Utils.showMessagePop(message: "Please link this email to your account", type: 9)
                return
            }

//            else if self.verifyReCAPTCHAView == false {
//                Utils.showMessagePop(message: "Please check i'm not a robot", type: 1)
//                return
//            }

//            if Globals.loggedInUser?.is_mail_verify == "" {
//                NotificationCenter.default.addObserver(self, selector: #selector(deteleAccountAction), name: NSNotification.Name(rawValue: "DeleteMyAccountNotification"), object: nil)
//
//                let story = UIStoryboard(name: "Settings", bundle: nil)
//                if let vc = story.instantiateViewController(withIdentifier: "EmailVerifyPopupViewController") as? EmailVerifyPopupViewController {
//                    vc.modalPresentationStyle = .overCurrentContext
//                    vc.modalTransitionStyle = .crossDissolve
//                    vc.message = "Please link email to your account"
//                    UIApplication.topViewController()?.present(vc, animated: true, completion: {
//
//                    })
//                }
//            }
            else {
                deteleAccountAction()
            }
        }
//        deteleAccountAction()

    }
    
    @objc func deteleAccountAction () {
        DispatchQueue.global(qos: .background).async {
            if let userId = Globals.loggedInUser?.id {
                HTTPRequests.deleteUserAccount(userId: "\(userId)", description: self.reasonTextView.text, subject: "delete", email: self.textFieldEmail.text ?? "") { result, message in
                    
                    DispatchQueue.main.async {
                        if result == true {
                            
                            //Utils.removedLoggedInInformation()
                            HTTPRequests.createTicketWithAttachments(email: self.textFieldEmail.text ?? "", query: self.deletionReason , subQuery: "MASTII", description: self.reasonTextView.text, file: "", parameters: self.getParameters(), completionHandler: { (resp)  in
                                
                            })
                            Utils.showMessagePopAndMoveOnHome(message: "Your Request for account deletion is submitted successfully", type: 2)
                            
                        }
                        else {
                            //Utils.removedLoggedInInformation()
                            HTTPRequests.createTicketWithAttachments(email: self.textFieldEmail.text ?? "", query: self.deletionReason , subQuery: "MASTII", description: self.reasonTextView.text, file: "", parameters: self.getParameters(), completionHandler: { (resp)  in

                            })

                            Utils.showMessagePopAndMoveOnHome(message: message ?? "Please try again", type: 1)
                        }
                    }
                }
            }
        }
    }
    fileprivate func getParameters() -> [String:Any] {
        var createTicketFields = [String:Any]()
        let version = Bundle.main.infoDictionary!["CFBundleShortVersionString"] as? String
        let build = Bundle.main.object(forInfoDictionaryKey: kCFBundleVersionKey as String) as? String
        let appVersion = "\(version ?? "") (\(build ?? ""))" as AnyObject
        let appName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        let mobile_OS_Version = UIDevice.current.systemVersion
        let modelName = UIDevice.current.name
        let timeZone : String? = NSTimeZone.local.abbreviation() ?? ""
        
        if let title = buttonReasonToDelete.title(for: .normal) {
            print("Button Title: \(title)")
            createTicketFields["subject"] = "Account Delete Request"

        } else {
            print("Button has no title for the normal state.")
            createTicketFields["subject"]      = self.deletionReason
        }
        var carrierName = ""
        
        let networkInfo = CTTelephonyNetworkInfo()
        if let carrier = networkInfo.serviceSubscriberCellularProviders?.values.first?.carrierName {
            print("Carrier Name: \(carrier)")
            carrierName = carrier
        }

        createTicketFields["description"]  = self.deletionReason
        createTicketFields["email"] = self.textFieldEmail.text ?? ""
        createTicketFields["priority"]     = 1
        createTicketFields["status"]       = 2
        let customDictionary:[String:Any] = ["user_platform"           : "iOS",
                                             "app_version"             : appVersion,
                                             "app_name"                : appName,
                                             "contact_no"                : "\(Globals.loggedInUser?.contact_no ?? "")",
                                             "device_make"             : "Apple",
                                             "mobile_os_version"       : mobile_OS_Version,
                                             "device_model"            : Deviice.current.model,
                                             "account_type"            : Globals.isSubscribe ? "Subscribed" : "Free",
                                             "mobile_carrier_nametype" : carrierName,
                                             "user_timezone"           : timeZone ?? "",
                                             "input"                   : "1",
                                             "query_sub_type"          : self.deletionReason,
                                             "web_browser_name"        : UIDevice.current.name,
                                             "web_browser_version"     : UIDevice.current.model,
                                             "query_type"              : "Delete Account Request"
        ]
        createTicketFields["custom_fields"] = customDictionary
        return createTicketFields
    }
    
    @IBAction func selectReasonToDelete(_ button : UIButton) {
        
        self.view.endEditing(true)
        if let config = Globals.appConfig?.App[0].delete_account?.delete_reason.dropdown {
            let list = config.values.map{$0.text}
            displayDropDown(options: list, buttonView: buttonReasonToDelete)
        }
    }

    func displayDropDown(options: Array<String>, buttonView : UIButton) {
        
        dropDown.dataSource = options
        dropDown.anchorView = self.labelReasonToDelete
        dropDown.topOffset = CGPoint(x: 0, y:(self.labelReasonToDelete.bounds.height - 15))
        dropDown.bottomOffset = CGPoint(x: 0, y:(self.labelReasonToDelete.bounds.height - 15))
        dropDown.width = buttonView.bounds.width
        
        dropDown.backgroundColor = .darkGray
        dropDown.textColor = .white
        dropDown.dimmedBackgroundColor = UIColor(white: 0, alpha: 0.5)

        
        dropDown.selectionAction = { (index: Int, item: String) in
          print("Selected item: \(item) at index: \(index)")
            self.deletionReason = item
            buttonView.setTitle(item, for: .normal)
            
            let attributedText = NSAttributedString(string: item, attributes: [NSAttributedString.Key.font: UIFont(name: "GothamHTF-Book", size: 13)!])
            buttonView.setAttributedTitle(attributedText, for: .normal)
            
        }
        dropDown.show()
    }
}


// MARK: - ReCAPTCHAViewModelDelegate
extension DeleteAccountViewController: ReCAPTCHAViewModelDelegate {
    func didSolveCAPTCHA(token: String) {
        print("Token: \(token)")
        
        if usePush {
            //self.navigationController?.popViewController(animated: true)
        } else {
            
        }
    }
}


extension String {
    func htmlAttributedString() -> NSAttributedString? {
        let htmlTemplate = """
        <!doctype html>
        <html>
          <head>
            <style>
              body {
                font-family: GothamHTF-Medium;
                font-size: 16px;
                color: #B4B4B4
              }
            </style>
          </head>
          <body>
            \(self)
          </body>
        </html>
        """

        guard let data = htmlTemplate.data(using: .utf8) else {
            return nil
        }

        guard let attributedString = try? NSAttributedString(
            data: data,
            options: [.documentType: NSAttributedString.DocumentType.html],
            documentAttributes: nil
            ) else {
            return nil
        }

        return attributedString
    }
}

extension DeleteAccountViewController: SwiftyGifDelegate {
    func gifDidStop(sender: UIImageView) {
        //logoAnimationView.isHidden = true
        self.verifyReCAPTCHAView = true

    }
}
