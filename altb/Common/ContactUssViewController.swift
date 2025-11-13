//
//  ContactUssViewController.swift
//  altb
//
//  Created by Sandeep Kumar on 30/04/24.
//

import UIKit

class ContactUssViewController: UIViewController, UITextViewDelegate {
    
    
   
    
    @IBOutlet weak var subjectTxtfield: UITextField!
    
    @IBOutlet weak var emailLabel: UILabel!
    
    @IBOutlet weak var describeTxtfield: UITextView!
    
    @IBOutlet weak var submitButton: UIButton!

    
    @IBOutlet weak var linkmailBtn: UIButton!
    
    
    @IBOutlet weak var topButtonsView: UIView!
    
    
    @IBOutlet weak var faqButton: UIButton!
    
    
    @IBOutlet weak var contactusButton: UIButton!
    
    @IBOutlet weak var faqLabel: UILabel!
    
    
    @IBOutlet weak var contactUsLabel: UILabel!
    
    
    
    @IBOutlet weak var faqBackView: UIView!
    
    @IBOutlet weak var tableViewFAQ: UITableView!
    let codeSegmented = CustomSegmentedControl()
    var parentfAQConfig = [FAQConfig?]()
    var fAQConfig = FAQConfig()
    var expendedIndicies = Array<Int>()
    var isParentContactusView = true
    var isParentView = true
    var userId = ""
    var mailId = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        reloadProfile()
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "Contact Us")
        emailLabel.layer.cornerRadius = 5
        emailLabel.layer.borderColor = UIColor.white.cgColor
        emailLabel.layer.borderWidth = 1
        subjectTxtfield.layer.cornerRadius = 5
        subjectTxtfield.layer.borderColor = UIColor.white.cgColor
        subjectTxtfield.layer.borderWidth = 1
        describeTxtfield.layer.cornerRadius = 5
        describeTxtfield.layer.borderColor = UIColor.white.cgColor
        describeTxtfield.layer.borderWidth = 1
        submitButton.layer.cornerRadius = 5
        let attributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.lightGray,]
        let attributedPlaceholder = NSAttributedString(string: "E-Mail", attributes: attributes)
        let attributedPlaceholder2 = NSAttributedString(string: "Subject", attributes: attributes)
        let attributedPlaceholder3 = NSAttributedString(string: "Describe", attributes: attributes)
        
        subjectTxtfield.attributedPlaceholder = attributedPlaceholder2
       // describeTxtfield.frame = CGRect(x: 50, y: 100, width: 200, height: 150)
        describeTxtfield.delegate = self
//        describeTxtfield.text = "Describe"
        describeTxtfield.textColor = UIColor.white // Set initial placeholder text color
                //view.addSubview(describeTxtfield)
        describeTxtfield.backgroundColor = UIColor(hex: 0x100E22)
        
        
        
        
        
        tableViewFAQ.delegate = self
        tableViewFAQ.dataSource = self
        
        
        
        
        if let config = Globals.appConfig?.Form.first?.contactus{
        }
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "Contact Us")
        
       
        
     
        
        faqBackView.isHidden = false
//        viewContactUs.isHidden = true
        view.bringSubviewToFront(faqBackView)
        
        
        codeSegmented.backgroundColor = .clear
        codeSegmented.delegate = self
        topButtonsView.addSubview(codeSegmented)
        DispatchQueue.main.async {
            self.codeSegmented.frame = CGRect(x: 0, y: 0, width: self.topButtonsView.frame.width, height: self.topButtonsView.frame.height - 2)
            
            self.codeSegmented.setButtonTitles(buttonTitles: ["FAQS","Contact Us"])
        }
        
        tableViewFAQ.register(UINib(nibName: "FAQsTableCell", bundle: nil), forCellReuseIdentifier: "FAQsTableCell")
        
        tableViewFAQ.register(UINib(nibName: "FAQTableViewCell", bundle: nil), forCellReuseIdentifier: "FAQTableViewCell")
        
        
        
        var frame = CGRect.zero
        frame.size.height = .leastNormalMagnitude
        tableViewFAQ.tableHeaderView = UIView(frame: frame)
        let customBackButton = UIBarButtonItem(image: UIImage(named: "ic_back") , style: .plain, target: self, action: #selector(back(sender:)))
        customBackButton.imageInsets = UIEdgeInsets(top: 2, left: -8, bottom: 0, right: 0)
        navigationItem.leftBarButtonItem = customBackButton
        
        setupDoneButtonForKeyboard()
        
    }
    
    
    
    
    
    func setupDoneButtonForKeyboard() {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(doneButtonTapped))
        
        toolbar.items = [flexSpace, doneButton]
        
        subjectTxtfield.inputAccessoryView = toolbar
        describeTxtfield.inputAccessoryView = toolbar
    }
    @objc func doneButtonTapped() {
        view.endEditing(true) // Dismiss the keyboard
    }
    
    
    
    
    
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        reloadProfile()
        self.prepareFAQList(indx: 0)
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
    func setPlaceholderText() {
            if emailLabel.text == nil || emailLabel.text!.isEmpty {
                emailLabel.text = "Placeholder text"
                emailLabel.textColor = UIColor.lightGray
            }
        }

        // Function to set actual text
        func setActualText(_ text: String) {
            emailLabel.text = text
            emailLabel.textColor = UIColor.black
        }

    
    
    @IBAction func linkEmailButtonAction(_ sender: Any) {
        
        let vc = UIStoryboard(name: "Settings", bundle: nil).instantiateViewController(withIdentifier: "SettingsViewController") as! SettingsViewController
        navigationController?.pushViewController(vc, animated: true)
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
               // self.newEmailView.isHidden = true
                isParentContactusView = true
               // self.contactBottomView.isHidden = true
                self.prepareContactUsList()
            }else{
                self.navigationController?.popViewController(animated: true)
            }
        }
        
        
    }
    
    
    
    func prepareContactUsList(){
        DispatchQueue.main.async {
            
            if let config = Globals.appConfig?.Form.first?.contactus {
                //                print(config.other.attach_screenshot.placeholder)
                if config.heading2.is_allow != 0{
                   // self.labelHeader.text = config.heading2.text
                }
               // self.buttonAttach.setTitle(config.other.attach_screenshot.placeholder, for: .normal)
             //   self.labelQuestion.text = config.other.question.placeholder
               // self.labelDisclaimer.text = config.other.disclaimer.text
                if config.other.is_allow != 0{
                  //  self.buttonPaymentMode.setTitle(config.other.text, for: .normal)
                }
                if config.payment_subscription.is_allow != 0{
                 //   self.buttonSelectQuery.setTitle(config.payment_subscription.text, for: .normal)
                }
               // self.dropIcon.isHidden = false
//                self.buttonPaymentMode.isHidden = false
//                self.txtFieldEnterEmail.isHidden = true
//                self.permission.optionSelected = ""
            }
        }
    }
    
    @IBAction func submitBtn(_ sender: Any) {
//        Utils.showMessagePop(message: "This is not implemented yet", type: 1)
        
        if ((subjectTxtfield.text?.isEmpty) == true) {
            
            Utils.showMessagePop(message: "Fill the required details", type: 1)
        }else if describeTxtfield.text.isEmpty{
            Utils.showMessagePop(message: "Fill the required details", type: 1)
        }
        else{
            sendSubmit()
        }
        
        
       
    }
    
    @objc func reloadProfile() {
        DispatchQueue.main.async { [self] in
            print("Globals.loggedInUser",Globals.loggedInUser)
            if let userData = Globals.loggedInUser
            {
                self.userId = String(userData.id)
                self.mailId = userData.email
                print(userData.id)
                print(userData.email)
                self.emailLabel.text =  userData.email.count > 0 ? "  " + userData.email : "Link email ID"
                //                self.labelGender.text = userData.gender.count > 0 ? userData.gender.capitalized : "Please select gender"
                //                if let dob = userData.dob
                //                {
                //                    self.labelDOB.text = dob.count > 0 ? dob : "Empty"
                //                }
                //                else {
                //                    self.labelDOB.text = "Empty"
                //                }
                //                if userData.contact_no.count > 0 {
                //                    let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
                // self.labelMOB.text = userName
                //                    self.mobileVerified.isHidden = false
                //                    self.linkPhone.isHidden = true
                //                }
                //                else {
                //                    self.labelMOB.text = "Link mobile number"
                //                    self.mobileVerified.isHidden = true
                //                    self.linkPhone.isHidden = false
                //                }
                
                //                self.labelState.text = userData.state
                
                //                self.smsBtn.isSelected = Globals.loggedInUser?.check_sms == "0" ? false : true
                //                self.emailBtn.isSelected = Globals.loggedInUser?.check_email == "0" ? false : true
                //                self.pushBtn.isSelected = Globals.loggedInUser?.check_push == "0" ? false : true
                //                self.whatsappBtn.isSelected = Globals.loggedInUser?.check_whatsapp == "0" ? false : true
                
                //                if !userData.email.isEmpty && userData.is_mail_verify == "0"
                //                {
                ////                    self.emailVerifyView.backgroundColor = UIColor(hex: 0x434343)
                //                    self.emailVerifyBtn.isUserInteractionEnabled = true
                //                    self.emailVerified.isHidden = true
                //                    self.linkEmail.isHidden = true
                //                }
                
//                if !userData.email.isEmpty && userData.is_mail_verify.isEmpty{
                
                
                
                
                
                
                
//                
//                    if !userData.email.isEmpty && userData.is_mail_verify == "1"
//                    {
//                        emailLabel.text =  userData.email.count > 0 ? "  " + userData.email : "Link email ID"
//                        linkmailBtn.isHidden = true
//                    }else{
//                        emailLabel.text = "Add or Verify"
//                        linkmailBtn.setTitle("Add", for: .normal)
//                        linkmailBtn.isHidden = false
//                    }
//                
                
                
                
                
                
                
//                }
//                else if !userData.email.isEmpty && userData.is_mail_verify == "0" {
//                    emailLabel.text = ""
//                    linkmailBtn.setTitle("Tap here to verify mail", for: .normal)
//                    linkmailBtn.isHidden = false
//                }
//                else{
//                    emailLabel.text = ""
//                    linkmailBtn.setTitle("Tap here to add or verify mail", for: .normal)
//                    linkmailBtn.isHidden = false
//                }
                
                
                
                
                if !userData.email.isEmpty{
                    if userData.is_mail_verify == "1"{
                        emailLabel.text =  userData.email.count > 0 ? "  " + userData.email : "  Link email ID"
                        linkmailBtn.isHidden = true
                        submitButton.isUserInteractionEnabled = true
//                        linkmailBtn.layer.borderWidth = 1
//                        linkmailBtn.layer.borderColor = UIColor.white.cgColor
                    }
                    else{
                        emailLabel.text = "  Verify your mail"
                        linkmailBtn.setTitle("Verify", for: .normal)
                        linkmailBtn.isHidden = false
                        linkmailBtn.layer.borderWidth = 1
                        linkmailBtn.layer.borderColor = UIColor.white.cgColor
                        linkmailBtn.layer.cornerRadius = 5
                        submitButton.backgroundColor = UIColor.gray
                        submitButton.isUserInteractionEnabled = false
                    }
                }
                else{
                    emailLabel.text = "  Add E-mail"
                    linkmailBtn.setTitle("Add", for: .normal)
                    linkmailBtn.isHidden = false
                    linkmailBtn.layer.borderWidth = 1
                    linkmailBtn.layer.borderColor = UIColor.white.cgColor
                    linkmailBtn.layer.cornerRadius = 5
                    submitButton.backgroundColor = UIColor.gray
                    submitButton.isUserInteractionEnabled = false
                }
                
                
                
                
                
                
                
                
                
                
                
            }
        }
    }
    
    func sendSubmit(){
        HomeRequest().support( email: mailId, uid: "\(userId)", message : describeTxtfield.text, subject : subjectTxtfield.text ?? "") { (bool, error) in
       //
                                   if let e = error {
                                       Utils.showAlert(message: e, completion: nil)
                                   }
                                   else if ( bool ) {
       
                                       Utils.showMessagePop(message: "Feedback submitted successfully", type: 2)
                                       
//                                       if let config = Globals.appConfig?.Form.first?.contactus {
//       
//                                           DispatchQueue.main.async {
//       
////                                               self.buttonPaymentMode.setTitle(config.payment_subscription.payment_dropdown.placeholder, for: .normal)
//       
////                                               self.buttonSelectQuery.setTitle(config.payment_subscription.query_dropdown.placeholder, for: .normal)
////                                               self.selectedImages = [UIImage]()
////                                               self.imageAttachedHeightConstraints.constant = 0
////                                               if self.permission.optionSelected == "Other"{
////                                                   self.labelCharacterCount.text = "0 / \(config.other.question.word_limit)"
////                                               }else if self.permission.optionSelected == "Payment"{
////                                                   self.labelCharacterCount.text = "0 / \(config.payment_subscription.question.word_limit)"
////                                               }
////                                               self.labelStartTyping.text = "Start to write"
////                                               self.textViewQuestion.text = ""
////                                               self.paymentMode = ""
////                                               self.queryType = ""
////                                               self.question = ""
//                                           }
//                                       }
                                   }
                            }
    }
    
    
}
extension ContactUssViewController : CustomSegmentedControlDelegate {
    func change(to index: Int) {
        print("Next index is - \(index)")
        if (index == 0) {            // FAQs
            faqBackView.isHidden = false
            view.bringSubviewToFront(faqBackView)
        }
        else if ( index == 1) {        // Contact Us
            
            faqBackView.isHidden = true
            //view.bringSubviewToFront(viewContactUs)
        }
    }
}
extension ContactUssViewController : UITableViewDelegate, UITableViewDataSource {
    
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
