//
//  EmailVerifyPopupViewController.swift
//  altb
//
//  Created by Rajeev on 08/12/22.
//

import UIKit

class EmailVerifyPopupViewController: UIViewController {
    @IBOutlet weak var popView: UIView!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var loginMsgLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    
    var message = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()

        configureView()
        self.continueButton.setTitle("Verify", for: .normal)
        self.messageLabel.text = self.message
        
    }
    override func viewWillAppear(_ animated: Bool) {
        continueButton.isUserInteractionEnabled = true
    }
    
    func configureView(){
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dismissView)))
    }
    
    @objc func dismissView(){
        self.dismiss(animated: false) {
            
        }
    }

    
    @IBAction func cancelButtonPressed(_ button : UIButton) {
        self.dismiss(animated: false) {
            
        }
    }
    
    @IBAction func continueButtonPressed(_ button : UIButton) {
        continueButton.isUserInteractionEnabled = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0){
            self.continueButton.isUserInteractionEnabled = true
        }
        
        
        if let userId = Globals.loggedInUser?.id {
            if let email = Globals.loggedInUser?.email {
                DispatchQueue.global(qos: .background).async {
                    HTTPRequests.emailVerification(userId: "\(userId)", email: email, type: "mail", otp: "") { result, response in
                        if result == true {
                            DispatchQueue.main.async {
                                self.dismiss(animated: false) {
                                    let story = UIStoryboard(name: "Home", bundle: nil)
                                    if let vc = story.instantiateViewController(withIdentifier: "EmailVerifyViewController") as? EmailVerifyViewController {
                                        vc.modalPresentationStyle = .overCurrentContext
                                        vc.modalTransitionStyle = .crossDissolve
//                                        vc.isDeleteAccount = true
                                        UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                           
                                        })
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
