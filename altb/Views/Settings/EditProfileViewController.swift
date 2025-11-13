//
//  EditProfileViewController.swift
//  altb
//
//  Created by Rajeev Sharma on 05/10/22.
//

import UIKit

class EditProfileViewController: UIViewController {
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var contentView: UIView!
    
    @IBOutlet weak var checkHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var fnameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var stateTextField: UITextField!
    @IBOutlet weak var genderMale: UIButton!
    @IBOutlet weak var genderFeMale: UIButton!
    @IBOutlet weak var genderNeutral: UIButton!
    @IBOutlet weak var phoneTextField: UITextField!
    @IBOutlet weak var calenderBtn: UIButton!
    @IBOutlet weak var DOBLabel: UILabel!
    
    @IBOutlet weak var smsBtn: UIButton!
    @IBOutlet weak var emailBtn: UIButton!
    @IBOutlet weak var pushBtn: UIButton!
    @IBOutlet weak var whatsappBtn: UIButton!
    //B4B4B4
    @IBOutlet weak var bgViewEmail: UIView!
    @IBOutlet weak var bgViewState: UIView!
    @IBOutlet weak var bgViewMob: UIView!
    
    
    @IBOutlet weak var emailViewHeight: NSLayoutConstraint!
    @IBOutlet weak var phoneViewHeight: NSLayoutConstraint!
    
    
    @IBOutlet weak var selectionTickView: UIView!
    
    @IBOutlet weak var lineView: UIView!
    
    @IBOutlet weak var genderStackView: UIStackView!
    
    @IBOutlet weak var dateOfBirthLabel: UILabel!
    
    @IBOutlet weak var genderLabel: UILabel!
    
    
    @IBOutlet weak var addMobileNoButton: UIButton!
    
    var gender = ""
    var locationModel : LocationModel?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        checkHeightConstraint.constant = 0
        selectionTickView.isHidden = true
        lineView.isHidden = true
        genderLabel.isHidden = true
        genderStackView.isHidden = true
        DOBLabel.isHidden = true
        dateOfBirthLabel.isHidden = true
        calenderBtn.isHidden = true
        phoneTextField.delegate = self
        fnameTextField.delegate = self

        
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "EDIT PROFILE")
        
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(backgroundTap))
        self.contentView.addGestureRecognizer(tapGestureRecognizer)
        
        // Do any additional setup after loading the view.
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
        smsBtn.imageView?.contentMode = .scaleToFill
        self.checkHeightConstraint.constant = 0
        self.getAppRegionConfigs()
        self.userProfile()
        
        
        if Network.reachability?.status != .unreachable
        {
            DispatchQueue.global(qos: .background).async {
                
                Subscription().getLocationDetail(){ (model) in
                    if model != nil {
                        self.locationModel = model
                    }
                }
            }
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        print("viewWillAppear of edit profile view controller")
        NotificationCenter.default.addObserver(self, selector: #selector(refreshProfileNotification(_:)), name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil)
        print("\(Globals.loggedInUser?.state)")
    }
    
    private func setUserEmail(email : String) {
        if email.count > 0 {
            self.emailTextField.text = email
            self.bgViewEmail.backgroundColor = UIColor(hex: 0xB4B4B4)
            self.emailTextField.isUserInteractionEnabled = false
            
        }
        else {
            self.emailTextField.text = ""
            self.bgViewEmail.backgroundColor = UIColor.white
        }
    }
    
    private func setUserState(state : String) {
        self.bgViewState.backgroundColor = UIColor(hex: 0xB4B4B4)
        self.stateTextField.isUserInteractionEnabled = false
        if state.count > 0 {
            self.stateTextField.text = state
        }
        else {
            self.stateTextField.text = ""
            //            self.bgViewState.backgroundColor = UIColor.white
            //            self.stateTextField.isUserInteractionEnabled = true
        }
    }
    
    private func setUserGender(gender : String) {
        self.genderMale.isSelected = false
        self.genderFeMale.isSelected = false
        self.genderNeutral.isSelected = false
        self.genderMale.isUserInteractionEnabled = false
        self.genderFeMale.isUserInteractionEnabled = false
        self.genderNeutral.isUserInteractionEnabled = false
        //        self.genderMale.backgroundColor = UIColor.white
        //        self.genderFeMale.backgroundColor = UIColor.lightGray
        //        self.genderNeutral.backgroundColor = UIColor.white
        
        if gender.lowercased() == "male"
        {
            self.gender = "male"
            self.genderMale.isSelected = true
            self.genderMale.backgroundColor = UIColor(hex: 0xFF9401)
        }
        else if gender.lowercased() == "female"
        {
            self.gender = "female"
            self.genderFeMale.isSelected = true
            self.genderFeMale.backgroundColor = UIColor(hex: 0xFF9401)
        }
        else if gender.lowercased() == "neutral"
        {
            self.gender = "neutral"
            self.genderNeutral.isSelected = true
            self.genderNeutral.backgroundColor = UIColor(hex: 0xFF9401)
        }
    }
    
    private func setUserContactNumber(countryCode : String ,phone : String) {
        self.bgViewMob.backgroundColor = UIColor(hex: 0xB4B4B4)
        
        if phone != "" {
            self.bgViewMob.backgroundColor = UIColor(hex: 0xB4B4B4)
            
            self.phoneTextField.text = countryCode + phone
            self.phoneTextField.isUserInteractionEnabled = false
            self.addMobileNoButton.isUserInteractionEnabled = false
            
        }
        else {
            self.bgViewMob.backgroundColor = UIColor(hex: 0xffffff)
            self.addMobileNoButton.isUserInteractionEnabled = true
            self.phoneTextField.text = ""
            self.phoneTextField.isUserInteractionEnabled = true
        }
    }
    
    private func userProfile() {
        if Globals.loggedInUser != nil
        {
            self.fnameTextField.text = (Globals.loggedInUser?.first_name ?? "")
            
//            self.passwordTextField.text = ""
//            self.confirmPasswordTextField.text = ""
            //self.setUserEmail(email: "")
            self.setUserEmail(email: Globals.loggedInUser?.email ?? "")
            self.setUserState(state: Globals.loggedInUser?.state ?? "")
            
            let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "-" + "\(Globals.loggedInUser?.contact_no ?? "")"
            let ContactNumber = Globals.loggedInUser?.contact_no ?? ""
            let countrycode = Globals.loggedInUser?.country_code ?? ""
            self.setUserContactNumber(countryCode: countrycode, phone: ContactNumber)
            self.setUserGender(gender: Globals.loggedInUser?.gender ?? "")
            
            if let dob = Globals.loggedInUser?.dob
            {
                self.DOBLabel.text = dob.count > 0 ? dob : ""
            }
            self.stateTextField.text = Globals.loggedInUser?.state ?? ""
            self.smsBtn.isSelected = Globals.loggedInUser?.check_sms == "0" ? false : true
            self.emailBtn.isSelected = Globals.loggedInUser?.check_email == "0" ? false : true
            self.pushBtn.isSelected = Globals.loggedInUser?.check_push == "0" ? false : true
            self.whatsappBtn.isSelected = Globals.loggedInUser?.check_whatsapp == "0" ? false : true
            
            if Globals.loggedInUser?.login_type == "phone"  {
                if Globals.loggedInUser!.email != ""{
                    self.emailViewHeight.constant = 48
                }else{
                    self.emailViewHeight.constant = 0
                }
                self.phoneViewHeight.constant = 48
            }
            else {
//                self.phoneViewHeight.constant = 0
                self.emailViewHeight.constant = 48
                
            }
        }
        
    }
    
    @IBAction func showPasswordButton(_ button : UIButton) {
        if self.passwordTextField.isSecureTextEntry == true {
            self.passwordTextField.isSecureTextEntry = false
        }
        else {
            self.passwordTextField.isSecureTextEntry = true
        }
    }
    
    @IBAction func showConfirmPasswordButton(_ button : UIButton) {
        if self.confirmPasswordTextField.isSecureTextEntry == true {
            self.confirmPasswordTextField.isSecureTextEntry = false
        }
        else {
            self.confirmPasswordTextField.isSecureTextEntry = true
        }
    }
    
    @IBAction func editGenderButton(_ button : UIButton) {
        self.genderMale.isSelected = false
        self.genderFeMale.isSelected = false
        self.genderNeutral.isSelected = false
        self.genderMale.backgroundColor = UIColor.white
        self.genderFeMale.backgroundColor = UIColor.white
        self.genderNeutral.backgroundColor = UIColor.white
        
        if button == self.genderMale {
            self.genderMale.isSelected = true
            self.genderMale.backgroundColor = UIColor(hex: 0xFF9401)
            self.gender = "Male"
        }
        else if button == self.genderFeMale {
            self.genderFeMale.isSelected = true
            self.genderFeMale.backgroundColor = UIColor(hex: 0xFF9401)
            self.gender = "Female"
            
        }
        else if button == self.genderNeutral {
            self.genderNeutral.isSelected = true
            self.genderNeutral.backgroundColor = UIColor(hex: 0xFF9401)
            self.gender = "Neutral"
            
        }
    }
    
    @IBAction func stateButton(_ button : UIButton) {
        /*if Globals.appStates.count > 0
         {
         let rows = Globals.appStates.map {$0.name}
         
         // create configuration
         var config = DTStringPickerConfig(color: UIColor.black, background:  UIColor.white)
         config.title = "Choose your state"
         config.alignment = .left
         if let fontTitle = UIFont(name: "GothamHTF-Medium", size: 18)
         {
         config.titleFont = fontTitle
         
         }
         if let fontItem = UIFont(name: "GothamHTF-Book", size: 14)
         {
         config.itemFont = fontItem
         
         }
         DTStringPicker.show(with: config, rowItems: rows.map({ DTStringPickerModelItem(text: $0) }), done: { item in
         print("Item: \(item)")
         self.stateTextField.text = "\(item.text)"
         }, cancel: {
         print("Cancel ===")
         }, from: self)
         }*/
        
        
    }
    
    @IBAction func calenderButton(_ button : UIButton) {
        DatePickerDialog().show("Choose Date of Birth", doneButtonTitle: "OK", cancelButtonTitle: "CANCEL", datePickerMode: .date) { date in
            if let dt = date {
                let formatter = DateFormatter()
                formatter.dateFormat = "MM/dd/yyyy"
                self.DOBLabel.text = formatter.string(from: dt)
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
    }
    
    @IBAction func emailButtonAction(_ button : UIButton) {
        if self.emailBtn.isSelected {
            self.emailBtn.isSelected = false
        }
        else {
            self.emailBtn.isSelected = true
        }
    }
    
    @IBAction func pushButtonAction(_ button : UIButton) {
        if self.pushBtn.isSelected {
            self.pushBtn.isSelected = false
        }
        else {
            self.pushBtn.isSelected = true
        }
    }
    
    @IBAction func whatsAppButtonAction(_ button : UIButton) {
        if self.whatsappBtn.isSelected {
            self.whatsappBtn.isSelected = false
        }
        else {
            self.whatsappBtn.isSelected = true
        }
    }
    
    @IBAction func addMobileNoButtonAction(_ sender: Any) {
        let story = UIStoryboard(name: "Settings", bundle: nil)
        if let vc = story.instantiateViewController(withIdentifier: "LinkAccountViewController") as? LinkAccountViewController {
            vc.isLinkEmail = false
            vc.modalPresentationStyle = .overCurrentContext
            vc.modalTransitionStyle = .crossDissolve
            UIApplication.topViewController()?.present(vc, animated: true, completion: {
               
            })
        }
        
    }
    @IBAction func updateButton(_ button : UIButton) {
        if Network.reachability?.status == .unreachable {
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            vc.viewController = self
            self.present(vc, animated: true)
            return
        }
        
        let fname = self.fnameTextField.text
        var phone = ""
        if let phoneAlready = Globals.loggedInUser?.contact_no, phoneAlready != ""{
            phone = phoneAlready
        }else{
            phone = phoneTextField.text ?? ""
            Globals.loggedInUser?.contact_no = phone
        }
        //let phone = "\(Globals.loggedInUser?.contact_no ?? "")"
        
        let dob = self.DOBLabel.text
        let state = self.stateTextField.text
        let pwd = self.passwordTextField.text
        let cpwd = self.confirmPasswordTextField.text
        
        var email = ""
        if Globals.loggedInUser?.login_type != "phone" {
            email = self.emailTextField.text!
            if email.count == 0 {
                Utils.showMessagePop(message: "Email can't be empty!", type: 1)
                return
            }
        }
        
        var passwordToSend = ""
        if pwd != nil && !pwd!.isEmpty && cpwd != nil && !cpwd!.isEmpty {
            if pwd != cpwd {
                Utils.showMessagePop(message: "Invalid password", type: 1)
                return
            }
            passwordToSend = pwd!
        } else {
            // If password is nil or empty, use the existing password
            passwordToSend = Globals.loggedInUser?.password ?? ""
        }
        
        var age_group = ""
        var dobirth : String = ""
        if let myDOB = dob {
            if myDOB.count > 0 {
                dobirth = myDOB
                let dateFormatter = DateFormatter()
                dateFormatter.locale = Locale(identifier: "en_US_POSIX")
                dateFormatter.dateFormat = "MM/dd/yyyy"
                if let date = dateFormatter.date(from: myDOB) {
                    let year = date.age
                    age_group = "18 - \(year)"
                }
            }
        }
        
        let smsValue = Globals.loggedInUser?.check_sms == "0" ? "0" : "1"
        let emailValue = Globals.loggedInUser?.check_email == "0" ? "0" : "1"
        let pushValue = Globals.loggedInUser?.check_push == "0" ? "0" : "1"
        let WhatsAppValue = Globals.loggedInUser?.check_whatsapp == "0" ? "0" : "1"
        
        var lat = ""
        var long = ""
        if let location = self.locationModel {
            lat = "\(location.latitude ?? 0.0)"
            long = "\(location.latitude ?? 0.0)"
        }
        
        DispatchQueue.global(qos: .background).async {
            HTTPRequests.editProfile(userId: "\(Globals.loggedInUser?.id ?? 0)", email: email , firstName: fname ?? "", lastName: "", contactNo: phone , aboutMe: "", gender: self.gender.lowercased(), ageGroup: age_group, pic: "", ext: "", keywords: "", address: "", lat: lat, long: long, isSms: smsValue, isemail: emailValue, ispush: pushValue, iswhatsapp: WhatsAppValue, password: passwordToSend, dob: dobirth) { result, message in
                
                DispatchQueue.main.async {
                    
                    if result == true {
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil, userInfo:nil)
                        
                        self.dismissMe(animated: true)
                        
                        Utils.showMessagePop(message: message ?? "Profile update successfully", type: 2)
                        
                    } else {
                        Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                    }
                }
                
            }
        }
    }

    @objc func refreshProfileNotification(_ notification: NSNotification) {
        print("refreshVerifyEmail:---")
        print("is_mail_verify:---", Globals.loggedInUser?.is_mail_verify ?? "")
        
        DispatchQueue.main.async {
            self.reloadProfile()
        }
    }
    @objc func reloadProfile() {
        DispatchQueue.main.async {
            print("Globals.loggedInUser",Globals.loggedInUser)
            if let userData = Globals.loggedInUser
            {
                let name = userData.first_name + userData.last_name
                self.fnameTextField.text = name.count > 0  ? userData.first_name + " " + userData.last_name : " "
                if let password = userData.password
                {
                    if password.count > 0 {
                        self.passwordTextField.text = password
                        self.confirmPasswordTextField.text = password
                    }
                    else {
                        self.passwordTextField.text = ""
                        self.confirmPasswordTextField.text = ""
                    }
                }
                else {
                    self.passwordTextField.text = ""
                    self.confirmPasswordTextField.text = ""
                }
               
                if userData.contact_no.count > 0 {
                    let contactNumber = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
                    self.phoneTextField.text = contactNumber
                    self.addMobileNoButton.isUserInteractionEnabled = false
                }
                else {
                    self.phoneTextField.text = "Link mobile number"
                    self.addMobileNoButton.isUserInteractionEnabled = true
                }
            }
        }
    }
    @objc func keyboardWillShow(notification: NSNotification) {
        guard let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue
        else {
            // if keyboard size is not available for some reason, dont do anything
            return
        }
        
        let contentInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: keyboardSize.height , right: 0.0)
        
        scrollView.contentInset = contentInsets
        scrollView.scrollIndicatorInsets = contentInsets
    }
    
    @objc func keyboardWillHide(notification: NSNotification) {
        let contentInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
        
        scrollView.contentInset = contentInsets
        scrollView.scrollIndicatorInsets = contentInsets
    }
    
    @objc func backgroundTap(_ sender: UITapGestureRecognizer) {
        // go through all of the textfield inside the view, and end editing thus resigning first responder
        // ie. it will trigger a keyboardWillHide notification
        self.view.endEditing(true)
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

extension Date {
    var age: Int {
        return Calendar.current.dateComponents([.year], from: self, to: Date()).year!
    }
}

extension EditProfileViewController: UITextFieldDelegate{
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == fnameTextField{
            let maxLength = 50
            let currentString = (textField.text ?? "") as NSString
            let newString = currentString.replacingCharacters(in: range, with: string)
            
            return newString.count <= maxLength
        }
        if textField == phoneTextField{
            
            guard textField == phoneTextField else { return true }
            
            // Allow only numeric characters
            let allowedCharacters = CharacterSet.decimalDigits
            let characterSet = CharacterSet(charactersIn: string)
            if !allowedCharacters.isSuperset(of: characterSet) {
                return false
            }
            
            // Limit input to 10 characters
            let currentText = textField.text ?? ""
            let newLength = currentText.count + string.count - range.length
            return newLength <= 10
            
        }
        
        return true
    }
    
}
