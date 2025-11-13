//
//  ParentalLockNewViewController.swift
//  altb
//
//  Created by Shiva Sharma on 25/04/25.
//

import UIKit

class ParentalLockNewViewController: UIViewController, VerifyOTPViewControllerDelegate, SetPasswordViewControllerDelegate, VerifyPasswordViewControllerDelegate {
    func verifyPassword() {
        print("verifyPassword")
        if Globals.loggedInUser?.is_parental == 1 {
//            Globals.loggedInUser?.is_parental = 2
            parentalOnOffSwitch.isOn = false
        }
        else if Globals.loggedInUser?.is_parental == 2 {
//            Globals.loggedInUser?.is_parental = 1
            parentalOnOffSwitch.isOn = true
        }
        else{
//            Globals.loggedInUser?.is_parental = 2
            parentalOnOffSwitch.isOn = false
        }
        
        
        
        
        UserDefaults.standard.set( self.isParentalLockEnabled, forKey: "isParentalLockEnabled")
        Globals.isParentalLockEnabled =  self.isParentalLockEnabled
        
        self.updateParentalLock(isEnabled: self.isParentalLockEnabled, levelPass: "disable")
        
        
    }
    
    
    func verifyPasswordFailed() {
        print("verifyPasswordFailed")
        if Globals.loggedInUser?.is_parental == 1 {
            enableLabel.text = "Enabled"
            changePinBackView.isHidden = false
            viewResBackView.isHidden = false
            parentalOnOffSwitch.isOn = true
        }
        else if Globals.loggedInUser?.is_parental == 2 {
            enableLabel.text = "Disabled"
            changePinBackView.isHidden = true
            viewResBackView.isHidden = true
            parentalOnOffSwitch.isOn = false
        }
        else {
            enableLabel.text = "Parental Lock"
        }
    }
    
    
    
    func setPasswordSuccessfully() {
        print("setPasswordSuccessfully")
    }
    func verifyOTP() {
        print("verifyOTP")
    }
    func verifyOTPFailed() {
        print("verifyOTPFailed")
    }
    

    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var parentalEnableView: UIView!
    @IBOutlet weak var parentalControlLabel: UILabel!
    @IBOutlet weak var enableLabel: UILabel!
    @IBOutlet weak var parentalOnOffSwitch: UISwitch!
    @IBOutlet weak var changePinBackView: UIView!
    @IBOutlet weak var changePinLabel: UILabel!
    @IBOutlet weak var updateNewPinLabel: UILabel!
    @IBOutlet weak var arrowImage: UIImageView!
    @IBOutlet weak var changePINbtn: UIButton!
    @IBOutlet weak var viewResBackView: UIView!
    @IBOutlet weak var arrowImage2: UIImageView!
    @IBOutlet weak var changeViewResLabel: UILabel!
    @IBOutlet weak var restAllLabel: UILabel!
    @IBAction func restBtn(_ sender: Any) {
    }
    
    var isParentalLockEnabled : Bool = false
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        backButton.isHidden = false
        self.navigationController?.navigationBar.isHidden = true
        if Globals.loggedInUser?.is_parental == 1 {
            enableLabel.text = "Enabled"
            changePinBackView.isHidden = false
            viewResBackView.isHidden = false
            parentalOnOffSwitch.isOn = true
        }
        else if Globals.loggedInUser?.is_parental == 2 {
            enableLabel.text = "Disabled"
            changePinBackView.isHidden = true
            viewResBackView.isHidden = true
            parentalOnOffSwitch.isOn = false
        }
        else {
            enableLabel.text = "Parental Lock"
        }
        
        self.navigationController?.navigationBar.isHidden = true
        parentalOnOffSwitch.addTarget(self, action: #selector(switchChanged), for: UIControl.Event.valueChanged)
        parentalOnOffSwitch.onTintColor = UIColor(named: "button_red")
        parentalOnOffSwitch.thumbTintColor = UIColor.orange
        
        
        
        
        //MARK: For restriction
        if let title = Globals.loggedInUser?.restriction_title{
            restAllLabel.text = title
        }else {
            restAllLabel.text = "undefined"
        }
        //MARK: For password
        if Globals.loggedInUser?.is_parental == 1{
            updateNewPinLabel.text = "Update New PIN"
        }else{
            updateNewPinLabel.text = "Create New PIN"
        }
    }
    
    @objc func switchChanged(mySwitch: UISwitch) {
        let value = mySwitch.isOn
        self.isParentalLockEnabled = value
        if Globals.loggedInUser?.login_type == "phone"{
            Utils().showVerifyOTPViewNew(delegate: self, from: "parental")
        }else {
            if ((Globals.loggedInUser?.password == nil) || (Globals.loggedInUser?.password?.count == 0)) {
                Utils().showSetPasswordView(delegate: self)
                return
            }
            Utils().showVerifyPasswordView(delegate: self)
            // TODO enter password.
        }
    }
    @IBAction func backbuttonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    
    @IBAction func changePINAction(_ sender: Any) {
        
        let story = UIStoryboard(name: "Settings", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "ParentalLockViewController")
        self.navigationController?.pushViewController(screen, animated: true)
    }
    
    
    @IBAction func restAction(_ sender: Any) {
        let vc = UIStoryboard(name: "Settings", bundle: nil).instantiateViewController(withIdentifier: "ChangeViewingRestructionsViewController") as? ChangeViewingRestructionsViewController
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    func updateParentalLock(isEnabled:Bool, levelPass:String?) {
        if let user_id = Globals.loggedInUser?.id
        {
//            let level = "\(Globals.loggedInUser?.restriction_level ?? 0)"

            HTTPRequests.createParentalLock(userId:"\(user_id)" , pin: "0000", statue: (isEnabled ? "1" : "2"), level:levelPass ?? "\(Globals.loggedInUser?.restriction_level ?? 0)", parental_id: "", title: "") { result, message in

                DispatchQueue.main.async {

                    if result == true
                    {

                        Globals.isParentalLockEnabled = self.isParentalLockEnabled
                        Globals.loggedInUser?.is_parental = isEnabled ? 1 : 2

                        UserDefaults.standard.set(isEnabled, forKey: "isParentalLockEnabled")
                        self.dismissMe(animated: true)
                        if self.isParentalLockEnabled {
                            Utils.showMessagePop(message: message ?? "Your Parental Lock is enabled", type: 8)
                        }
                        else {
                            Utils.showMessagePop(message: message ?? "Your Parental Lock is disabled", type: 8)
                        }
                        if let d = UserDefaults.standard.data(forKey: "userData") {
                            do {
                                if var jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
                                    print(jsonObjects)
                                    jsonObjects["is_parental"] = Globals.loggedInUser?.is_parental
                                    let data = try JSONSerialization.data(withJSONObject: jsonObjects)
                                    UserDefaults.standard.set(data, forKey: "userData")
                                }
                            }catch {
                            }
                        }
                    }
                    else {
                        Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                    }
                }
            }
        }
    }
    
}
