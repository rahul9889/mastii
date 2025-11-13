//
//  ForrgotPasswordViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 11/11/22.
//

import UIKit
import SVGKit
class ForrgotPasswordViewController: UIViewController {

    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var emailTextField: UITextField!
    
    @IBOutlet weak var smsPassworLabel: UILabel!
    @IBOutlet weak var headerLogo: UIImageView!
    var email : String = ""
    var isComingFromSubscription : Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()
        nextButton.layer.cornerRadius = 8
        emailTextField.text = email
        emailTextField.isUserInteractionEnabled = false
        
        if let config = Globals.appConfig?.Form.first?.signin{
            let svg = URL(string: config.logo.ios ?? "")
            if config.logo.is_allow == 1{
                let data = try? Data(contentsOf: svg!)
//                let receivedimage: SVGKImage = SVGKImage(data: data)
//                headerLogo.image = receivedimage.uiImage
//                headerLogo.setImageWithURLAlamofire(svg, placeholderImageName: "")
            }
        
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.forgot_password{
            if config.description?.is_allow == 1{
                smsPassworLabel.text = config.description?.placeholder
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.forgot_password{
            if config.submit_btn?.is_allow == 1 {
                nextButton.setTitle(config.submit_btn?.text, for: .normal)
            }
        }
        
        
    }
    @IBAction func nextButtonAction(_ sender: UIButton) {
        sender.isEnabled = false
                   
        defer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
        sender.isEnabled = true
           }
        }
        guard let email = emailTextField.text else {return}
        LoginRequest().hitForgotPassword(userID: "\(Globals.LookUpuserId)", email : email, type: "otp"){ (status,result) in
            DispatchQueue.main.async {
                if status {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "OtpVerificationViewController") as! OtpVerificationViewController
                    vc.isCommingFromForgetPassword = true
                    vc.isCommingFromSubscription = self.isComingFromSubscription
                    vc.forgetPasswordUserId = result
                    vc.labelText = self.emailTextField.text
                    self.navigationController?.pushViewController(vc, animated: true)
                }
                else {
                    Utils.showAlert(message: result, completion: nil)
                }
                
            }
        }
    }
    

    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}
