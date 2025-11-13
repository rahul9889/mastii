//
//  SetPasswordViewController.swift
//  altb
//
//  Created by Rajeev on 20/12/22.
//

import UIKit
import SVGKit

protocol SetPasswordViewControllerDelegate:AnyObject {
    func setPasswordSuccessfully()
}

class SetPasswordViewController: UIViewController {
    @IBOutlet weak var labelEmailAddress: UILabel!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var textFieldPassword: UITextField!
    @IBOutlet weak var headerLogo: UIImageView!
    @IBOutlet weak var textFieldCPassword: UITextField!

    weak var delegate:SetPasswordViewControllerDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()

        self.labelEmailAddress.text = ""
        if let config = Globals.appConfigMessages?.messages{
            submitButton.setTitle(config.first?.buttonSubmit, for: .normal)
        }
        if let config = Globals.appConfig?.Form.first?.signin{
            let svg = URL(string: config.logo.ios ?? "")
            if config.logo.is_allow == 1{
                let data = try? Data(contentsOf: svg!)
//                let receivedimage: SVGKImage = SVGKImage(data: data)
//                headerLogo.image = receivedimage.uiImage
//                headerLogo.setImageWithURLAlamofire(svg, placeholderImageName: "")
            }
        
        }
        
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password{
            textFieldCPassword.placeholder = config.confirm_password?.text
        }
        if let config  = Globals.appConfigPopups?.PopupList.first?.create_password{
            textFieldPassword.placeholder = config.confirm_password?.placeholder
        }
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
        }
        else {
            self.textFieldPassword.isSecureTextEntry = true
        }
    }
    
    @IBAction func showCPasswordButtonPressed(_ button : UIButton) {
        if self.textFieldCPassword.isSecureTextEntry == true {
            self.textFieldCPassword.isSecureTextEntry = false
        }
        else {
            self.textFieldCPassword.isSecureTextEntry = true
        }
    }

    @IBAction func cancelButtonPressed(_ button : UIButton) {
        self.dismiss(animated: false) {
        }
    }
    
    @IBAction func submitButtonPressed(_ button : UIButton) {
        if self.textFieldPassword.text == self.textFieldCPassword.text
        {
            let pwd =  self.textFieldPassword.text
            
            DispatchQueue.global(qos: .background).async {
                HTTPRequests.setNewPassword(userId: "\(Globals.loggedInUser?.id ?? 0)", password: pwd ?? "") { result, message in
                    
                    DispatchQueue.main.async {
                        
                        if result == true
                        {
                            if let d = UserDefaults.standard.data(forKey: "userData") {
                                do {
                                    if var jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
                                        print(jsonObjects)
                                        jsonObjects["password"] = pwd
                                        let data = try JSONSerialization.data(withJSONObject: jsonObjects)
                                        UserDefaults.standard.set(data, forKey: "userData")
                                    }
                                }catch {
                                }
                            }
                            
                            if ((pwd?.isEmpty) != nil){
                                
                                
                            }
                            
                            Globals.loggedInUser?.password = pwd
                            
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil, userInfo:nil)
                            
                            self.dismissMe(animated: true)
                            
                            self.delegate?.setPasswordSuccessfully()
                            
                            Utils.showMessagePop(message: message ?? "Profile update successfully", type: 2)
                            
                        }
                        else {
                            Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                        }
                    }
                }
            }
        }
        else {
            Utils.showMessagePop(message: "Invalid password", type: 1)

        }
    }
}
