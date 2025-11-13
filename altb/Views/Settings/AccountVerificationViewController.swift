////
////  OtpVerificationViewController.swift
////  altb
////
////  Created by Shubhasheesh Patel on 02/10/22.
////
//
//import UIKit
//import SVGKit
//
//class AccountVerificationViewController: UIViewController {
//    @IBOutlet weak var incorectOTPLabel: UILabel!
//    @IBOutlet weak var mobileNumberLabel: UILabel!
//    @IBOutlet weak var resendButton: UIButton!
//    @IBOutlet weak var txtOneTextField: UITextField!
//    @IBOutlet weak var txtTwoTextField: UITextField!
//    @IBOutlet weak var headerLogo: UIImageView!
//    @IBOutlet weak var txtThreeTextField: UITextField!
//    @IBOutlet weak var txtFourTextField: UITextField!
//    @IBOutlet weak var otpDescriptionLabel: UILabel!
//    @IBOutlet weak var timerLabel: UILabel!
//    @IBOutlet weak var lblResend: UILabel!
//    @IBOutlet weak var numberLabel: UILabel!
//    @IBOutlet weak var submitButton: UIButton!
//    
//    var timer: Timer?
//    var totalTime = 60
//    var loginUserModel : LoginUser? = nil
//    var isCommingFromSubscription = false
//    var isCommingFromForgetPassword = false
//    var forgetPasswordUserId = ""
//    var countryCode = ""
//    var package: Package_list?
//    var number : String = ""
//    var labelText: String?
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        txtOneTextField.delegate = self
//        txtTwoTextField.delegate = self
//        txtThreeTextField.delegate = self
//        txtFourTextField.delegate = self
//        submitButton.layer.cornerRadius = 8
//        txtOneTextField.layer.cornerRadius = 8
//        txtTwoTextField.layer.cornerRadius = 8
//        txtThreeTextField.layer.cornerRadius = 8
//        txtFourTextField.layer.cornerRadius = 8
//        
//        incorectOTPLabel.isHidden = true
//        //numberLabel.text = labelText + countryCode
//        numberLabel.text = "\(countryCode) \(labelText!)"
//        //let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
//
//        //numberLabel.text = userName
//        
//        if let config = Globals.appConfig?.Form.first?.signin{
//            let svg = URL(string: config.logo.ios ?? "")
//            if config.logo.is_allow == 1{
//                let data = try? Data(contentsOf: svg!)
//                let receivedimage: SVGKImage = SVGKImage(data: data)
//                headerLogo.image = receivedimage.uiImage
//            }
//        }
//
//        if let config = Globals.appConfigMessages?.messages{
//            incorectOTPLabel.text = config.first?.messageOTPValidationError
//        }
//            
//            
//        if isCommingFromForgetPassword {
//            otpDescriptionLabel.text = "We have sent an OTP on your Email ID"
//        }else {
//            otpDescriptionLabel.text = "We have sent an OTP on your number"
//        }
//        
//        startOtpTimer()
//        //signUpClickHandling()
//    }
//    private func startOtpTimer() {
//        self.totalTime = 60
//        self.timer?.invalidate()
//        self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
//    }
//    
//    private func stopOtpTimer() {
//        self.totalTime = 60
//        if ((self.timer?.isValid) != nil) {
//            self.timer?.invalidate()
//            self.timer = nil
//        }
//    }
//    
//    @objc func updateTimer() {
//        print(self.totalTime)
//        self.timerLabel.text = "OTP will expire in \(self.timeFormatted(self.totalTime)) minutes"
//        if totalTime != 0 {
//            totalTime -= 1  // decrease counter timer
//            self.lblResend.isHidden = true
//            self.resendButton.isHidden = true
//            self.timerLabel.isHidden = false
//        } else {
//            if let timer = self.timer {
//                timer.invalidate()
//                self.timer = nil
//                self.lblResend.isHidden = false
//                self.resendButton.isHidden = false
//                self.timerLabel.isHidden = true
//            }
//        }
//    }
//    
//    func timeFormatted(_ totalSeconds: Int) -> String {
//        let seconds: Int = totalSeconds % 60
//        let minutes: Int = (totalSeconds / 60) % 60
//        return String(format: "%02d:%02d", minutes, seconds)
//    }
//    
//    @IBAction func resendButtonAction(_ sender: Any) {
//        startOtpTimer()
//        self.resendButton.isUserInteractionEnabled = true
//        guard let model = loginUserModel else {return}
//        LoginRequest().hitOtpRequest(phone : model.contact_no, countryCode: model.country_code){ (response) in
//            DispatchQueue.main.async{
//                self.startOtpTimer()
//                Utils.showAlert(message: "Otp sent", completion: nil)
//            }
//        }
//    }
//    
//    @objc func incorectOTP () {
//        self.txtOneTextField.layer.borderWidth = 2
//        self.txtTwoTextField.layer.borderWidth = 2
//        self.txtThreeTextField.layer.borderWidth = 2
//        self.txtFourTextField.layer.borderWidth = 2
//        let myColor = UIColor.clear
//        txtOneTextField.layer.borderColor = myColor.cgColor
//        txtTwoTextField.layer.borderColor = myColor.cgColor
//        txtThreeTextField.layer.borderColor = myColor.cgColor
//        txtFourTextField.layer.borderColor = myColor.cgColor
//        self.incorectOTPLabel.isHidden = false
//    }
//    
//    @IBAction func submitButtonAction(_ sender: Any) {
////        self.stopOtpTimer()
//        let otp = "\(txtOneTextField.text!)\(txtTwoTextField.text!)\(txtThreeTextField.text!)\(txtFourTextField.text!)"
//        if isCommingFromForgetPassword {
//            guard let userId = Int64(forgetPasswordUserId) else {return}
//            LoginRequest().hitVerifyOtp(otp: otp, userId : userId){ (response) in
//                DispatchQueue.main.async {
//                    guard response != nil else {
//                        self.incorectOTP()
//                       // Utils.showAlert(message: "OTP Varification failed", completion: nil)
//                        return
//                    }
//                    let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "VerifyEmailViewController") as? VerifyEmailViewController
//                    vc?.loginUserModel = response
//                    self.navigationController?.pushViewController(vc!, animated: true)
//
//                }
//            }
//        }else {
//            guard let model = loginUserModel else{return}
//            LoginRequest().hitVerifyOtp(loginModel : model, otp: otp){ (response) in
//                DispatchQueue.main.async {
//                    if response == nil {
//                        self.incorectOTP()
//                    }
//                    else {
//                        if self.isCommingFromSubscription {
//                            DispatchQueue.global(qos: .background).async {
//                                
//                                HTTPRequests.getSubscribedPackage { response in
//                                    DispatchQueue.main.async {
//                                        
//                                        if let res = response {
//                                            Globals.activeSubscribe = res
//                                            Globals.isSubscribe = res.is_subscriber == "1" ? true : false
//                                                  
//                                            if Globals.isSubscribe == true {
//                                                
//                                                SceneDelegate.getSceneDelegate().showDashboard()
//                                            }
//                                            else {
//                                                self.moveToPaymentScreen()
//                                            }
//                                        }
//                                        else {
//                                            self.moveToPaymentScreen()
//                                        }
//                                    }
//                                }
//                            }
//                        }
//                        else {
//                            if let res = response {
//                                LoginRequest().getSubscriptionDetail(res: res)
//                                self.stopOtpTimer()
//                            }
//                            else {
//                                SceneDelegate.getSceneDelegate().showDashboard()
//                            }
//                        }
//                    }
//                }
//            }
//        }
//    }
//    
//    func moveToPaymentScreen() {
//        let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscriptionPaymentViewController") as? SubscriptionPaymentViewController
//        vc?.package = self.package
//        self.navigationController?.pushViewController(vc!, animated: true)
//    }
//    
//    @IBAction func backButtonAction(_ sender: Any) {
//        self.stopOtpTimer()
//        self.navigationController?.popViewController(animated: true)
//    }
//    
//}
//
//extension AccountVerificationViewController : UITextFieldDelegate {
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
//
//extension UITextField {
//
//    func useUnderline() {
//        let border = CALayer()
//        let borderWidth = CGFloat(10.0)
//        border.borderColor = UIColor.lightGray.cgColor
//        border.frame = CGRect(origin: CGPoint(x: 15,y :self.frame.size.height - borderWidth), size: CGSize(width: self.frame.size.width - 30, height: 2))
//        border.borderWidth = 1
//        self.layer.addSublayer(border)
//        self.layer.masksToBounds = true
//    }
//}
