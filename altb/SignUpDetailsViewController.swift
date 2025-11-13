//
//  SignUpDetailsViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 15/12/22.
//

import UIKit
import YouboraLib
import YouboraAVPlayerAdapter
import CoreLocation

class SignUpDetailsViewController: UIViewController, getLocationProtocol, CLLocationManagerDelegate {
    func sendDataToSignUpDetailController(myData: String) {
        print(myData)
        location = LocationModel(regionName: myData)
        self.locationTextField.text = myData
    }
        
    @IBOutlet weak var locationButton: UIButton!
    @IBOutlet weak var locationTextField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var smsTickButton: UIButton!
    @IBOutlet weak var neutralGenderButton: UIButton!
    @IBOutlet weak var femaleGenderButton: UIButton!
    @IBOutlet weak var maleGenderButton: UIButton!
    
    let dropDown = DropDown()
    var package: Package_list?
    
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
    var name: NameDetail?
    var email = ""
    var password = ""
    var dob = ""
    var gender = ""
    var countryCode = ""
    var location: LocationModel?
    var signUpType: SignUpType = .normal
    var isComingFromSubscription : Bool = false
    
    @IBOutlet weak var genderStackView: UIStackView!
    override func viewDidLoad() {
        super.viewDidLoad()
        genderStackView.isHidden = true
		self.maleGenderButton.backgroundColor = UIColor.gray
        smsTickButton.layer.cornerRadius = 2
        continueButton.layer.cornerRadius = 5
        maleGenderButton.layer.cornerRadius = 5
        femaleGenderButton.layer.cornerRadius = 5
        neutralGenderButton.layer.cornerRadius = 5
        locationTextField.setupRightImage(imageName: "ic_arrow_down")
        smsTickButton.isSelected = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getCurrentLocation()
    }
    
    func getCurrentLocation() {
        Subscription().getLocationDetail(){[weak self] (model) in
            DispatchQueue.main.async {
                self?.locationTextField.text = model?.regionName
                self?.location = model
            }
        }
    }
    
    @IBAction func femaleGenderButtonAction(_ sender: Any) {
        gender = "female"
        self.maleGenderButton.backgroundColor = UIColor.gray
        self.femaleGenderButton.backgroundColor = UIColor(named: "button_red")
        self.neutralGenderButton.backgroundColor = UIColor.gray
    }
    
    @IBAction func maleGenderButtonAction(_ sender: Any) {
        gender = "male"
        self.femaleGenderButton.backgroundColor = UIColor.gray
        self.neutralGenderButton.backgroundColor = UIColor.gray
        self.maleGenderButton.backgroundColor = UIColor(named: "button_red")
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func neutralGenderButtonAction(_ sender: Any) {
        gender = "neutral"
        self.maleGenderButton.backgroundColor = UIColor.gray
        self.femaleGenderButton.backgroundColor = UIColor.gray
        self.neutralGenderButton.backgroundColor = UIColor(named: "button_red")
    }
    
    @IBAction func tickSmsButtonAction(_ sender: Any) {
        if smsTickButton.isSelected {
            self.smsTickButton.setImage(UIImage(named: ""), for: .normal)
            self.smsTickButton.isSelected = false
        }else {
            self.smsTickButton.setImage(UIImage(named: "sTick"), for: .normal)
            self.smsTickButton.isSelected = true
        }
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        let locationName = location?.regionName ?? ""
        Globals.loadTime = Date().currentTimeMillis()
        if /*gender.count == 0 || */locationName.count == 0 || self.smsTickButton.isSelected == false  {
            Toast.showToast(message: "Required field empty", controller: UIApplication.topViewController()!)
        }
        else {
            
            let lat = location?.latitude == nil ? "" : String(location!.latitude!)
            let longitude = location?.longitude == nil ? "" : String(location!.longitude!)
            
            if !email.isNumeric{
                LoginRequest().hitLoginRequest(email : email,
                                               password: password,
                                               name: name,
                                               gender: "others",
                                               location: locationName,
                                               dob: dob,
                                               latitude: lat,
                                               longitude: longitude,
                                               isAlreadyLoginUser: false, isChecked: self.smsTickButton.isSelected, isComingFromSubscription: self.isComingFromSubscription){ (response) in
                    
                    if response != nil {
                        DispatchQueue.main.async {
                            let dimensions = ["signup-type" : "Email"]
                            let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
                            let values = ["loadtimes" : NSNumber(value: loadtime)]
//                            GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Signup", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
                            Globals.loggedInUser?.state = locationName
                            if Globals.isSubscribe{
                                SceneDelegate.getSceneDelegate().showDashboard()
                            }
                            else{
                                
                                if self.isComingFromSubscription{
                                    self.moveToPaymentScreen()
                                }
                                else{
                                    SceneDelegate.getSceneDelegate().showDashboard()
                                }
                            }
                            
                        }
                    }
                }
            }else{
                DispatchQueue.main.async {
                    LoginRequest().hitOtpRequestNew(phone : self.email, gender: "others", dob: self.dob, state: self.location?.regionName ?? "", isChecked: self.smsTickButton.isSelected, countryCode: self.countryCode){ (response) in
                        DispatchQueue.main.async {
                            let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "OtpVerificationViewController") as? OtpVerificationViewController
                            vc?.loginUserModel = response
                            vc?.countryCode = self.countryCode
                            vc?.labelText = self.email
                            vc?.loginUserModel?.dob = self.dob
                            vc?.loginUserModel?.gender = "others"
                            vc?.loginUserModel?.location = self.location?.regionName ?? ""
                            vc?.loginUserModel?.state = self.location?.regionName ?? ""
                            vc?.loginUserModel?.city = self.location?.city ?? ""
                            vc?.loginUserModel?.lat = String(self.location?.latitude ?? 0.00)
                            vc?.loginUserModel?.long = String(self.location?.longitude ?? 0.00)
                            Globals.loggedInUser?.state = locationName
                            vc?.isCommingFromSubscription = self.isComingFromSubscription
                            self.navigationController?.pushViewController(vc!, animated: true)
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
    
    @IBAction func locationButtonAction(_ sender: Any) {
        // displayDropDown(options: state, buttonView: locationButton)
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
        
        dropDown.selectionAction = {[weak self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self?.location = LocationModel(regionName: item)
            self?.locationTextField.text = item
        }
        dropDown.show()
    }
}
