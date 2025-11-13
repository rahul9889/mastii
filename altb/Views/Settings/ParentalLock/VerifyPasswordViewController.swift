//
//  VerifyPasswordViewController.swift
//  altb
//
//  Created by Rajeev on 17/12/22.
//

import UIKit

protocol VerifyPasswordViewControllerDelegate:AnyObject {
    func verifyPassword()
    func verifyPasswordFailed()
}


class VerifyPasswordViewController: UIViewController {

    @IBOutlet weak var labelEmailAddress: UILabel!
    @IBOutlet weak var lblInvalidPassword: UILabel!
    @IBOutlet weak var textFieldPassword: UITextField!
   
    @IBOutlet weak var showPasswordBtn: UIButton!
    
    weak var delegate:VerifyPasswordViewControllerDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.labelEmailAddress.text = ""
        self.lblInvalidPassword.isHidden = true
        if let email = Globals.loggedInUser?.email {
            if email.count > 0 {
            
                self.labelEmailAddress.text = "for \(email)"
            }
        }
        
        if self.labelEmailAddress.text?.count == 0 {
            if let phone = Globals.loggedInUser?.contact_no {
                if phone.count > 0 {
                    let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"

                    self.labelEmailAddress.text = "for \(userName)"
                }
            }
        }
        
    }
    
    @IBAction func showPasswordButtonPressed(_ button : UIButton) {
        if self.textFieldPassword.isSecureTextEntry == true {
            self.textFieldPassword.isSecureTextEntry = false
//            self.showPasswordBtn.setImage(UIImage(named: "eye-on"), for: .normal)
            if let button = self.showPasswordBtn, let image = UIImage(named: "eye-on") {
                button.setImage(image, for: .normal)
            } else {
                print("Either showPasswordBtn is nil or image not found.")
            }
        }
        else {
            self.textFieldPassword.isSecureTextEntry = true
//            self.showPasswordBtn.setImage(UIImage(named: "eye-closed"), for: .normal)
            if let button = self.showPasswordBtn, let image = UIImage(named: "ic_eye_closed") {
                button.setImage(image, for: .normal)
            } else {
                print("Either showPasswordBtn is nil or image not found.")
            }
        }
    }
    
    @IBAction func cancelButtonPressed(_ button : UIButton) {
        self.dismiss(animated: false) {
            self.delegate?.verifyPasswordFailed()
        }
    }
    
    @IBAction func forgotPasswordButtonPressed(_ button : UIButton) {
        self.dismiss(animated: false) {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "ForrgotPasswordViewController") as! ForrgotPasswordViewController
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func submitButtonPressed(_ button : UIButton) {
        if let password = self.textFieldPassword.text
        {
            if password == Globals.loggedInUser?.password
            {
                self.dismiss(animated: false) {
                    self.lblInvalidPassword.isHidden = true
                    self.delegate?.verifyPassword()
                }
            }
            else {
//                self.dismiss(animated: false) {
                    self.lblInvalidPassword.isHidden = false
//                    self.delegate?.verifyPasswordFailed()
//                }
            }
        }
    }
    
}
