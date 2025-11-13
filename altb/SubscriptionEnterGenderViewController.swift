//
//  SubscriptionEnterGenderViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 01/12/22.
//

import UIKit

class SubscriptionEnterGenderViewController: UIViewController, getLocationProtocol {
    func sendDataToSignUpDetailController(myData: String) {
        print(myData)
        self.locationTextField.text = myData
        self.locationName = myData
    }
    
    @IBOutlet weak var genderLbl: UILabel!
    @IBOutlet weak var locationButton: UIButton!
    @IBOutlet weak var genderMaleButton: UIButton!
    @IBOutlet weak var locationTextField: UITextField!
    @IBOutlet weak var tickButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var genderNeutralButton: UIButton!
    @IBOutlet weak var genderFemailButton: UIButton!
    @IBOutlet weak var smsEmailLabel: UILabel!
    var isComingFromSubscription : Bool = false
    
    let dropDown = DropDown()
    var package: Package_list?
    var user_id : String = ""
    var user_password : String = ""
    var dob : String = ""
    var location: LocationModel?
    var gender = "others"
    var codeCountry = ""
    var locationName = ""
    var name: NameDetail?
    var signUpType: SignUpType = .normal
    
    let state = [ "Andhra Pradesh",
                    "Arunachal Pradesh",
                    "Assam",
                    "Bihar",
                    "Chhattisgarh",
                    "Goa",
                    "Gujarat",
                    "Haryana",
                    "Himachal Pradesh",
                    "Jammu and Kashmir",
                    "Jharkhand",
                    "Karnataka",
                    "Kerala",
                    "Madhya Pradesh",
                    "Maharashtra",
                    "Manipur",
                    "Meghalaya",
                    "Mizoram",
                    "Nagaland",
                    "Odisha",
                    "Punjab",
                    "Rajasthan",
                    "Sikkim",
                    "Tamil Nadu",
                    "Telangana",
                    "Tripura",
                    "Uttarakhand",
                    "Uttar Pradesh",
                    "West Bengal",
                    "Andaman and Nicobar Islands",
                    "Chandigarh",
                    "Dadra and Nagar Haveli",
                    "Daman and Diu",
                    "Delhi",
                    "Lakshadweep",
                    "Puducherry"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        genderLbl.isHidden = true
        genderMaleButton.isHidden = true
        genderNeutralButton.isHidden = true
        genderFemailButton.isHidden = true
        
        
        
        
        tickButton.layer.cornerRadius = 2
        continueButton.layer.cornerRadius = 8
        genderMaleButton.layer.cornerRadius = 8
        genderFemailButton.layer.cornerRadius = 8
        genderNeutralButton.layer.cornerRadius = 8
        locationTextField.setupRightImage(imageName: "ic_arrow_down")
//        self.gender = "male"
//        self.tickButton.setImage(UIImage(named: ""), for: .normal)
        self.tickButton.isSelected = true
        
        
        if let config = Globals.appConfig?.Form.first?.signup{
            
            if config.sms_email_updates.is_allow == 1{
                smsEmailLabel.text = config.sms_email_updates.text
            }else{
                smsEmailLabel.isHidden = true
            }
        }
        self.tickButton.setImage(UIImage(named: "sTick"), for: .normal)
        self.tickButton.isSelected = true

    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getCurrentLocation()
    }
    
    func getCurrentLocation() {
        Subscription().getLocationDetail(){ (model) in
            DispatchQueue.main.async {
                self.locationTextField.text = model?.regionName
                self.locationName = model?.regionName ?? ""
                self.location = model
            }
        }
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func genderMailButtonAction(_ sender: Any) {
        self.gender = "male"
        self.genderFemailButton.backgroundColor = UIColor.gray
        self.genderNeutralButton.backgroundColor = UIColor.gray
        self.genderMaleButton.backgroundColor = UIColor.red
    }
    
    @IBAction func genderFemailButtonAction(_ sender: Any) {
        self.gender = "female"
        self.genderMaleButton.backgroundColor = UIColor.gray
        self.genderFemailButton.backgroundColor = UIColor.red
        self.genderNeutralButton.backgroundColor = UIColor.gray
        
    }
    
    @IBAction func neutralButtonAction(_ sender: Any) {
        self.gender = "neutral"
        self.genderMaleButton.backgroundColor = UIColor.gray
        self.genderFemailButton.backgroundColor = UIColor.gray
        self.genderNeutralButton.backgroundColor = UIColor.red
    }
    
    @IBAction func tickButtonAction(_ sender: Any) {
        if tickButton.isSelected {
            self.tickButton.setImage(UIImage(named: ""), for: .normal)
            self.tickButton.isSelected = false
        }else {
            self.tickButton.setImage(UIImage(named: "sTick"), for: .normal)
            self.tickButton.isSelected = true
        }
    }
    
    @IBAction func continueButtonAction(_ sender: UIButton) {
        
        sender.isEnabled = false
                   
        defer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
        sender.isEnabled = true
        }
        }
        
        
        if self.gender == "" {
            Utils.showMessagePop(message: "Please select gender!", type: 1)
            return
        }
        Globals.loadTime = Date().currentTimeMillis()
        if /*gender.count == 0 || */self.locationName.count == 0  {
            Toast.showToast(message: "Required field empty", controller: UIApplication.topViewController()!)
        }
        else {
            let locationName = self.locationName
            let lat = location?.latitude == nil ? "" : String(location!.latitude!)
            let longitude = location?.longitude == nil ? "" : String(location!.longitude!)
            if user_id.isNumeric {
                DispatchQueue.main.async {
                    LoginRequest().hitOtpRequestNew(phone : self.user_id, gender: "others" /*self.gender*/, dob: self.dob, state: self.location?.regionName ?? "", isChecked: self.tickButton.isSelected, countryCode: self.codeCountry){ (response) in
                        DispatchQueue.main.async {
                            let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "OtpVerificationViewController") as? OtpVerificationViewController
                            vc?.loginUserModel = response
                            vc?.countryCode = self.codeCountry
                            vc?.labelText = self.user_id
                            vc?.loginUserModel?.dob = self.dob
                            vc?.loginUserModel?.gender = self.gender
                            vc?.loginUserModel?.location = self.location?.regionName ?? ""
                            vc?.loginUserModel?.state = self.location?.regionName ?? ""
                            vc?.loginUserModel?.city = self.location?.city ?? ""
                            vc?.loginUserModel?.lat = String(self.location?.latitude ?? 0.00)
                            vc?.loginUserModel?.long = String(self.location?.longitude ?? 0.00)
                            self.navigationController?.pushViewController(vc!, animated: true)
                        }
                    }
                }
            }
            else {
                LoginRequest().hitLoginRequest(email : user_id,
                                               password: user_password,
                                               name: nil,
                                               gender: "others"/*gender*/,
                                               location: locationName,
                                               dob: self.dob,
                                               latitude: lat,
                                               longitude: longitude,
                                               isAlreadyLoginUser: false, isChecked: self.tickButton.isSelected, isComingFromSubscription: isComingFromSubscription){ (response) in
                    DispatchQueue.main.async {
                        
                        if response != nil {
                            DispatchQueue.global(qos: .background).async {
                                
                                HTTPRequests.getSubscribedPackage { response in
                                    DispatchQueue.main.async {
                                        
                                        if let res = response {
                                            Globals.activeSubscribe = res
                                            Globals.isSubscribe = res.is_subscriber == "1" ? true : false
                                            
                                            if Globals.isSubscribe == true {
                                                
                                                SceneDelegate.getSceneDelegate().showDashboard()
                                            }
                                            else {
                                                let dimensions = ["signup-type" : "Email"]
                                                let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                                let values = ["loadtimes" : NSNumber(value: loadtime)]
                                       //         GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signup", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                                self.moveToPaymentScreen()
                                            }
                                        }
                                        else {
                                            let dimensions = ["signup-type" : "Email"]
                                            let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                                            let values = ["loadtimes" : NSNumber(value: loadtime)]
                                   //         GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signup", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                                            self.moveToPaymentScreen()
                                        }
                                    }
                                }
                            }
                        }
                        else {
                            Utils.showMessagePop(message: "Please try later!", type: 1)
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
        screen.SelectedPackagemodel = self.package
        self.navigationController?.pushViewController(screen, animated: true)
    }
    
    @IBAction func locationButtonAvtion(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "GetLocationViewController") as! GetLocationViewController
        vc.delegate = self
        vc.modalPresentationStyle = .overCurrentContext
        self.present(vc, animated: true)
    }
    
    func displayDropDown(options: Array<String>, buttonView : UIButton){
        
        dropDown.dataSource = options
        dropDown.anchorView = buttonView // UIView or UIBarButtonItem
        dropDown.topOffset = CGPoint(x: 0, y: -(buttonView.bounds.height))
        dropDown.bottomOffset = CGPoint(x: 0, y:(buttonView.bounds.height + 2))
        dropDown.width = buttonView.bounds.width
        dropDown.layer.cornerRadius = 8
        
        dropDown.backgroundColor = .darkGray
        dropDown.textColor = .white
        dropDown.dimmedBackgroundColor = UIColor(white: 0, alpha: 0.5)
        
        dropDown.selectionAction = { (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self.locationTextField.text = item
            self.locationName = item
        }
        dropDown.show()
    }
}
