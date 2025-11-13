//
//  OtpVerificationViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 02/10/22.
//

import UIKit
import SVGKit
import YouboraLib
import YouboraAVPlayerAdapter
import FirebaseAnalytics

class OtpVerificationViewController: UIViewController {
    @IBOutlet weak var incorectOTPLabel: UILabel!
    @IBOutlet weak var mobileNumberLabel: UILabel!
    @IBOutlet weak var resendButton: UIButton!
    @IBOutlet weak var txtOneTextField: UITextField!
    @IBOutlet weak var txtTwoTextField: UITextField!
    @IBOutlet weak var headerLogo: UIImageView!
    @IBOutlet weak var txtThreeTextField: UITextField!
    @IBOutlet weak var txtFourTextField: UITextField!
    @IBOutlet weak var otpDescriptionLabel: UILabel!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var lblResend: UILabel!
    @IBOutlet weak var numberLabel: UILabel!
    @IBOutlet weak var submitButton: UIButton!
    
    var timer: Timer?
    var totalTime = 120
    var loginUserModel : LoginUser? = nil
    var isCommingFromSubscription = false
    var isCommingFromForgetPassword = false
    var forgetPasswordUserId = ""
    var countryCode = ""
    var package: Package_list?
    var number : String = ""
    var labelText: String?
//    var dob = ""
//    var gender = ""
//    var location: LocationModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        txtOneTextField.delegate = self
        txtTwoTextField.delegate = self
        txtThreeTextField.delegate = self
        txtFourTextField.delegate = self
        submitButton.layer.cornerRadius = 8
        txtOneTextField.layer.cornerRadius = 8
        txtTwoTextField.layer.cornerRadius = 8
        txtThreeTextField.layer.cornerRadius = 8
        txtFourTextField.layer.cornerRadius = 8
        
        incorectOTPLabel.isHidden = true
        //numberLabel.text = labelText + countryCode
        numberLabel.text = "\(countryCode) \(labelText!)"
        //let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"

        //numberLabel.text = userName
        
        if let config = Globals.appConfig?.Form.first?.signin{
            let svg = URL(string: config.logo.ios ?? "")
            if config.logo.is_allow == 1{
                //let data = try? Data(contentsOf: svg!)
                //let receivedimage: SVGKImage = SVGKImage(data: data)
//                headerLogo.setImageWithURLAlamofire(svg, placeholderImageName: "")
            }
        }

        if let config = Globals.appConfigMessages?.messages{
            incorectOTPLabel.text = config.first?.messageOTPValidationError
        }
            
            
        if isCommingFromForgetPassword {
            otpDescriptionLabel.text = "We have sent an OTP on your Email ID"
        }else {
            otpDescriptionLabel.text = "We have sent an OTP on your number"
        }
        
        startOtpTimer()
        //signUpClickHandling()
    }
    private func startOtpTimer() {
        self.totalTime = 120
        self.timer?.invalidate()
        self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
    }
    
    private func stopOtpTimer() {
        self.totalTime = 120
        if ((self.timer?.isValid) != nil) {
            self.timer?.invalidate()
            self.timer = nil
        }
    }
    
    @objc func updateTimer() {
        print(self.totalTime)
        DispatchQueue.main.async {
            self.timerLabel.text = "OTP will expire in \(self.timeFormatted(self.totalTime)) minutes"
        }
        
        if totalTime != 0 {
            totalTime -= 1  // decrease counter timer
            self.lblResend.isHidden = true
            self.resendButton.isHidden = true
            self.timerLabel.isHidden = false
        } else {
            if let timer = self.timer {
                timer.invalidate()
                self.timer = nil
                self.lblResend.isHidden = false
                self.resendButton.isHidden = false
                self.timerLabel.isHidden = true
            }
        }
    }
    
    func timeFormatted(_ totalSeconds: Int) -> String {
        let seconds: Int = totalSeconds % 60
        let minutes: Int = (totalSeconds / 60) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    @IBAction func resendButtonAction(_ sender: Any) {
        startOtpTimer()
        txtOneTextField.text = ""
        txtTwoTextField.text = ""
        txtThreeTextField.text = ""
        txtFourTextField.text = ""
        self.resendButton.isUserInteractionEnabled = true
        
        
        
        let model = loginUserModel
        
        if model == nil {
            guard let email = labelText else {return}
            LoginRequest().hitForgotPassword(userID: "\(Globals.LookUpuserId)", email : email, type: "otp"){ (status,result) in
                DispatchQueue.main.async {
                    if status {
                        print("True Status")
                        self.startOtpTimer()
                        //Utils.showAlert(message: "OTP Sent", completion: nil)
//                        let vc = self.storyboard?.instantiateViewController(withIdentifier: "OtpVerificationViewController") as! OtpVerificationViewController
//                        vc.isCommingFromForgetPassword = true
//                        vc.forgetPasswordUserId = result
//                       // vc.labelText = self.emailTextField.text
//                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                    else {
                        Utils.showAlert(message: result, completion: nil)
                    }
                    
                }
            }
        }else{
            LoginRequest().hitOtpRequest(phone : model!.contact_no, countryCode: model!.country_code){ (response) in
                DispatchQueue.main.async{
                    self.startOtpTimer()
                    Utils.showAlert(message: "OTP Sent", completion: nil)
                }
            }}
        
        
        
//        guard let model = loginUserModel else {return}
//        LoginRequest().hitOtpRequest(phone : model.contact_no, countryCode: model.country_code){ (response) in
//            DispatchQueue.main.async{
//                self.startOtpTimer()
//                Utils.showAlert(message: "Otp sent", completion: nil)
//            }
//        }
    }
    
    @objc func incorectOTP () {
        self.txtOneTextField.layer.borderWidth = 2
        self.txtTwoTextField.layer.borderWidth = 2
        self.txtThreeTextField.layer.borderWidth = 2
        self.txtFourTextField.layer.borderWidth = 2
        let myColor = UIColor.clear
        txtOneTextField.layer.borderColor = myColor.cgColor
        txtTwoTextField.layer.borderColor = myColor.cgColor
        txtThreeTextField.layer.borderColor = myColor.cgColor
        txtFourTextField.layer.borderColor = myColor.cgColor
        self.incorectOTPLabel.isHidden = false
    }
    
    @IBAction func submitButtonAction(_ sender: Any) {
//        self.stopOtpTimer()
        Globals.loadTime = Date().currentTimeMillis()
        let otp = "\(txtOneTextField.text!)\(txtTwoTextField.text!)\(txtThreeTextField.text!)\(txtFourTextField.text!)"
        if isCommingFromForgetPassword {
            
            LoginRequest().hitVerifyOtp(otp: otp, userId : Int64(Globals.LookUpuserId), type: "mail",isComingFromSubscription: isCommingFromSubscription){ (response) in
                DispatchQueue.main.async { [self] in
                    guard response != nil else {
                        self.incorectOTP()
                       // Utils.showAlert(message: "OTP Varification failed", completion: nil)
                        return
                    }
                    let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "VerifyEmailViewController") as? VerifyEmailViewController
                    vc?.loginUserModel = response
                    vc?.isComingFromSubscription = isCommingFromSubscription
                    self.navigationController?.pushViewController(vc!, animated: true)

                }
            }
            
            
            let analyticsManager = AnalyticsManager.shared
            analyticsManager.logEvent(eventId: "SIGN_UP", parameters: [
                "user-Id": Globals.LookUpuserId as NSObject,
                "Device": "ios" as NSObject
            ])
            
            
            
        }else {
            guard let model = loginUserModel else{return}
            LoginRequest().hitVerifyOtp(loginModel : model, otp: otp, type: "phone",isComingFromSubscription: isCommingFromSubscription){ (response) in
                DispatchQueue.main.async {
                    if response == nil {
                        self.incorectOTP()
                    }
                    else {
                        if self.isCommingFromSubscription {
                            DispatchQueue.global(qos: .background).async {
                                
                                HTTPRequests.getSubscribedPackage { response in
                                    DispatchQueue.main.async {
                                        
                                        if let res = response {
                                            Globals.activeSubscribe = res
                                            Globals.isSubscribe = res.is_subscriber == "1" ? true : false
                                                  
                                            if Globals.isSubscribe == true {
                                                let dimensions = ["signin-type" : "Phone-no"]
                                                let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                                let values = ["loadtimes" : NSNumber(value: loadtime)]
//                                                GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                                SceneDelegate.getSceneDelegate().showDashboard()
                                            }
                                            else {
                                                let dimensions = ["signin-type" : "Phone-no"]
                                                let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                                let values = ["loadtimes" : NSNumber(value: loadtime)]
//                                                GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                                self.moveToPaymentScreen()
                                            }
                                        }
                                        else {
                                            let dimensions = ["signin-type" : "Phone-no"]
                                            let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                            let values = ["loadtimes" : NSNumber(value: loadtime)]
//                                            GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                            self.moveToPaymentScreen()
                                        }
                                    }
                                }
                            }
                        }
                        else {
                            if let res = response {
                                LoginRequest().getSubscriptionDetail(res: res, isComingFromSubscription: self.isCommingFromSubscription)
                                self.stopOtpTimer()
                            }
                            else {
                                let dimensions = ["signin-type" : "Phone-no"]
                                let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                let values = ["loadtimes" : NSNumber(value: loadtime)]
//                                GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signin", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                SceneDelegate.getSceneDelegate().showDashboard()
                            }
                        }
                    }
                }
            }
        }
    }
    
    func moveToPaymentScreen() {
        let story = UIStoryboard(name: "Login", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController") as! SubscriptionViewController
        screen.iscomingFromSubscription = true
        screen.SelectedPackagemodel = package
        self.navigationController?.pushViewController(screen, animated: true)
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.stopOtpTimer()
        self.navigationController?.popViewController(animated: true)
    }
    
}

//extension OtpVerificationViewController : UITextFieldDelegate {
//    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
//        if textField == txtOneTextField {
//            if !string.isEmpty {
//                txtOneTextField.text = string
//                txtOneTextField.useUnderline()
//               // txtOneTextField.resignFirstResponder()
//                txtTwoTextField.becomeFirstResponder()
//                return true
//            }
//        }else if textField == txtTwoTextField {
//            if !string.isEmpty {
//                txtTwoTextField.text = string
//                txtTwoTextField.useUnderline()
//               // txtTwoTextField.resignFirstResponder()
//                txtThreeTextField.becomeFirstResponder()
//                return true
//
//            }  else {
//                txtTwoTextField.text = ""
//                txtOneTextField.becomeFirstResponder()
//                return false
//            }
//        } else if textField == txtThreeTextField {
//            if !string.isEmpty {
//                txtThreeTextField.text = string
//                txtThreeTextField.useUnderline()
//               // txtThreeTextField.resignFirstResponder()
//                txtFourTextField.becomeFirstResponder()
//                return true
//            }else {
//                txtThreeTextField.text = ""
//                txtTwoTextField.becomeFirstResponder()
//                return false
//            }
//        }else if textField == txtFourTextField {
//            if !string.isEmpty {
//                txtFourTextField.text = string
//                txtFourTextField.useUnderline()
//                txtFourTextField.resignFirstResponder()
//                return true
//            }else {
//                txtFourTextField.text = ""
//                txtThreeTextField.becomeFirstResponder()
//                return false
//            }
//        }
//        return true
//    }
//}

extension UITextField {

    func useUnderline() {
        let border = CALayer()
        let borderWidth = CGFloat(10.0)
        border.borderColor = UIColor.lightGray.cgColor
        border.frame = CGRect(origin: CGPoint(x: 15,y :self.frame.size.height - borderWidth), size: CGSize(width: self.frame.size.width - 30, height: 2))
        border.borderWidth = 1
        self.layer.addSublayer(border)
        self.layer.masksToBounds = true
    }
}
extension OtpVerificationViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == txtOneTextField {
            if !string.isEmpty {
                txtOneTextField.text = string
                txtOneTextField.useUnderline()
                txtTwoTextField.becomeFirstResponder()
                return false
            }
        } else if textField == txtTwoTextField {
            if !string.isEmpty {
                txtTwoTextField.text = string
                txtTwoTextField.useUnderline()
                txtThreeTextField.becomeFirstResponder()
                return false
            } else {
                txtTwoTextField.text = ""
                txtOneTextField.becomeFirstResponder()
                return false
            }
        } else if textField == txtThreeTextField {
            if !string.isEmpty {
                txtThreeTextField.text = string
                txtThreeTextField.useUnderline()
                txtFourTextField.becomeFirstResponder()
                return false
            } else {
                txtThreeTextField.text = ""
                txtTwoTextField.becomeFirstResponder()
                return false
            }
        } else if textField == txtFourTextField {
            if !string.isEmpty {
                txtFourTextField.text = string
                txtFourTextField.useUnderline()
                txtFourTextField.resignFirstResponder()
                
                // Trigger the submit action when the last digit is entered
                performOtpSubmission()
                return false
            } else {
                txtFourTextField.text = ""
                txtThreeTextField.becomeFirstResponder()
                return false
            }
        }
        return true
    }
    
    private func performOtpSubmission() {
        // Combine the text fields to get the OTP
        let otp = "\(txtOneTextField.text ?? "")\(txtTwoTextField.text ?? "")\(txtThreeTextField.text ?? "")\(txtFourTextField.text ?? "")"
        
        // Ensure the OTP is complete before proceeding
        guard otp.count == 4 else {
            print("Incomplete OTP")
            return
        }
        
        print("Submitting OTP: \(otp)")
        // Call the submit action logic here
        submitButtonAction(self)
    }
}
