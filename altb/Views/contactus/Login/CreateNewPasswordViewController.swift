//
//  CreateNewPasswordViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 21/11/22.
//

import UIKit
import SVGKit
class CreateNewPasswordViewController: UIViewController {
    
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var passwordNotMatchLabel: UILabel!
    @IBOutlet weak var newPasswordTextField: UITextField!
    @IBOutlet weak var eyebutton2: UIButton!
    @IBOutlet weak var headerLogo: UIImageView!
    
    @IBOutlet weak var eyebutton1: UIButton!
    @IBOutlet weak var uppercaseLabel: UILabel!
    @IBOutlet weak var createNewPasswordLabel: UILabel!
    @IBOutlet weak var createPasswordLabel: UILabel!
    @IBOutlet weak var confirmPasswordLabel: UILabel!
    var loginUserModel : LoginUser? = nil
    var isFrom = ""
    
    var mailAddress = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        confirmPasswordTextField.layer.borderWidth = 2.0
        newPasswordTextField.layer.borderWidth = 2.0
        saveButton.layer.cornerRadius = 8
        passwordNotMatchLabel.isHidden = true
        
        
        if let config = Globals.appConfig?.Form.first?.signin{
            let svg = URL(string: config.logo.ios ?? "")
            if config.logo.is_allow == 1{
//                let data = try? Data(contentsOf: svg!)
//                let receivedimage: SVGKImage = SVGKImage(data: data)
//                headerLogo.image = receivedimage.uiImage
//                headerLogo.setImageWithURLAlamofire(svg, placeholderImageName: "")
            }
            
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password{
            if config.heading?.is_allow == 1{
                createNewPasswordLabel.text = config.heading?.text
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password{
            if config.description?.is_allow == 1{
                uppercaseLabel.text = config.description?.text
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password{
            if config.new_password?.is_allow == 1{
                createPasswordLabel.text = config.new_password?.text
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password{
            if config.confirm_password?.is_allow == 1{
                confirmPasswordLabel.text = config.confirm_password?.text
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.profileEmailVerify{
            if config.submit_btn?.is_allow == 1{
                saveButton.setTitle(config.submit_btn?.text, for: .normal)
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password{
            confirmPasswordTextField.placeholder = config.confirm_password?.text
        }
        if let config  = Globals.appConfigPopups?.PopupList.first?.create_password{
            newPasswordTextField.placeholder = config.confirm_password?.placeholder
        }
        eyebutton1.isSelected = true
        eyebutton2.isSelected = true
        self.newPasswordTextField.isSecureTextEntry = true
        self.confirmPasswordTextField.isSecureTextEntry = true
        self.eyebutton1.setImage(UIImage(named: "eye-closed"), for: .normal)
        self.eyebutton2.setImage(UIImage(named: "eye-closed"), for: .normal)
        setupDoneButtonForKeyboard()

    }
    func setupDoneButtonForKeyboard() {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(doneButtonTapped))
        
        toolbar.items = [flexSpace, doneButton]
        
        newPasswordTextField.inputAccessoryView = toolbar
        confirmPasswordTextField.inputAccessoryView = toolbar
    }
    @objc func doneButtonTapped() {
        view.endEditing(true) // Dismiss the keyboard
    }
    
    @IBAction func btnEye1Click(_ sender: Any) {
        if self.eyebutton1.isSelected {
            eyebutton1.isSelected = false
            DispatchQueue.main.async {
                self.eyebutton1.setImage(UIImage(named: "eye-closed"), for: .normal)
                //                            self.eyeButton.setImage(image, for: .normal)
                self.newPasswordTextField.isSecureTextEntry = true
            }
            
        }else {
            eyebutton1.isSelected = true
            DispatchQueue.main.async {
                self.eyebutton1.setImage(UIImage(named: "eye-on"), for: .normal)
                //                            self.eyeButton.setImage(image, for: .normal)
                self.newPasswordTextField.isSecureTextEntry = false
            }
        }
    }
    
    @IBAction func btnEye2Click(_ sender: Any) {
        if self.eyebutton2.isSelected {
            eyebutton2.isSelected = false
            DispatchQueue.main.async {
                self.eyebutton2.setImage(UIImage(named: "eye-closed"), for: .normal)
                //                            self.eyeButton.setImage(image, for: .normal)
                self.confirmPasswordTextField.isSecureTextEntry = true
            }
            
        }else {
            eyebutton2.isSelected = true
            DispatchQueue.main.async {
                self.eyebutton2.setImage(UIImage(named: "eye-on"), for: .normal)
                //                            self.eyeButton.setImage(image, for: .normal)
                self.confirmPasswordTextField.isSecureTextEntry = false
            }
        }
    }
    
    @IBAction func saveButtonAction(_ sender: Any) {
        if newPasswordTextField.text != confirmPasswordTextField.text {
            self.passwordNotMatchLabel.isHidden = false
            let myColor = UIColor.red
            self.newPasswordTextField.layer.borderColor = myColor.cgColor
            self.confirmPasswordTextField.layer.borderColor = myColor.cgColor
        }
        else if !AppHelper.isValidPassword(password: newPasswordTextField.text ?? "") {
            //            Toast.showToast(message: "Your password must contain at least 8 character and include at least one UPPERCASE letter, one LOWERCASE letter,one NUMBER and one SPECIAL CHARACTER. (A-Z, a-z, 0-9, @$%&amp; #_?)", controller: UIApplication.topViewController()!)
            if isFrom == "Link Email"{
                self.dismiss(animated: false){
                    Toast.showToast(message: Globals.appConfig?.Others?.password_policy?.description ?? "", controller: UIApplication.topViewController()!)
                }
            }else{
                Toast.showToast(message: Globals.appConfig?.Others?.password_policy?.description ?? "", controller: UIApplication.topViewController()!)
            }
            
            //Utils.showMessagePop(message: "Your password must contain at least 8 character and include at least one UPPERCASE letter, one LOWERCASE letter,one NUMBER and one SPECIAL CHARACTER. (A-Z, a-z, 0-9, @$%&amp; #_?)", type: 1)
        }
        else {
            self.passwordNotMatchLabel.isHidden = true
            let myColor = UIColor.white
            self.newPasswordTextField.layer.borderColor = myColor.cgColor
            self.confirmPasswordTextField.layer.borderColor = myColor.cgColor
            LoginRequest().hitResetPassword(loginModel: loginUserModel, newPassword: newPasswordTextField.text ?? ""){ (status) in
                DispatchQueue.main.async {
                    if status {
                        if self.isFrom == "Link Email"{
                            self.dismiss(animated: false){
                                let vc = self.storyboard?.instantiateViewController(withIdentifier: "ForgotPasswordBTSViewController") as! ForgotPasswordBTSViewController
                                vc.emailAddress = self.mailAddress
                                vc.isFrom = self.isFrom
                                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                })
                            }
                        }else{
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "ForgotPasswordBTSViewController") as! ForgotPasswordBTSViewController
                            self.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                }
            }
        }
    }
}
