//
//  SettingsViewController.swift
//  altb
//
//  Created by Raju Panwar on 28/09/22.
//

import UIKit
import YouboraLib
import YouboraAVPlayerAdapter

class SettingsViewController: UIViewController, PopUpViewControllerDelegate, SubscriptionPopupViewControllerDelegate {
    func upodateTransactionHistory() {
        self.getTransactionHistory()
    }
    
    func addContentToWatchList(confirm: Bool) {
        
    }
    
    func removeContentToWatchList(confirm: Bool) {
        
    }
    
    func deleteContinueWatching(confirm: Bool) {
        if confirm == true {
            self.clearContinueWatching()
        }
    }
    
    @IBOutlet weak var viewAppSettings: UIView!
    @IBOutlet weak var viewAccountSettings: UIView!
    @IBOutlet weak var tableViewApp: UITableView!
    @IBOutlet weak var topMenuBG: UIView!
    
    @IBOutlet weak var viewHeightConstraint: NSLayoutConstraint!
    //viewAccountSettings
    @IBOutlet weak var labelName : UILabel!
    @IBOutlet weak var textPassword : UITextField!
    @IBOutlet weak var labelEmail : UILabel!
    @IBOutlet weak var labelGender : UILabel!
    @IBOutlet weak var labelDOB : UILabel!
    @IBOutlet weak var labelMOB : UILabel!
    @IBOutlet weak var labelState : UILabel!
    @IBOutlet weak var mobileVerified : UIImageView!
    @IBOutlet weak var emailVerified: UIImageView!
    @IBOutlet weak var stackView : UIStackView!
    @IBOutlet weak var labelActivePack : UILabel!
    @IBOutlet weak var labelPackCost : UILabel!
    @IBOutlet weak var labelPackStatus : UILabel!
    @IBOutlet weak var labelPackStatusBg : UIView!

    @IBOutlet weak var labelOrderId : UILabel!
    @IBOutlet weak var labelPackValidy : UILabel!
    @IBOutlet weak var buttonReceiptDownload : UIView!
    @IBOutlet weak var arrowDetail : UIImageView!
    
    @IBOutlet weak var heightConstraint : NSLayoutConstraint!
    
    @IBOutlet weak var smsBtn: UIButton!
    @IBOutlet weak var emailBtn: UIButton!
    @IBOutlet weak var pushBtn: UIButton!
    @IBOutlet weak var whatsappBtn: UIButton!
    
    @IBOutlet weak var emailVerifyView : UIView!
    @IBOutlet weak var emailVerifyBtn: UIButton!
    @IBOutlet weak var emailVerifyLabel : UILabel!
    @IBOutlet weak var activityIndicator : UIActivityIndicatorView!
//    var status: String?
//    let animations = AnimationType.allCases

    var isShowAccount : Bool = false


    @IBOutlet weak var detailView : RoundedView! {
        didSet {
            //detailView.isHidden = true
        }
    }
    @IBOutlet weak var optionBtnStackView: UIStackView!
    @IBOutlet weak var deleteAccountBtn: UIButton!
    @IBOutlet weak var nextBillingDetailsBtn: UIButton!
    @IBOutlet weak var subscribeNowBtn: UIButton!
    @IBOutlet weak var cancelSubscriptionBtn: UIButton!
    @IBOutlet weak var signoutBtn: UIButton!

    @IBOutlet weak var linkEmail: UIButton!
    @IBOutlet weak var linkPhone: UIButton!

    
    
    @IBOutlet weak var genderLabelHeight: NSLayoutConstraint!
    
    @IBOutlet weak var genderLabel: UILabel!
    
    @IBOutlet weak var DobLabel: UILabel!
    @IBOutlet weak var calender: UIButton!
    
    @IBOutlet weak var dobheight: NSLayoutConstraint!
    
    
    @IBOutlet weak var enterDOBheight: NSLayoutConstraint!
    
    
    @IBOutlet weak var enterGenderHeight: NSLayoutConstraint!
    
    
    
    
    
    
    
    
    var appSettingsList = NSMutableArray()
    
    var currentPackage: ModelTransactionHistory?
    var isFirstAppearance = true

    let yourAttributes: [NSAttributedString.Key: Any] = [
        .font: UIFont(name: "GothamHTF-Medium", size: 16) as Any,
          .foregroundColor: UIColor.colorWithHexString(hexStr: "#9B9B9B"),
          .underlineStyle: NSUnderlineStyle.single.rawValue
      ] // .double.rawValue, .thick.rawValue
        
    override func viewDidLoad() {
        super.viewDidLoad()
        
        genderLabel.isHidden = true
        labelGender.isHidden = true
        DobLabel.isHidden = true
        labelDOB.isHidden = true
        calender.isHidden = true
        genderLabelHeight.constant = 0
        dobheight.constant = 0
        enterDOBheight.constant = 0
        enterGenderHeight.constant = 0
        
        
        
        
        textPassword.attributedPlaceholder = NSAttributedString(string: "***************", attributes: [NSAttributedString.Key.foregroundColor: UIColor.white])
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Setting")
      
        
        if let first = self.stackView.arrangedSubviews.first(where: { $0 === detailView }) {
            
            DispatchQueue.main.async {
//                if first.isHidden == false {
//                    first.isHidden = true
                    self.heightConstraint.constant = 1000
                    self.view.layoutIfNeeded()
//                }
            }
        }
        
//        let codeSegmented = CustomSegmentedControl()
//        codeSegmented.backgroundColor = .clear
//        codeSegmented.delegate = self
//        topMenuBG.addSubview(codeSegmented)
//		DispatchQueue.main.async {
//			codeSegmented.frame = CGRect(x: 0, y: 0, width: self.topMenuBG.frame.width, height: self.topMenuBG.frame.height - 2)
//			
//            codeSegmented.setButtonTitles(buttonTitles: ["App Settings","Account"])
//		}
        
       tableViewApp.register(UINib(nibName: "SettingsViewCell", bundle: nil), forCellReuseIdentifier: "SettingsViewCell")

        
    
        if let appSettings = Globals.appConfig?.App[0].settings
        {
            print (appSettings)
        }
        else {
            
        }
        
        let path = Bundle.main.path(forResource: "SettingsList", ofType: "plist")
        let tempList = NSMutableArray(contentsOfFile: path! as String)!

        for item in tempList {
            if let new = item as? Dictionary<String, Any> {
                if let title = new["title"] as? String, title != "HD Quality Video Download" {
                    if title != "Downloads" {
                        let temp = SettingsItem()
                        temp.title = title
                        temp.detail = new["detail"] as? String
                        temp.isSwitchEnabled = new["isSwitchEnabled"] as? Bool
                        temp.showSwitch = new["showSwitch"] as? Bool

                        appSettingsList.add(temp)
                    }
                }
            }
        }
//        let path = Bundle.main.path(forResource: "SettingsList", ofType: "plist")
//        let tempList = NSMutableArray(contentsOfFile: path! as String)!
//
//        for item in tempList {
//
//            if let new = item as? Dictionary<String,Any> {
//                print(new)
//                let temp = SettingsItem()
//                temp.title = new["title"] as? String
//                temp.detail = new["detail"] as? String
//                temp.isSwitchEnabled = new["isSwitchEnabled"] as? Bool
//                temp.showSwitch = new["showSwitch"] as? Bool
//
//                appSettingsList.add(temp)
//            }
//        }
        

        let attributeString = NSMutableAttributedString(
               string: "I want to delete my account",
               attributes: yourAttributes
            )
        deleteAccountBtn.setAttributedTitle(attributeString, for: .normal)
        
        self.smsBtn.isSelected = Globals.loggedInUser?.check_sms == "0" ? false : true
        self.emailBtn.isSelected = Globals.loggedInUser?.check_email == "0" ? false : true
        self.pushBtn.isSelected = Globals.loggedInUser?.check_push == "0" ? false : true
        self.whatsappBtn.isSelected = Globals.loggedInUser?.check_whatsapp == "0" ? false : true
        
        self.smsBtn.imageView?.contentMode = .scaleAspectFit
        self.emailBtn.imageView?.contentMode = .scaleAspectFit
        self.pushBtn.imageView?.contentMode = .scaleAspectFit
        self.whatsappBtn.imageView?.contentMode = .scaleAspectFit
        
        DispatchQueue.main.async {
            NotificationCenter.default.addObserver(self, selector: #selector(self.reloadProfile), name: NSNotification.Name(rawValue: "ReloadProfile"), object: nil)
        }
        
        DispatchQueue.global(qos: .background).async {
            if let userId = Globals.loggedInUser?.id {
                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { response in
                    print("response data:---", response ?? [ModelTransactionHistory]())
                    if let res = response {
                        if res.count > 0 {
                            if let item = res[0] as? ModelTransactionHistory {
                                self.currentPackage = item
                                if self.currentPackage != nil{
                                    DispatchQueue.main.async {
                                        self.detailView.isHidden = false
                                        self.heightConstraint.constant = 1200
                                        self.view.layoutIfNeeded()
                                    }
                                }else{
                                    DispatchQueue.main.async {
                                        self.detailView.isHidden = true
                                        self.heightConstraint.constant = 1000
                                        self.view.layoutIfNeeded()
                                    }
                                }
                                DispatchQueue.main.async {
                                    self.labelActivePack.text = item.package_title
                                    self.labelPackValidy.text = item.start_date + " To " + item.exp_date
                                    self.labelOrderId.text = "Order ID : " + item.order_id
                                    self.labelPackCost.text = item.currency + " " + item.amount
                                    
                                    self.labelPackStatus.text = (item.payment_status == "1") ? "Active" : "Expired"
                                    self.labelPackStatusBg.backgroundColor = (item.payment_status == "1") ? UIColor(hex: 0x0A9800) : UIColor.red
                                }
                            }
                        }else{
                            DispatchQueue.main.async {
                                self.detailView.isHidden = true
                                self.heightConstraint.constant = 1000
                                self.view.layoutIfNeeded()
                            }
                        }
                    }
                })
            }
        }
        self.viewHeightConstraint.constant = 150.0
        NotificationCenter.default.addObserver(self, selector: #selector(transactionUpdateNotification), name: NSNotification.Name(rawValue: "UpdateTransactionHistory"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(refreshProfileNotification(_:)), name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil)
        
        navigationItem.hidesBackButton = false
        
        AccountSetting()
       

    }
    
    func AccountSetting(){
        
        viewAppSettings.isHidden = true
        viewAccountSettings.isHidden = false
        DispatchQueue.main.async {
            self.reloadProfile()
        }
        if Globals.isSubscribe == true {
            self.nextBillingDetailsBtn.isHidden = false
            //self.cancelSubscriptionBtn.isHidden = false
            
            if self.currentPackage?.auto_renew == "1" {
                self.cancelSubscriptionBtn.isHidden = false
            } else {
                self.cancelSubscriptionBtn.isHidden = true
            }
            self.signoutBtn.isHidden = true
            self.subscribeNowBtn.isHidden = true

            self.optionBtnStackView.removeArrangedSubview( self.subscribeNowBtn)
            
            self.optionBtnStackView.addArrangedSubview(self.nextBillingDetailsBtn)
            self.optionBtnStackView.addArrangedSubview(self.cancelSubscriptionBtn)
            self.optionBtnStackView.addArrangedSubview(self.signoutBtn)


        }
        else {
            self.subscribeNowBtn.isHidden = false
            self.nextBillingDetailsBtn.isHidden = true
            self.cancelSubscriptionBtn.isHidden = true
            self.signoutBtn.isHidden = true

            self.optionBtnStackView.removeArrangedSubview( self.nextBillingDetailsBtn)
            self.optionBtnStackView.removeArrangedSubview( self.cancelSubscriptionBtn)

            self.optionBtnStackView.addArrangedSubview(self.subscribeNowBtn)
            self.optionBtnStackView.addArrangedSubview(self.signoutBtn)

        }
        view.bringSubviewToFront(viewAccountSettings)
        
    }
    override func viewWillDisappear(_ animated: Bool) {
        
        UIButton.appearance(whenContainedInInstancesOf: [UINavigationBar.self]).tintColor = .white
        UIBarButtonItem.appearance(whenContainedInInstancesOf: [UINavigationBar.self]).tintColor = .white
        UIBarButtonItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
    }
   
    @objc func transactionUpdateNotification(_ notification: NSNotification) {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
        
        DispatchQueue.main.async {
            self.getTransactionHistory()
        }
    }
    
    @objc func refreshProfileNotification(_ notification: NSNotification) {
        print("refreshVerifyEmail:---")
        print("is_mail_verify:---", Globals.loggedInUser?.is_mail_verify ?? "")
        
        DispatchQueue.main.async {
            self.reloadProfile()
        }
    }
    
    
    func getTransactionHistory(){
        DispatchQueue.global(qos: .background).async {
            if let userId = Globals.loggedInUser?.id {
                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { response in
                    print("response data:---", response!)
                    if let res = response {
                        if res.count > 0 {
                            if let item = res[0] as? ModelTransactionHistory {
                                
                                self.currentPackage = item
                                
                                DispatchQueue.main.async {
                                    self.labelActivePack.text = item.package_title
                                    self.labelPackValidy.text = item.start_date + " To " + item.exp_date
                                    self.labelOrderId.text = "Order ID : " + item.order_id
                                    self.labelPackCost.text = item.currency + " " + item.amount
                                    
                                    self.labelPackStatus.text = (item.payment_status == "1") ? "Active" : "Expired"
                                    self.labelPackStatusBg.backgroundColor = (item.payment_status == "1") ? UIColor(hex: 0x0A9800) : UIColor.red
                                }
                            }
                        }
                    }
                })
            }
        }
    }
    
    @objc func reloadProfile() {
        DispatchQueue.main.async {
            print("Globals.loggedInUser",Globals.loggedInUser)
            if let userData = Globals.loggedInUser
            {
                let name = userData.first_name + userData.last_name
                self.labelName.text = name.count > 0  ? userData.first_name + " " + userData.last_name : " "
                if let password = userData.password
                {
                    if password.count > 0 {
                        self.textPassword.text = password
                    }
                    else {
                        self.textPassword.text = ""
                    }
                }
                else {
                    self.textPassword.text = ""
                }
                self.labelEmail.text = userData.email.count > 0 ? userData.email : " Link Email"
                self.labelGender.text = userData.gender.count > 0 ? userData.gender.capitalized : "Please select gender"
                if let dob = userData.dob
                {
                    self.labelDOB.text = dob.count > 0 ? dob : "Empty"
                }
                else {
                    self.labelDOB.text = "Empty"
                }
                if userData.contact_no.count > 0 {
                    let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
                    self.labelMOB.text = userName
                    self.mobileVerified.isHidden = false
                    self.linkPhone.isHidden = true
                }
                else {
                    self.labelMOB.text = "Link mobile number"
                    self.mobileVerified.isHidden = true
                    self.linkPhone.isHidden = false
                }
                
                self.labelState.text = userData.state
                
                self.smsBtn.isSelected = Globals.loggedInUser?.check_sms == "0" ? false : true
                self.emailBtn.isSelected = Globals.loggedInUser?.check_email == "0" ? false : true
                self.pushBtn.isSelected = Globals.loggedInUser?.check_push == "0" ? false : true
                self.whatsappBtn.isSelected = Globals.loggedInUser?.check_whatsapp == "0" ? false : true
                
                if !userData.email.isEmpty && userData.is_mail_verify == "0"
                {
//                    self.emailVerifyView.backgroundColor = UIColor(hex: 0x434343)
                    self.emailVerifyBtn.isUserInteractionEnabled = true
                    self.emailVerified.isHidden = true
                    self.linkEmail.isHidden = true
                }
                else if !userData.email.isEmpty && userData.is_mail_verify == "1"
                {
//                    self.emailVerifyView.backgroundColor = UIColor(hex: 0x0BA400)
                    self.emailVerifyView.isHidden = true
                    self.emailVerified.isHidden = false
                    self.emailVerifyBtn.isHidden = true
                    self.emailVerifyLabel.isHidden = true
                    self.linkEmail.isHidden = true
                }
                else if !userData.email.isEmpty && userData.is_mail_verify.isEmpty
                {
                    self.emailVerifyView.backgroundColor = UIColor(hex: 0x434343)
                    self.emailVerifyBtn.isUserInteractionEnabled = true
                    self.emailVerifyLabel.text = "Verify"
                    self.linkEmail.isHidden = true
                }
                else  {
                    self.linkEmail.isHidden = false
                    self.emailVerifyView.backgroundColor = .clear
                    self.emailVerifyBtn.isHidden = true
                    self.emailVerifyLabel.text = ""
                }
               
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            self.navigationItem.hidesBackButton = false
            self.navigationItem.hidesBackButton = false
            self.navigationController?.setNavigationBarHidden(false, animated: false)
            self.navigationController?.navigationBar.isHidden = false
            self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
            self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
            self.navigationItem.titleView = Utils.navigationTitle(title: "SETTINGS")

            // Ensure that leftItemsSupplementBackButton is set to true
            self.navigationItem.leftItemsSupplementBackButton = true

            DispatchQueue.main.async {
                self.reloadProfile()
            }
            self.tableViewApp.reloadData()
    }
    override func viewDidAppear(_ animated: Bool) {
        if isFirstAppearance {
            self.tabBarController?.tabBar.isHidden = false
            isFirstAppearance = false
        }

    }
    
    @IBAction func linkEmailBtnAction(_ button : UIButton) {
        let story = UIStoryboard(name: "Settings", bundle: nil)
        if let vc = story.instantiateViewController(withIdentifier: "LinkAccountViewController") as? LinkAccountViewController {
            vc.isLinkEmail = true
            vc.modalPresentationStyle = .overCurrentContext
            vc.modalTransitionStyle = .crossDissolve
            UIApplication.topViewController()?.present(vc, animated: true, completion: {
            })
        }
    }
    
    @IBAction func linkPhoneBtnAction(_ button : UIButton) {
        let story = UIStoryboard(name: "Settings", bundle: nil)
        if let vc = story.instantiateViewController(withIdentifier: "LinkAccountViewController") as? LinkAccountViewController {
            vc.isLinkEmail = false
            vc.modalPresentationStyle = .overCurrentContext
            vc.modalTransitionStyle = .crossDissolve
            UIApplication.topViewController()?.present(vc, animated: true, completion: {
               
            })
        }
    }
    
    // Detail view action
    @IBAction func showDetailViewAction(_ button : UIButton) {
        if self.currentPackage == nil {
            return
        }
        if let first = self.stackView.arrangedSubviews.first(where: { $0 === detailView }) {

            DispatchQueue.main.async {
                if first.isHidden == true
                {
                    first.isHidden = false
                    self.heightConstraint.constant = 1200

                }
                else {
                    first.isHidden = true
                    self.heightConstraint.constant = 1000

                }
                self.view.layoutIfNeeded()
            }
        }
    }
    
    // Edit Account
    @IBAction func editAccountAction(_ button : UIButton) {
//        let story = UIStoryboard(name: "Settings", bundle: nil)
//        let screen = story.instantiateViewController(withIdentifier: "EditProfileViewController")
//        self.navigationController?.pushViewController(screen, animated: true)
        
        
        let story = UIStoryboard(name: "Settings", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "EditProfileViewController")
        self.navigationController?.pushViewController(screen, animated: true)
        
        
    }
    
    // Show more Transaction History
    @IBAction func viewMoreTranscations(_ button : UIButton) {
        let story = UIStoryboard(name: "Settings", bundle: nil)
        if let screen = story.instantiateViewController(withIdentifier: "BillingDetailViewController") as? BillingDetailViewController
        {
            screen.isNextBillDetail = false
            self.navigationController?.pushViewController(screen, animated: true)
        }
    }
    
    // Show more Transaction History
    @IBAction func transcationsHistory(_ button : UIButton) {
        let story = UIStoryboard(name: "Settings", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "TransactionHistoryViewController")
        self.navigationController?.pushViewController(screen, animated: true)
    }
    
    func updateSocialConnection() {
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
        
        let smsValue = self.smsBtn.isSelected ? "1" : "0"
        let emailValue = self.emailBtn.isSelected ? "1" : "0"
        let pushValue = self.pushBtn.isSelected ? "1" : "0"
        let WhatsAppValue = self.whatsappBtn.isSelected ? "1" : "0"
        
        DispatchQueue.global(qos: .background).async {
            HTTPRequests.updateSocialConnection(userId: "\(Globals.loggedInUser?.id ?? 0)", isSms: smsValue, isemail: emailValue, ispush: pushValue, iswhatsapp: WhatsAppValue) { result, message in
                
                DispatchQueue.main.async {
                    
                    if result == true
                    {
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil, userInfo:nil)
                        
                       // Utils.showMessagePop(message: message ?? "Profile update successfully", type: 2)
                    }
                    else {
                        Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                    }
                }
            }
        }
    }
    
    @IBAction func smsButtonAction(_ button : UIButton) {
        if self.smsBtn.isSelected {
            self.smsBtn.isSelected = false
        }
        else {
            self.smsBtn.isSelected = true
        }
        
        self.updateSocialConnection()
    }
    
    @IBAction func emailButtonAction(_ button : UIButton) {
        if self.emailBtn.isSelected {
            self.emailBtn.isSelected = false
        }
        else {
            self.emailBtn.isSelected = true
        }
        self.updateSocialConnection()

    }
    
    @IBAction func pushButtonAction(_ button : UIButton) {
        if self.pushBtn.isSelected {
            self.pushBtn.isSelected = false
        }
        else {
            self.pushBtn.isSelected = true
        }
        self.updateSocialConnection()

    }
    
    @IBAction func whatsAppButtonAction(_ button : UIButton) {
        if self.whatsappBtn.isSelected {
            self.whatsappBtn.isSelected = false
        }
        else {
            self.whatsappBtn.isSelected = true
        }
        self.updateSocialConnection()

    }
    
    @IBAction func verifyEmailAction(_ button : UIButton) {
        if let userId = Globals.loggedInUser?.id {
            if let email = Globals.loggedInUser?.email {
                DispatchQueue.global(qos: .background).async {
                    HTTPRequests.emailVerification(userId: "\(userId)", email: email, type: "mail", otp: "") { result, response in
                        if result == true {
                            DispatchQueue.main.async {
                                let story = UIStoryboard(name: "Home", bundle: nil)
                                if let vc = story.instantiateViewController(withIdentifier: "EmailVerifyViewController") as? EmailVerifyViewController {
                                    vc.modalPresentationStyle = .overCurrentContext
                                    vc.modalTransitionStyle = .crossDissolve
                                    
                                    UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                       
                                    })
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    // Download payment receipt
    @IBAction func downloadPaymentReceipt(_ button : UIButton) {
      guard let invoiceUrl = currentPackage?.invoice_link else {
          return
          
      }

//                Utils.downloadfile(invoice_url: invoiceUrl, completion: {(success, fileLocationURL) in
//            if success {
//                debugPrint("File downloaded")
//            } else {
//                DispatchQueue.main.async {
//                    Utils.showAlert(message: "File can't be downloaded", completion: nil)
//                }
//                debugPrint("File can't be downloaded")
//            }
//        })
        self.downloadFile(invoiceUrl: invoiceUrl)

    }
    
    func downloadFile(invoiceUrl: String){
        let url = invoiceUrl
        let fileName = "My-Invoice"
        
        savePdf(urlString: url, fileName: fileName)
    
    }

    func savePdf(urlString:String, fileName:String) {
        DispatchQueue.main.async {
            self.activityIndicator.isHidden = false
            self.activityIndicator.startAnimating()
//            ProgressHUD.animate(self.status, .activityIndicator)

            
        }
        DispatchQueue.global().async {
            let url = URL(string: urlString)
            let pdfData = try? Data.init(contentsOf: url!)
            let resourceDocPath = (FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)).last! as URL
            let pdfNameFromUrl = "MASTII-\(fileName).pdf"
            let actualPath = resourceDocPath.appendingPathComponent(pdfNameFromUrl)
            do {
                try pdfData?.write(to: actualPath, options: .atomic)
                print("pdf successfully saved!", actualPath)
                
                DispatchQueue.main.async {

                    let activityViewController = UIActivityViewController(activityItems: [pdfData!], applicationActivities: nil)
                    
                    activityViewController.excludedActivityTypes = [.airDrop, .postToWeibo, .postToFacebook, .mail, .print, .copyToPasteboard, .assignToContact, .message, .postToVimeo, .addToReadingList, .saveToCameraRoll]

                    UIButton.appearance(whenContainedInInstancesOf: [UINavigationBar.self]).tintColor = .systemBlue
                    UIBarButtonItem.appearance(whenContainedInInstancesOf: [UINavigationBar.self]).tintColor = .systemBlue
                    UIBarButtonItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.systemBlue], for: .normal)


                    activityViewController.completionWithItemsHandler = { (activityType, completed:Bool, returnedItems:[Any]?, error: Error?) in

                    }
                    DispatchQueue.main.async {
                        self.activityIndicator.isHidden = true
                        self.activityIndicator.stopAnimating()
//                        ProgressHUD.dismiss()

                    }
                    
                    if UIDevice.current.userInterfaceIdiom == .pad {
                        activityViewController.popoverPresentationController?.sourceView = self.view
                        activityViewController.popoverPresentationController?.sourceRect = self.accessibilityFrame
                    }

                    self.present(activityViewController, animated: true, completion: nil)
                }
                //file is downloaded in app data container, I can find file from x code > devices > MyApp > download Container >This container has the file
            } catch {
                print("Pdf could not be saved")
            }
        }
        
    }
        
    // Show next billing details
    @IBAction func nextBillingDetailsAction(_ button : UIButton) {
        let story = UIStoryboard(name: "Settings", bundle: nil)
        if let screen = story.instantiateViewController(withIdentifier: "BillingDetailViewController") as? BillingDetailViewController
        {
            
            screen.isNextBillDetail = true
            self.navigationController?.pushViewController(screen, animated: true)
        }
    }
    
    // Subscription Now
    @IBAction func subscriptionNowAction(_ button : UIButton) {
        let _ =  Utils.checkUserSubscribeVaildityPush(viewController: self)

    }
    
    private func cancelSubscription () {
        DispatchQueue.global(qos: .background).async {
            if let package = Globals.activeSubscribe?.packages_list[0] {
                HTTPRequests.cancelSubscriptions(subscription_id: package.subscription_id, package_id: package.package_id, subscriber_id:"\(Globals.loggedInUser?.id ?? 0)",order_id: package.order_id, completion: { result, message in
                    
                    DispatchQueue.main.async {
                        if result == true {
                            Utils.showMessagePop(message: message ?? "Done", type: 2)
                            
                            if Globals.appConfigPopups != nil {
                                if (Globals.appConfigPopups?.PopupList.first?.subscription_cancel_succcess_alert) != nil
                                {
                                    DispatchQueue.main.async {
                                        
                                        let story = UIStoryboard(name: "Login", bundle: nil)
                                        if let vc = story.instantiateViewController(withIdentifier: "SubscriptionPopupViewController") as? SubscriptionPopupViewController {
                                            vc.modalPresentationStyle = .overCurrentContext
                                            vc.modalTransitionStyle = .crossDissolve
                                            vc.popupType = "subscription_cancel_succcess_alert"

                                            UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                                
                                               print("testing...")
                                            })
                                        }
                                    }
                                }
                                
                            }
                        }
                        else
                        {
                            Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                        }
                    }
                });
            }
        }
    }
    // Cancel Subscription
    @IBAction func cancelSubscriptionAction(_ button : UIButton) {
        
        

        
        if currentPackage?.is_cancelled == "0"{
            if Globals.appConfigPopups != nil {
                if (Globals.appConfigPopups?.PopupList.first?.subscription_cancel_alert) != nil
                {
                    DispatchQueue.main.async {
                        let story = UIStoryboard(name: "Login", bundle: nil)
                        if let vc = story.instantiateViewController(withIdentifier: "SubscriptionPopupViewController") as? SubscriptionPopupViewController {
                            vc.modalPresentationStyle = .overCurrentContext
                            vc.modalTransitionStyle = .crossDissolve
                            vc.popupType = "subscription_cancel_alert"
                            vc.delegate = self
                            UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                
                               print("testing...")
                            })
                        }
                    }

                }
                
            }
        }else if currentPackage?.is_cancelled == "1"{
            if Globals.appConfigPopups != nil {
                if (Globals.appConfigPopups?.PopupList.first?.subscription_cancel_alert) != nil
                {
                    DispatchQueue.main.async {
                        
                        let story = UIStoryboard(name: "Login", bundle: nil)
                        if let vc = story.instantiateViewController(withIdentifier: "SubscriptionPopupViewController") as? SubscriptionPopupViewController {
                            vc.modalPresentationStyle = .overCurrentContext
                            vc.modalTransitionStyle = .crossDissolve
                            vc.popupType = "subscription_recancel_alert"

                            UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                
                               print("testing...")
                            })
                        }
                    }
                }
                
            }
        }
        
//        if Globals.loggedInUser?.login_type == "phone"
//        {
//            Utils().showVerifyOTPView(delegate: self)
//        }
//        else {
//            if ((Globals.loggedInUser?.password == nil) || (Globals.loggedInUser?.password?.count == 0)) {
//                Utils().showSetPasswordView(delegate: self)
//                return
//            }
//            Utils().showSetPasswordView(delegate: self)
//        }
    }
    
    // Sign Out
    @IBAction func signOutAction(_ button : UIButton) {

        DispatchQueue.main.async {
            CoreDataHandler().removeAllDownloadedVideo()
            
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
        //    AnalyticsHandler.trackMoEngageEvent(eventName: "LogOut", attributes: logInAttributes)

            
            let story = UIStoryboard(name: "Login", bundle: nil)
            if let vc = story.instantiateViewController(withIdentifier: "LogoutViewController") as? LogoutViewController {
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                   
                })
            }
        }
    }
    
    // Delete Account
    @IBAction func deleteAccountAction(_ button : UIButton) {
        let story = UIStoryboard(name: "Settings", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "DeleteAccountViewController")
        self.navigationController?.pushViewController(screen, animated: true)
    }
}

extension SettingsViewController: SetPasswordViewControllerDelegate {
    func setPasswordSuccessfully() {
        
    }
}

extension SettingsViewController: VerifyOTPViewControllerDelegate {

    func verifyOTPFailed()
    {
        
        
    }
    
    func verifyOTP() {
        DispatchQueue.main.async {
            self.reloadProfile()
        }
    }
}

extension SettingsViewController: EmailVerifyViewControllerDelegate{
    func verifyEmail() {
        DispatchQueue.main.async {
            self.reloadProfile()
        }
    }
}

extension SettingsViewController : VerifyPasswordViewControllerDelegate {
    
    func verifyPasswordFailed()
    {
        
    }
    
    func verifyPassword() {
        self.cancelSubscription()
    }
}


extension SettingsViewController : CustomSegmentedControlDelegate {
    func change(to index: Int) {
        print("Next index is - \(index)")
        if (index == 0) {            // App Settings
            GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Setting")
            viewAppSettings.isHidden = false
            viewAccountSettings.isHidden = true
            view.bringSubviewToFront(viewAppSettings)
        }
        else if ( index == 1) {        // Account
            GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Profile")
            viewAppSettings.isHidden = true
            viewAccountSettings.isHidden = false
            DispatchQueue.main.async {
                self.reloadProfile()
            }
            if Globals.isSubscribe == true {
                self.nextBillingDetailsBtn.isHidden = false
                //self.cancelSubscriptionBtn.isHidden = false
                
                if self.currentPackage?.auto_renew == "1" {
                    self.cancelSubscriptionBtn.isHidden = false
                } else {
                    self.cancelSubscriptionBtn.isHidden = true
                }
                self.signoutBtn.isHidden = true
                self.subscribeNowBtn.isHidden = true

                self.optionBtnStackView.removeArrangedSubview( self.subscribeNowBtn)
                
                self.optionBtnStackView.addArrangedSubview(self.nextBillingDetailsBtn)
                self.optionBtnStackView.addArrangedSubview(self.cancelSubscriptionBtn)
                self.optionBtnStackView.addArrangedSubview(self.signoutBtn)


            }
            else {
                self.subscribeNowBtn.isHidden = false
                self.nextBillingDetailsBtn.isHidden = true
                self.cancelSubscriptionBtn.isHidden = true
                self.signoutBtn.isHidden = true

                self.optionBtnStackView.removeArrangedSubview( self.nextBillingDetailsBtn)
                self.optionBtnStackView.removeArrangedSubview( self.cancelSubscriptionBtn)

                self.optionBtnStackView.addArrangedSubview(self.subscribeNowBtn)
                self.optionBtnStackView.addArrangedSubview(self.signoutBtn)

            }
            view.bringSubviewToFront(viewAccountSettings)
        }
    }
    
    func updateSettings(quailty:String, notificaton:String, downlaod:String, autoplay:String, language:String, completion : @escaping (Bool) -> Void) {
        
        DispatchQueue.global(qos: .background).async {
            
            if let id = Globals.loggedInUser?.id {
                HTTPRequests.updateSettings(userId: "\(id)", videoQuality: quailty, notificatonStatus: notificaton, downlaodStatus: downlaod, autoplayStatus: autoplay, language: language) { result, error in
                    completion(result)
                }
            }
            else {
                completion(false)
            }
        }
    }
    
    @objc func switchChanged(mySwitch: UISwitch) {
        
        let value = mySwitch.isOn
        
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
            mySwitch.isOn = !value
            self.tableViewApp.reloadData()

            
            return
        }
        
        if mySwitch.tag == 101
        {
            self.updateSettings(quailty: value ? "1" : "0", notificaton: "", downlaod: "", autoplay: "", language: "") { result in
                DispatchQueue.main.async {
                    if result == true {
                        UserDefaults.standard.set(value, forKey: "isOnHDQualityVideoDownload")
                        Globals.isOnHDQualityVideoDownload = value
                    }
                    else {
                        mySwitch.isOn = !value
                    }
                    self.tableViewApp.reloadData()

                }
            }
            
        }
        else if mySwitch.tag == 102
        {
            self.updateSettings(quailty: "", notificaton: value ? "1" : "0", downlaod: "", autoplay: "", language: "") { result in
                DispatchQueue.main.async {
                    if result == true {
                        UserDefaults.standard.set(value, forKey: "isOnNotifications")
                        Globals.isOnNotifications = value
                    }
                    else {
                        mySwitch.isOn = !value
                    }
                    self.tableViewApp.reloadData()

                }
            }
            
        }
        else if mySwitch.tag == 103
        {
            self.updateSettings(quailty: "", notificaton: "", downlaod: "", autoplay: value ? "1" : "0", language: "") { result in
                DispatchQueue.main.async {
                    if result == true {
                        UserDefaults.standard.set(value, forKey: "isAutoPlay")
                        Globals.isAutoPlay = value
                    }
                    else {
                        mySwitch.isOn = !value
                    }
                    self.tableViewApp.reloadData()

                }
            }
            
        }
        else if mySwitch.tag == 104
        {
            self.updateSettings(quailty: "", notificaton: "", downlaod: value ? "1" : "0", autoplay: "", language: "") { result in
                DispatchQueue.main.async {
                    if result == true {
                        UserDefaults.standard.set(value, forKey: "isDownloads")
                        Globals.isDownloads = value
                    }
                    else {
                        mySwitch.isOn = !value
                    }
                    self.tableViewApp.reloadData()

                }
            }
        }
        
    }
    
    func clearContinueWatching () {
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
        
        if let userId = Globals.loggedInUser?.id {
         
            HomeRequest().clearContinueWatchList(userId: "\(userId)", contentId: "-1", cat_id: "", completion: { response, message in
                
                if response == true {
                    DispatchQueue.main.async {
//                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ReloadHomeNotification"), object: nil)
                        Globals.isClearAll = true
                        Utils.showMessagePop(message: "Clear continue watching videos successfully", type: 2)
                    }
                }
            })
        }
        
        
    }
}

extension SettingsViewController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return appSettingsList.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if let item = appSettingsList[indexPath.section] as? SettingsItem {
            if let cell = tableView.dequeueReusableCell(withIdentifier: "SettingsViewCell", for: indexPath) as? SettingsViewCell {
                cell.selectionStyle = .none
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.textProperties.alignment = .natural
                    config.textProperties.color = .white
                    config.textProperties.font = UIFont.systemFont(ofSize: 16)
                } else {
                    // Fallback on earlier versions
                }
                
                cell.labelTitle.text = item.title


                if item.title == "HD Quality Video Download"
                {

                    cell.switchContr.isOn = Globals.isOnHDQualityVideoDownload
                    cell.labelSubTitle.text = Globals.isOnHDQualityVideoDownload ? "On" : "Off"
                    cell.switchContr.isHidden = false
                    cell.arrowImageView.isHidden = true
                    cell.switchContr.tag = 101
//                    cell.switchContr.addTarget(self, action: #selector(switchChanged), for: UIControl.Event.valueChanged)


                }
                else if item.title == "Notifications"
                {
                    cell.switchContr.isOn = Globals.isOnNotifications
                    cell.labelSubTitle.text = Globals.isOnNotifications ? "On" : "Off"
                    cell.switchContr.isHidden = false
                    cell.arrowImageView.isHidden = true
                    cell.switchContr.tag = 102
                    cell.switchContr.addTarget(self, action: #selector(switchChanged), for: UIControl.Event.valueChanged)

                }
                else if item.title == "Auto Play"
{
//                    cell.switchContr.isOn = Globals.isAutoPlay
//                    cell.labelSubTitle.text = Globals.isAutoPlay ? "On" : "Off"
                    
                    cell.switchContr.isOn = Globals.isAutoPlay
                    cell.labelSubTitle.text = Globals.isAutoPlay ? "On" : "Off"

                    cell.switchContr.isHidden = false
                    cell.arrowImageView.isHidden = true
                    cell.switchContr.tag = 103
                    cell.switchContr.addTarget(self, action: #selector(switchChanged), for: UIControl.Event.valueChanged)


                }
//                else if item.title == "Downloads"{
//                    cell.switchContr.isOn = Globals.isDownloads
//                    cell.labelSubTitle.text = Globals.isDownloads ? "WIFI only - On" : "Mobile Data"
//                    cell.switchContr.isHidden = false
//                    cell.arrowImageView.isHidden = true
//                    cell.switchContr.tag = 104
//                    cell.switchContr.addTarget(self, action: #selector(switchChanged), for: UIControl.Event.valueChanged)
//
//                }
                else if item.title == "Parental Lock"
                {
                    print("parentalStatus:-",Globals.loggedInUser?.is_parental)
                    if Globals.loggedInUser?.is_parental == 1 {
                        cell.labelSubTitle.text = "Enabled"
                    }
                    else if Globals.loggedInUser?.is_parental == 2 {
                        cell.labelSubTitle.text = "Disabled"
                    }
                    else {
                        cell.labelSubTitle.text = item.detail
                    }
                    cell.switchContr.isHidden = true
                    cell.arrowImageView.isHidden = false
                }
                else if item.title == "Continue Watching"
                {
                    cell.labelSubTitle.text = item.detail
                    cell.switchContr.isHidden = true
                    cell.arrowImageView.isHidden = false
                }
//                else if item.title == "Activate Tv Code"
//                {
//                    cell.labelSubTitle.text = item.detail
//                    cell.switchContr.isHidden = true
//                    cell.arrowImageView.isHidden = false
//                }
                else if item.title == "Preferred Regional Language"
                {
                    cell.labelSubTitle.text = Globals.preferredRegionalLanguage.count > 0 ?  Globals.preferredRegionalLanguage : "None"
                    cell.switchContr.isHidden = true
                    cell.arrowImageView.isHidden = false
                }
                
                
                return cell
            }
            else {
                let cell = UITableViewCell(style: .default, reuseIdentifier: "SettingsViewCell")
                cell.selectionStyle = .none
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    cell.contentConfiguration = config
                    config.text = item.title
                } else {
                    // Fallback on earlier versions
                }
                return cell
            }
        }
        else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: "SettingsViewCell")
            cell.selectionStyle = .none
            if #available(iOS 14.0, *) {
                var config = cell.defaultContentConfiguration()
                config.text = "no item"
                cell.contentConfiguration = config

            } else {
                // Fallback on earlier versions
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if indexPath.section == 0
        {
            let story = UIStoryboard(name: "Settings", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "PreferredRegionalLanguageViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
        else if indexPath.section == 3
        {
       
            if  Globals.isSubscribe == false {
                Utils.showMessagePop(message: "Please subscribe to continue for set Parental Lock", type: 3)
            }
            else {
                if Globals.loggedInUser?.login_type == "email" || Globals.loggedInUser?.login_type == "social"
                {
                    if ((Globals.loggedInUser?.password == nil) || (Globals.loggedInUser?.password?.count == 0)) {
                        Utils().showSetPasswordView(delegate: self)
                        return
                    }
                }
                
                if Globals.loggedInUser?.is_parental == 1 {
                    let story = UIStoryboard(name: "Settings", bundle: nil)
                    let screen = story.instantiateViewController(withIdentifier: "ParentalLockSectionViewController")
                    self.navigationController?.pushViewController(screen, animated: true)
                }
                else if Globals.loggedInUser?.is_parental == 2 {
                    let story = UIStoryboard(name: "Settings", bundle: nil)
                    let screen = story.instantiateViewController(withIdentifier: "ParentalLockSectionViewController")
                    self.navigationController?.pushViewController(screen, animated: true)
                }
                else {
                    let story = UIStoryboard(name: "Settings", bundle: nil)
                    let screen = story.instantiateViewController(withIdentifier: "ParentalLockViewController")
                    self.navigationController?.pushViewController(screen, animated: true)
                }
                
            }
        }
        else if indexPath.section == 4
        {
            let story = UIStoryboard(name: "Home", bundle: nil)
            if let vc = story.instantiateViewController(withIdentifier: "PopUpViewController") as? PopUpViewController {
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
                vc.message = "Are you sure want to clear history"
                vc.viewType = 5
                vc.delegate = self
                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                   
                })
            }
        }
//        else if indexPath.section == 5 // activate tv code
//        {
//            let story = UIStoryboard(name: "Settings", bundle: nil)
//            if let vc = story.instantiateViewController(withIdentifier: "ActivateTvCode") as? ActivateTvCode {
//                vc.modalPresentationStyle = .overCurrentContext
//                vc.modalTransitionStyle = .crossDissolve
//                UIApplication.topViewController()?.present(vc, animated: true, completion: {
//                   
//                })
//            }
//        }
    }
}
