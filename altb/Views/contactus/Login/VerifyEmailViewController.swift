//
//  VerifyEmailViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 21/11/22.
//

import UIKit
import SVGKit
class VerifyEmailViewController: UIViewController {

    @IBOutlet weak var verifyEmailLabel: UILabel!
    @IBOutlet weak var varifiedBGView: UIView!
    @IBOutlet weak var createNewPasswordButton: UIButton!
    @IBOutlet weak var headerLogo: UIImageView!
    
    @IBOutlet weak var checkLogoImageView: UIImageView!
    @IBOutlet weak var emailSuccessFullyLabel: UILabel!
    var loginUserModel : LoginUser? = nil
    var isComingFromSubscription : Bool = false

    
    override func viewDidLoad() {
        super.viewDidLoad()
        createNewPasswordButton.layer.cornerRadius = 8
        varifiedBGView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        if let config = Globals.appConfigPopups?.PopupList.first?.emailVerifySuccess{
            let svg = URL(string: config.logo.ios ?? "")
            if config.logo.is_allow == 1{
                let data = try? Data(contentsOf: svg!)
//                let receivedimage: SVGKImage = SVGKImage(data: data)
//                headerLogo.image = receivedimage.uiImage
//                headerLogo.setImageWithURLAlamofire(svg, placeholderImageName: "")
            }
        
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.emailVerifySuccess{
            if config.heading!.is_allow == 1{
                verifyEmailLabel.text = config.heading?.text
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.emailVerifySuccess{
            if config.description!.is_allow == 1{
                emailSuccessFullyLabel.text = config.description?.text
            }
        }
        
        if let config = Globals.appConfigPopups?.PopupList.first?.emailVerifySuccess{
            if config.submit_btn!.is_allow == 1{
                createNewPasswordButton.setTitle(config.submit_btn?.text, for: .normal)
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.emailVerifySuccess{
            let svg = URL(string: config.success_icon?.icon ?? "")
            if config.success_icon!.is_allow == 1{
                    let data = try? Data(contentsOf: svg!)
//                    let receivedimage: SVGKImage = SVGKImage(data: data)
//                checkLogoImageView.image = receivedimage.uiImage
                checkLogoImageView.setImageWithURLAlamofire(svg, placeholderImageName: "")
    
            }
        }
    }
    
    @IBAction func createNewPasswordButtonAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "CreateNewPasswordViewController") as! CreateNewPasswordViewController
        vc.loginUserModel = loginUserModel
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}
