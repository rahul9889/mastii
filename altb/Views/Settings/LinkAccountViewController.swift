//
//  LinkAccountViewController.swift
//  altb
//
//  Created by Rajeev on 2/18/23.
//

import UIKit
import CountryPickerView

class LinkAccountViewController: UIViewController {
    @IBOutlet weak var buttonSubmit: UIButton!
    @IBOutlet weak var enterMobileTextField: UITextField!
    @IBOutlet weak var countryPickerWidth: NSLayoutConstraint!
    @IBOutlet weak var countryPickerBGView: UIView!
    @IBOutlet weak var countryPickerButton: UIButton!
    @IBOutlet weak var labelHeading: UILabel!
    @IBOutlet weak var labelError: UILabel!


    let cpvInternal = CountryPickerView()
    var isLinkEmail : Bool = false
    var emailId: String = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        
        enterMobileTextField.layer.cornerRadius = 8
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        cpvInternal.delegate = self
        enterMobileTextField.delegate = self
        if self.emailId != ""{
            enterMobileTextField.text = self.emailId
        }
        let color = UIColor.black
        let placeholder = enterMobileTextField.placeholder ?? "" //There should be a placeholder set in storyboard or elsewhere string or pass empty
        enterMobileTextField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [NSAttributedString.Key.foregroundColor : color])
        
        labelError.text = ""
        
        if self.isLinkEmail {
            self.countryPickerWidth.constant = 0
            countryPickerBGView.isHidden = true
            countryPickerButton.isHidden = true
            enterMobileTextField.placeholder = "Please enter Email address"
            labelHeading.text = "Email Verification"
        }else {
            self.countryPickerWidth.constant = 72
            countryPickerBGView.isHidden = false
            countryPickerButton.isHidden = false
            enterMobileTextField.placeholder = "Please enter Mobile"
            labelHeading.text = "Mobile Number Verification"
            enterMobileTextField.keyboardType = .phonePad
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    @IBAction func countryPickerAction(_ sender: Any) {
      //  cpvInternal.showCountriesList(from: self)
    }
    
    @IBAction func submitButtonPressed(_ sender : UIButton) {
        guard let contact = enterMobileTextField.text else {return}

        if contact.isNumeric && self.isLinkEmail == false {
            if self.countryPickerButton.titleLabel?.text == "+91" {
                if contact.count != 10 {
                    Utils.showAlert(message: "Please Enter Valid Mobile Number", completion: nil)
                }else {
                    hitLookUpApi(contact: contact)
                }
            }else {
                if contact.count != 15 {
                    Utils.showAlert(message: "Please Enter Valid Mobile Number", completion: nil)
                }else {
                    hitLookUpApi(contact: contact)
                }
            }
        }else {
            hitLookUpApi(contact: contact)
        }
    }
    
    func hitLookUpApi(contact : String) {
        if contact.isNumeric && self.isLinkEmail == false {
            if let userId = Globals.loggedInUser?.id {
                LoginRequest().hitLookRequest(contact: contact, type: "phone") { status, message in
                    
                    if status == false && message != "Valid Phone" {
//                        LoginRequest().hitResendOtp(/*userID: "\(userId)", */contactNo: contact, type: "phone") { status in
                            HTTPRequests.emailVerification(userId: "\(userId)", email: contact, type: "phone", otp: "") { result, response in
                            DispatchQueue.main.async {
                                self.dismiss(animated: false) {
                                    let story = UIStoryboard(name: "Home", bundle: nil)
                                    
                                    if let vc = story.instantiateViewController(withIdentifier: "VerifyOTPViewController") as? VerifyOTPViewController {
                                        vc.modalPresentationStyle = .overCurrentContext
                                        vc.modalTransitionStyle = .crossDissolve
                                        vc.delegate = self
                                        vc.isLinkMobile = true
                                        vc.phoneNumber = contact
                                        vc.labelText = self.enterMobileTextField.text ?? ""
                                        vc.labelTextCountryCode = self.countryPickerButton.titleLabel?.text ?? ""
                                        UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                        })
                                    }
                                }
                            }
                        }
                    }
                    else {
                        DispatchQueue.main.async {
                            
                            Utils.showMessagePop(message: message ?? "Your mobile number is already linked with other account", type: 1)
                        }
                    }
                }
            }
        }
        else {
            if !AppHelper.isValidEmail(email: contact) {
//                self.labelError.text = "Please Enter Valid Phone Number"
                if self.isLinkEmail == false {
                    self.labelError.text = "Please Enter Valid Mobile Number"
                }
                else{
                    self.labelError.text = "Please Enter Valid Email ID"
                }
            }else {
                if let userId = Globals.loggedInUser?.id {
                    
                    LoginRequest().hitLookRequest(contact: contact, type: "email") { status, message in
                        if status == false {
                            HTTPRequests.emailVerification(userId: "\(userId)", email: contact, type: "mail", otp: "", completionHandler: { status, message in
                                DispatchQueue.main.async {
                                    self.dismiss(animated: false) {
                                        let story = UIStoryboard(name: "Home", bundle: nil)
                                        if let vc = story.instantiateViewController(withIdentifier: "VerifyOTPViewController") as? VerifyOTPViewController {
                                            vc.modalPresentationStyle = .overCurrentContext
                                            vc.modalTransitionStyle = .crossDissolve
                                            vc.delegate = self
                                            vc.isLinkMobile = false
                                            vc.phoneNumber = contact
                                            vc.labelText = self.enterMobileTextField.text ?? ""
                                            //                                        vc.labelTextCountryCode = self.countryPickerButton.titleLabel?.text ?? ""
                                            UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                            })
                                        }
                                    }
                                }
                            })
                        }
                        else {
                            DispatchQueue.main.async {
                                Utils.showMessagePop(message: message ?? "Your email is already linked with other account", type: 1)
                            }
                        }
                        
                    }
                    
                }
            }
        }
    }

    
    @objc func dismissView(){
        self.view.endEditing(true)
        self.dismiss(animated: false) {
            
        }
    }
    
    @IBAction func cancelButtonPressed(_ button : UIButton) {
        self.dismissView()
    }
}

extension LinkAccountViewController : VerifyOTPViewControllerDelegate
{
    func verifyOTP() {
        Utils.showMessagePop(message: "Successful Linked", type: 2)
    }
    
    func verifyOTPFailed() {
        Utils.showMessagePop(message: "failed", type: 1)

    }
}

extension LinkAccountViewController : UITextFieldDelegate
{
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        self.view.endEditing(false)
        self.labelError.text = ""
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let enterMobileTextField = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) ?? ""
        if isLinkEmail == true {
            return true
        }else{
            if self.countryPickerButton.titleLabel?.text == "+91"{
                if enterMobileTextField.count > 10 {
                    return false
                }
            }else{
                if enterMobileTextField.count > 15 {
                    return false
                }
            }
        }
        return true
    }
    
}

extension LinkAccountViewController: CountryPickerViewDelegate {
    func countryPickerView(_ countryPickerView: CountryPickerView, didSelectCountry country: Country) {
        // Only countryPickerInternal has it's delegate set
        //let title = "Selected Country"
        //let message = "Name: \(country.name) \nCode: \(country.code) \nPhone: \(country.phoneCode)"
        self.countryPickerButton.setTitle("\(country.phoneCode)", for: .normal)
    }
}
