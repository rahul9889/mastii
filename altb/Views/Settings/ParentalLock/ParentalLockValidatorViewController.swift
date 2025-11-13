//
//  ParentalLockValidatorViewController.swift
//  altb
//
//  Created by Rajeev on 16/12/22.
//

import UIKit
import VKPinCodeView
import SVGKit
protocol ParentalLockValidatorDelegate:AnyObject {
    func playContentValidate(validate : Bool)
}

class ParentalLockValidatorViewController: UIViewController, SetPasswordViewControllerDelegate {
    func setPasswordSuccessfully() {
        
    }
    @IBOutlet weak var parentalLockPinView : UIView!
    @IBOutlet weak var resetPinButton: UIButton!
    @IBOutlet weak var enterPinForPlayVideoLabel: UILabel!
    @IBOutlet weak var headerLogo: UIImageView!
    @IBOutlet weak var errorLabel : UILabel!
    var pinView: VKPinCodeView!
    var pinCode = ""
    
    weak var delegate:ParentalLockValidatorDelegate?
    weak var parentController: UIViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
		self.errorLabel.isHidden = true
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(backgroundTap))
        tapGestureRecognizer.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapGestureRecognizer)
        
        self.parentalLockPinViewUI()
        
        if let config = Globals.appConfigPopups?.PopupList.first?.verify_parental{
            if config.logo.is_allow == 1 {
//                headerLogo.setImageWithURLAlamofire(config.logo.ios ?? "altLogo")
//                if headerLogo.image == nil {
                    headerLogo.image = UIImage(named: "masti_169 (1)")
//                }
            }else{
                headerLogo.isHidden = true
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.verify_parental{
                if config.heading?.is_allow == 1{
                            enterPinForPlayVideoLabel.text = config.heading?.text
                        }else{
                            enterPinForPlayVideoLabel.isHidden = true
                        }
                }
        if let config = Globals.appConfigPopups?.PopupList.first?.verify_parental{
            if config.reset_btn?.is_allow == 1{
                let underlineAttribute = [NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue]
                let underlineAttributedString = NSAttributedString(string: config.reset_btn?.text ?? "", attributes: underlineAttribute)
                resetPinButton.setAttributedTitle(underlineAttributedString, for: .normal)
            }else{
                resetPinButton.isHidden = true
            }
        }
           
    }
    @objc func backgroundTap(_ sender: UITapGestureRecognizer) {
        self.view.endEditing(true)
    }
    
    @IBAction func cancelButtonPressed(_ button : UIButton) {
        self.dismiss(animated: false) {
            self.delegate?.playContentValidate(validate: false)

        }
    }
    
    @IBAction func playButtonPressed(_ button : UIButton) {
        if let userId = Globals.loggedInUser?.id {
            if Globals.parentalLockPIN.count == 0 {
                
                DispatchQueue.global(qos: .background).async {
                    HTTPRequests.validateParentalPin(userId: "\(userId)", pin: self.pinCode) {  result, response in
                        
                        DispatchQueue.main.async {
                            if result == true {
                                Globals.parentalLockPIN = self.pinCode

                                self.dismiss(animated: false) {
                                    self.delegate?.playContentValidate(validate: true)
                                }
                            }
                            else {
//                                self.dismiss(animated: false) {
//                                    self.delegate?.playContentValidate(validate: true)
//                                }
								self.pinCode = ""
								self.pinView.resetCode()
								self.errorLabel.isHidden = false
								self.errorLabel.text = "Incorrect PIN"
								Toast.show(message: "Incorrect PIN", controller: self)
                            }
                        }
                    }
                }
            }
            else {
                if Globals.parentalLockPIN == self.pinCode {
                    self.dismiss(animated: false) {
                        self.delegate?.playContentValidate(validate: true)
                    }
                }
                else {
                    self.pinCode = ""
                    self.pinView.resetCode()
                    self.errorLabel.isHidden = false
                    self.errorLabel.text = "Incorrect PIN"
//                    self.dismiss(animated: false) {
//                    }
                }
            }
        }
    }
    
    @IBAction func forgotButtonPressed(_ button : UIButton) {
        
        self.dismiss(animated: false) {
            
            DispatchQueue.main.async {
                let story = UIStoryboard(name: "Settings", bundle: nil)
                let screen = story.instantiateViewController(withIdentifier: "ParentalLockViewController") as! ParentalLockViewController
                screen.forgotPin = true
                screen.navigationController?.navigationBar.isHidden = true
                if let topController = UIApplication.topViewController() {
                    print("The view controller you're looking at is: \(topController)")
//                    if topController.isKind(of: ParentalLockViewController.self) == false
//                    {
//                        UIApplication.topViewController()?.present(screen, animated: true, completion: {
//                            
//                        })
//                    }
                    if let topController = UIApplication.topViewController(),
                       topController.isKind(of: ParentalLockViewController.self) == false,
                       let navigationController = topController.navigationController {
                        
                        navigationController.pushViewController(screen, animated: true)
                    }
                    screen.navigationController?.navigationBar.isHidden = true
                    self.parentController?.navigationController?.pushViewController(screen, animated: true)

                }
            }
//            if Globals.loggedInUser?.login_type == "phone"
//            {
//                if ((Globals.loggedInUser?.password == nil) || (Globals.loggedInUser?.password?.count == 0)) {
//                    Utils().showSetPasswordView(delegate: self)
//                    return
//                }
//
//            }
//            if let userId = Globals.loggedInUser?.id {
//                if let email = Globals.loggedInUser?.email {
//                    DispatchQueue.global(qos: .background).async {
//                        HTTPRequests.emailVerification(userId: "\(userId)", email: email, type: "mail", otp: "") { result, response in
//                            if result == true {
//                                DispatchQueue.main.async {
//                                    let story = UIStoryboard(name: "Home", bundle: nil)
//                                    if let vc = story.instantiateViewController(withIdentifier: "EmailVerifyViewController") as? EmailVerifyViewController {
//                                        vc.modalPresentationStyle = .overCurrentContext
//                                        vc.modalTransitionStyle = .crossDissolve
//
//                                        UIApplication.topViewController()?.present(vc, animated: true, completion: {
//
//                                        })
//                                    }
//                                }
//                            }
//                        }
//                    }
//                }
//            }
        }
    }
    
    func parentalLockPinViewUI()
    {
        pinView = VKPinCodeView()
           pinView.translatesAutoresizingMaskIntoConstraints = false
        parentalLockPinView.addSubview(pinView)
        pinView.spacing = 30
        pinView.leadingAnchor.constraint(equalTo: parentalLockPinView.leadingAnchor, constant: 5).isActive = true
        pinView.trailingAnchor.constraint(equalTo: parentalLockPinView.trailingAnchor, constant: -5).isActive = true
        pinView.centerYAnchor.constraint(equalTo: parentalLockPinView.centerYAnchor).isActive = true
        pinView.heightAnchor.constraint(equalToConstant: 40).isActive = true
        pinView.onSettingStyle = {
            UnderlineStyle(font: UIFont(name: "GothamHTF-Bold", size: 20)!, textColor: .white, errorTextColor: .red, lineColor: .clear, selectedLineColor: .red, lineWidth: 2, errorLineColor: .red)
        }
        
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(backgroundTap))
        tapGestureRecognizer.cancelsTouchesInView = false
        pinView.addGestureRecognizer(tapGestureRecognizer)
        
	pinView.onCodeDidChange = {(_ code: String) in
		self.errorLabel.isHidden = true
	}
        pinView.onComplete = { code, pinView in

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    self.pinCode = code
                    self.playButtonPressed(UIButton())
            }
        }

        pinView.validator = validator(_:)
    }
    
    private func validator(_ code: String) -> Bool {
        
        return !code.trimmingCharacters(in: CharacterSet.decimalDigits.inverted).isEmpty
    }
}
