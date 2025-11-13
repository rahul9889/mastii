//
//  ForgotPasswordBTSViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 11/11/22.
//

import UIKit
import SVGKit
class ForgotPasswordBTSViewController: UIViewController {

    @IBOutlet weak var passwordSuccessfullyLabel: UILabel!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var logINButton: UIButton!
    @IBOutlet weak var createNewPasswordLabel: UILabel!
    @IBOutlet weak var successBGView: UIView!
    @IBOutlet weak var backToSigninButton: UIButton!
    @IBOutlet weak var headerLogo: UIImageView!
    var isFrom = ""
    var emailAddress = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        backToSigninButton.layer.cornerRadius = 8
        successBGView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner] // Top right corner, Top left corner respectively
        
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password_success{
            if config.logo.is_allow == 1{
//                headerLogo.setImageWithURLAlamofire(config.logo.ios ?? "")
            }else{
                headerLogo.isHidden = true
            }
        
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password_success{
            let svg = URL(string: config.success_icon.ios ?? "")
            if config.success_icon.is_allow == 1{
                let data = try? Data(contentsOf: svg!)
//                let receivedimage: SVGKImage = SVGKImage(data: data)
//                iconImageView.image = receivedimage.uiImage
                iconImageView.setImageWithURLAlamofire(svg, placeholderImageName: "")
            }else{
                iconImageView.isHidden = true
            }
        
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password_success{
            if config.submit_btn.is_allow == 1{
                logINButton.setTitle(config.submit_btn.text, for: .normal)
            }else{
                logINButton.isHidden = true
            }
            
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password_success{
            if config.heading.is_allow == 1{
                createNewPasswordLabel.text = config.heading.text
            }else{
                createNewPasswordLabel.isHidden = true
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.create_password_success{
            if config.description.is_allow == 1{
                passwordSuccessfullyLabel.text = config.description.text
            }
        }
        
    }
    
    @IBAction func backToSigninButtonAction(_ sender: Any) {
        if self.isFrom == "Link Email"{
            self.dismiss(animated: false){
                self.updateUserData()
                SceneDelegate.getSceneDelegate().showDashboard()
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ReloadProfile"), object: nil, userInfo:nil)
            }
        }else{
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
    func updateUserData () {
        Globals.loggedInUser?.is_mail_verify = "1"
        if let d = UserDefaults.standard.data(forKey: "userData") {
            do {
                if var jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
                    print(jsonObjects)
                    jsonObjects["is_mail_verify"] = "1"
                    jsonObjects["email"] = self.emailAddress
                    Globals.loggedInUser?.email = self.emailAddress
                    let data = try JSONSerialization.data(withJSONObject: jsonObjects)
                    UserDefaults.standard.set(data, forKey: "userData")
                }
            }catch {
            }
        }

        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ProfileUpdateNotification"), object: nil, userInfo:nil)
        
        self.dismiss(animated: false) {
            //self.delegate?.verifyEmail()
            //Utils.showMessagePop(message: "Done! Your Email ID Verified.", type: 2)
        }

    }
    
}
