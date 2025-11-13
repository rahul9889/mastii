//
//  SubscriptionPaymentViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 14/11/22.
//

import UIKit
import FirebaseCrashlytics
import Firebase
import FirebaseAnalytics
//import LogRocket

//import YouboraLib
//import YouboraAVPlayerAdapter
//import AppsFlyerLib

class SubscriptionPaymentViewController: UIViewController {

    @IBOutlet weak var locationTextField: UITextField!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var locationButton: UIButton!
    @IBOutlet weak var totalAmountLabel: UILabel!
    @IBOutlet weak var packDurationLabel: UILabel!
    @IBOutlet weak var oneTimeButton: UIButton!
    @IBOutlet weak var autoReniewButton: UIButton!
    @IBOutlet weak var applyOfferButton: UIButton!
    @IBOutlet weak var offerTextField: UITextField!
    @IBOutlet weak var paymentButton: UIButton!
    @IBOutlet weak var activityIndicatorView: UIActivityIndicatorView!
    var jsonObject = NSMutableDictionary()
    var createOrderResponse : CreateOrderResponse?
    
    let dropDown = DropDown()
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
    
    var price = ""
    var totalPeriod = ""
    var package : Package_list?
    
    var order_id : String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        paymentButton.isHidden = true
        applyOfferButton.layer.cornerRadius = 8
        paymentButton.layer.cornerRadius = 8
        self.activityIndicatorView.isHidden = true
        locationTextField.isUserInteractionEnabled = false
        locationTextField.setupLeftImage(imageName: "location")
        locationTextField.setupRightImage(imageName: "ic_arrow_down")
        if price == ""{
            totalAmountLabel.text = UserDefaults.standard.value(forKey: "price") as? String ?? ""
        }else{
            totalAmountLabel.text = price
        }
        if totalPeriod == ""{
            packDurationLabel.text = UserDefaults.standard.value(forKey: "totalPeriod") as? String ?? ""
        }else{
            packDurationLabel.text = totalPeriod
        }
        
        if self.package == nil{
            self.package = UserDefaults.standard.value(forKey: "package") as! Package_list
        }
        
        if let productId = self.package?.s_package?.iosplan_id {
            if productId.isEmpty
            {
                paymentButton.isEnabled = true
            }
        }
        
//        SDK.identify(
//            userID:  "\(Globals.loggedInUser?.id ?? 0)",
//            userInfo: [
//                "name": Globals.loggedInUser?.username ?? "",
//                "email": Globals.loggedInUser?.email ?? ""
//            ]
//        )
        
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.activityIndicatorView.isHidden = true
        let dimensions = ["" : ""]
        let loadtime = Date().currentTimeMillis()-(Globals.loadTime ?? 0)
        let values = ["loadtimes" : NSNumber(value: loadtime)]
//        GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Payment-Page-click", dimensions: dimensions, values: values, topLevelDimensions: dimensions)
        getCurrentLocation()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2){
            self.createOrder()
        }
        
        
    }
    
    func getCurrentLocation() {
        Subscription().getLocationDetail(){ (model) in
            DispatchQueue.main.async {
                self.locationTextField.text = model?.regionName
                self.jsonObject.setValue(model?.countryName, forKey: "loc_country")
                self.jsonObject.setValue(model?.countryCode, forKey: "country_code")
                self.jsonObject.setValue(model?.city, forKey: "city")
                self.jsonObject.setValue(model?.regionName, forKey: "loc_state")
                self.jsonObject.setValue(model?.ip, forKey: "ip")
                self.jsonObject.setValue(model?.latitude, forKey: "lat")
                self.jsonObject.setValue(model?.longitude, forKey: "long")
                self.jsonObject.setValue(model?.postalCode, forKey: "pincode")
                self.jsonObject.setValue(model?.conn?.isp, forKey: "isp")
            }
        }
    }
    
    @IBAction func applyOfferButtonAction(_ sender: Any) {
        
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func locationButtonAction(_ sender: Any) {
       // displayDropDown(options: state, buttonView: locationButton)
    }
    
    func createOrder(){
        
        // Log the payment_initiated event to Firebase
        let analyticsManager = AnalyticsManager.shared
        analyticsManager.logEvent(eventId: "payment_initiated", parameters: [
            "package_id": self.package?.s_id ?? "unknown",
            "currency": self.package?.s_package?.p_currency ?? "unknown",
            "package_mode": self.package?.s_package?.package_mode ?? "unknown",
            "amount": self.totalAmountLabel.text ?? "0",
            "user_id": Globals.loggedInUser?.id ?? "0",
            "device" : "ios"
            
        ])
        
        
        // Log the payment_initiated event to Facebook
        let fbanalyticsManager = AnalyticsManager.shared
        fbanalyticsManager.logFbEvent(eventId: "fb_mobile_initiated_checkout", parameters: [
            "package_id": self.package?.s_id ?? "unknown",
            "currency": self.package?.s_package?.p_currency ?? "unknown",
            "package_mode": self.package?.s_package?.package_mode ?? "unknown",
            "amount": self.totalAmountLabel.text ?? "0",
            "user_id": Globals.loggedInUser?.id ?? "0",
            "device" : "ios"
            
        ])
        
        Task { @MainActor in
            if let productId = self.package?.s_package?.iosplan_id {
                self.view.bringSubviewToFront(self.activityIndicatorView)
                self.activityIndicatorView.isHidden = false
                self.activityIndicatorView.style = .large
                self.activityIndicatorView.color = .systemYellow
                self.view.bringSubviewToFront(self.activityIndicatorView)

                self.activityIndicatorView.startAnimating()
                self.paymentButton.isUserInteractionEnabled = false

                
                // Log the begin_checkout event to Firebase
                let analyticsManager = AnalyticsManager.shared
                analyticsManager.logEvent(eventId: "begin_checkout", parameters: [
                    "currency": self.package?.s_package?.p_currency ?? "unknown", // Assuming currency is INR (Indian Rupees)
                    "package_price": self.package?.s_package?.p_price ?? "0",
                    "product_id": productId,
                    "package_mode": self.package?.s_package?.package_mode ?? "unknown",
                    "location": self.locationTextField.text ?? "unknown",
                    "device" : "ios"
                    
                ])
                
                
                
                if let id = Globals.loggedInUser?.id, let mob = Globals.loggedInUser?.contact_no {
                    var params = [String: String]()
                    params["id"] = self.package?.s_id
                    params["package_mode"] = self.package?.s_package?.package_mode

                    HomeRequest().createOrder(c_id: "\(id)", cart: params, payment_mode: "1", mobile_number: mob, state: self.locationTextField.text ?? "", location: self.jsonObject) { [self] response, error in
                        
                        Task { @MainActor in
                            if  response != nil{
                                self.createOrderResponse = response as? CreateOrderResponse
                                
                                if let orderId = self.createOrderResponse?.id {
                                    self.order_id = "\(orderId)"
                                }
                                
                                guard let iosplan_id = createOrderResponse?.iosplan_id  else {
                                    return
                                }
                                


                                if let product = await StoreManager.shared.product(with: iosplan_id) {

                                        DispatchQueue.main.async {
                                            Toast.showToast(message: "Please wait.", controller: self)
                                            self.paymentButton.isEnabled = false
                                        }

                                           
                                    do {
                                        let customTransaction =  try await StoreManager.shared.purchase(sharedSecret: "73dc09be78b145c9bf76cecb6c6cfa16", Custouuid: createOrderResponse?.gateway_consent_id ?? "", product: product)
                                        
                                      
                                            self.paymentButton.isEnabled = true
                                            
                                            if let customTransaction = customTransaction {
                                                print("Purchase successful → transactionID: \(customTransaction)")
                                                
                                                // Firebase Analytics: success
                                                AnalyticsManager.shared.logEvent(
                                                    eventId: "payment_success",
                                                    parameters: [
                                                        "package_id": self.package?.s_id ?? "unknown",
                                                        "currency": self.package?.s_package?.p_currency ?? "unknown",
                                                        "package_mode": self.package?.s_package?.package_mode ?? "unknown",
                                                        "amount": self.totalAmountLabel.text ?? "0",
                                                        "user_id": Globals.loggedInUser?.id ?? "0",
                                                        "device": "ios"
                                                    ]
                                                )
                                                
                                                Toast.showToast(message: "Congratulations! You're subscribed.", controller: self)
                                                
                                                // Backend acknowledgment
                                                self.orderAcknowlegdement(
                                                    status: true,
                                                    trans_id:  customTransaction.receptijson,
                                                    receiptData: customTransaction.receipt ?? ""
                                                )
                                            }
                                        
                                    } catch  let error as NSError  {
                                        print(error.localizedDescription, "jshdbjfhbsjdhfbjsdhf")
                                        self.paymentButton.isEnabled = true
                                        
                                        
                                        
                                        if error.domain == "PurchasePending" || error.domain == "UnknownPurchaseResult" {
                                            // Notify via observer
                                            
                                            Toast.showToast(message: "Purchase pending. You'll be notified when it completes.", controller: self)
                                            NotificationCenter.default.addObserver(forName: .didCompletePurchase,
                                                                                   object: nil,
                                                                                   queue: .main) { notification in
                                                if let receipts = notification.object as? CustomTransaction {
                                                    print("Purchase completed via updates:", receipts)
                                                    AnalyticsManager.shared.logEvent(
                                                        eventId: "payment_success",
                                                        parameters: [
                                                            "package_id": self.package?.s_id ?? "unknown",
                                                            "currency": self.package?.s_package?.p_currency ?? "unknown",
                                                            "package_mode": self.package?.s_package?.package_mode ?? "unknown",
                                                            "amount": self.totalAmountLabel.text ?? "0",
                                                            "user_id": Globals.loggedInUser?.id ?? "0",
                                                            "device": "ios"
                                                        ]
                                                    )
                                                    
                                                    Toast.showToast(message: "Congratulations! You're subscribed.", controller: self)
                                                    
                                                    // Backend acknowledgment
                                                    self.orderAcknowlegdement(
                                                        status: true,
                                                        trans_id:  receipts.receptijson,
                                                        receiptData: receipts.receipt ?? ""
                                                    )
                                                    
                                                }
                                            }
                                        } else {
                                            Utils.showMessagePop(message: String(describing: error.localizedDescription), type: 1)
                                            
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [self] in
                                                    self.navigationController?.popViewController(animated: false)
                                                    
                                                }
                                            
//                                            let fetch = await StoreManager.shared.withreciptfetchReceipt()
                                            
                                                self.orderAcknowlegdement(status: false, trans_id:"", receiptData:  "")
                                            Utils.showMessagePop(message: error.localizedDescription, type: 1)
                                           
                                                print("Error In APP Purchase", String(describing: error))
                                                
                                                // Log the payment_failed event to Firebase
                                                let analyticsManager = AnalyticsManager.shared
                                                analyticsManager.logEvent(eventId: "payment_failed", parameters: [
                                                                "error": String(describing: error),
                                                                "order_id": self.order_id ?? "unknown",
                                                                "device" : "ios"
                                                            ])
                                        }
                                        
                                        
                                       
                                    }
  
                                } else {
                                    Utils.showMessagePop(message: "Product not available.", type: 1)
                                }
                                

                            } else if let error = error {
                                Utils.showMessagePop(message: String(describing: error), type: 1)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [self] in
                                    self.navigationController?.popViewController(animated: false)
                                    
                                }
                                
                            }
                        }
                       
                    }
                }
            } else {
                print("No product in package.")
            }
        }
    }
    
    @IBAction func paymentButtonAction(_ sender: Any) {
        /*
        print("payForSubscription")
        
        // Log the payment_initiated event to Firebase
        let analyticsManager = AnalyticsManager.shared
        analyticsManager.logEvent(eventId: "payment_initiated", parameters: [
            "package_id": self.package?.s_id ?? "unknown",
            "currency": self.package?.s_package?.p_currency ?? "unknown",
            "package_mode": self.package?.s_package?.package_mode ?? "unknown",
            "amount": self.totalAmountLabel.text ?? "0",
            "user_id": Globals.loggedInUser?.id ?? "0",
            "device" : "ios"
            
        ])
        
        DispatchQueue.main.async {
            if let productId = self.package?.s_package?.iosplan_id {
                self.view.bringSubviewToFront(self.activityIndicatorView)
                self.activityIndicatorView.isHidden = false
                self.activityIndicatorView.style = .large
                self.activityIndicatorView.color = .systemYellow
                self.view.bringSubviewToFront(self.activityIndicatorView)

                self.activityIndicatorView.startAnimating()
                self.paymentButton.isUserInteractionEnabled = false

                
                // Log the begin_checkout event to Firebase
                let analyticsManager = AnalyticsManager.shared
                analyticsManager.logEvent(eventId: "begin_checkout", parameters: [
                    "currency": self.package?.s_package?.p_currency ?? "unknown", // Assuming currency is INR (Indian Rupees)
                    "package_price": self.package?.s_package?.p_price ?? "0",
                    "product_id": productId,
                    "package_mode": self.package?.s_package?.package_mode ?? "unknown",
                    "location": self.locationTextField.text ?? "unknown",
                    "device" : "ios"
                    
                ])
                
                
                
                if let id = Globals.loggedInUser?.id, let mob = Globals.loggedInUser?.contact_no {
                    var params = [String: String]()
                    params["id"] = self.package?.s_id
                    params["package_mode"] = self.package?.s_package?.package_mode

                    HomeRequest().createOrder(c_id: "\(id)", cart: params, payment_mode: "1", mobile_number: mob, state: self.locationTextField.text ?? "", location: self.jsonObject) { response, error in
                        if  response != nil{
                            self.createOrderResponse = response as? CreateOrderResponse
                            if let orderId = self.createOrderResponse?.id{
                                self.order_id = "\(orderId)"
                            }


                            if let products = InAppPurchaseManager.sharedManager.availableProducts() {
                                let filters = products.filter { prod in
                                    return prod.productIdentifier == productId
                                }

                                if filters.count > 0 {
                                    DispatchQueue.main.async {
                                        Toast.showToast(message: "Please wait.", controller: self)
                                    }

                                    if let product = filters.first {
                                        DispatchQueue.main.async {
                                            self.paymentButton.isEnabled = false
                                        }

                                        InAppPurchaseManager.sharedManager.purchaseProduct(product) { (receipts, error) in
                                            DispatchQueue.main.async {
                                                self.paymentButton.isEnabled = true

                                                if let error = error {
                                                    Utils.showMessagePop(message: String(describing: error), type: 1)
                                                    self.orderAcknowlegdement(status: false, trans_id: receipts?.first?.transactionID ?? "", receiptData: "")
                                                    print("Error In APP Purchase", String(describing: error))
                                                    
                                                    // Log the payment_failed event to Firebase
                                                    let analyticsManager = AnalyticsManager.shared
                                                    analyticsManager.logEvent(eventId: "payment_failed", parameters: [
                                                                    "error": String(describing: error),
                                                                    "order_id": self.order_id ?? "unknown",
                                                                    "device" : "ios"
                                                                ])
                                                    
                                                    
                                                } else if let receipts = receipts {
                                                    print("receipts In APP Purchase", String(describing: receipts))
                                                    // Log the payment_success event to Firebase
                                                    let analyticsManager = AnalyticsManager.shared
                                                    analyticsManager.logEvent(eventId: "payment_success", parameters: [
                                                        "package_id": self.package?.s_id ?? "unknown",
                                                        "currency": self.package?.s_package?.p_currency ?? "unknown",
                                                        "package_mode": self.package?.s_package?.package_mode ?? "unknown",
                                                        "amount": self.totalAmountLabel.text ?? "0",
                                                        "user_id": Globals.loggedInUser?.id ?? "0",
                                                        "device" : "ios"
                                                        
                                                    ])
                                                    
                                                    print("Congratulations! You're subscribed.")
                                                    Toast.showToast(message: "Congratulations! You're subscribed.", controller: self)

                                                        self.receiptsToString(receipts)!
                                                     //  self.orderAcknowlegdement(status: true, trans_id: receipts.first?.transactionID ?? "", receiptData: self.receiptsToString(receipts)!)
//
                                                }
                                            }
                                        }

                                    }
                                }
                            }
                            

                        } else if let error = error {
                            Utils.showMessagePop(message: String(describing: error), type: 1)
                        }
                    }
                }
            } else {
                print("No product in package.")
            }
        }
         
         */
    }
    
    func getIPAddress() -> String {
     var address: String?
     var ifaddr: UnsafeMutablePointer<ifaddrs>? = nil
     if getifaddrs(&ifaddr) == 0 {
         var ptr = ifaddr
         while ptr != nil {
             defer { ptr = ptr?.pointee.ifa_next }

             let interface = ptr?.pointee
             let addrFamily = interface?.ifa_addr.pointee.sa_family
             if addrFamily == UInt8(AF_INET) || addrFamily == UInt8(AF_INET6) {

                 let name: String = String(cString: (interface!.ifa_name))
                 if  name == "en0" || name == "en2" || name == "en3" || name == "en4" || name == "pdp_ip0" || name == "pdp_ip1" || name == "pdp_ip2" || name == "pdp_ip3" {
                     var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                     getnameinfo(interface?.ifa_addr, socklen_t((interface?.ifa_addr.pointee.sa_len)!), &hostname, socklen_t(hostname.count), nil, socklen_t(0), NI_NUMERICHOST)
                     address = String(cString: hostname)
                 }
             }
         }
         freeifaddrs(ifaddr)
     }
     return address ?? ""
 }

    /*
     
    func trackUserPurchaseOfProduct(_ productName:String , withRevenue revenue:String, byCurrency currency:String, contentID: String, receiptID: String,price: String, orderId: String){

     
     var dicto = getGlobalAttributeDictionaryIncludingparameters(nil)
            AppsFlyerLib.shared().logEvent(name: AFEventPurchase, values: dicto) { (response, error) in
                print(dicto)
                print("AFPurchaseResponse \(String(describing: response?.description))")
                if let error = error {
                    print("AFPurchaseError \(error.localizedDescription)" )
                }
            }
        }

*/

    // Function to convert receipts to a string
    func receiptsToString(_ receipts: [InAppPurchaseReceipt]) -> String? {
        if let latestTransaction = receipts.first,
           let receiptURL = Bundle.main.appStoreReceiptURL,
           let receiptData = try? Data(contentsOf: receiptURL) {
            self.validateAppReceipt(receiptData) { (appReceiptJSON, error) in
                if let appReceiptJSON = appReceiptJSON as? [String: Any] {
                    self.orderAcknowlegdement(status: true, trans_id: appReceiptJSON, receiptData: receiptData.base64EncodedString())
                } else {
                    print("Validation failed with error: \(error?.localizedDescription ?? "Unknown Error")")
                }
            }
            let receiptBase64 = receiptData.base64EncodedString()
            return receiptBase64
        }
        return nil
    }
    
    func validateAppReceipt(_ receipt: Data, completion: @escaping (Any?, Error?) -> Void) {
        let base64encodedReceipt = receipt.base64EncodedString()
        let requestDictionary = ["receipt-data": base64encodedReceipt]

        guard JSONSerialization.isValidJSONObject(requestDictionary) else {
            print("requestDictionary is not valid JSON")
            completion(nil, NSError(domain: "YourDomain", code: 1, userInfo: nil))
            return
        }

        do {
            let requestData = try JSONSerialization.data(withJSONObject: requestDictionary)
            let validationURLString = "https://sandbox.itunes.apple.com/verifyReceipt"  // this works but as noted above it's best to use your own trusted server
//             let validationURLString = "https://buy.itunes.apple.com/verifyReceipt" // for production

            guard let validationURL = URL(string: validationURLString) else {
                print("the validation URL could not be created, unlikely error")
                completion(nil, NSError(domain: "YourDomain", code: 2, userInfo: nil))
                return
            }

            let session = URLSession(configuration: URLSessionConfiguration.default)
            var request = URLRequest(url: validationURL)
            request.httpMethod = "POST"
            request.cachePolicy = URLRequest.CachePolicy.reloadIgnoringCacheData

            let task = session.uploadTask(with: request, from: requestData) { (data, response, error) in
                if let data = data, error == nil {
                    do {
                        let appReceiptJSON = try JSONSerialization.jsonObject(with: data)
                        print("Success. Here is the JSON representation of the app receipt: \(appReceiptJSON)")
                        completion(appReceiptJSON, nil)
                    } catch let error as NSError {
                        print("JSON serialization failed with error: \(error)")
                        completion(nil, error)
                    }
                } else {
                    print("The upload task returned an error: \(error)")
                    completion(nil, error)
                }
            }
            task.resume()
        } catch let error as NSError {
            print("JSON serialization failed with error: \(error)")
            completion(nil, error)
        }
    }


    
    func orderAcknowlegdement (status : Bool, trans_id: Any?,receiptData: String) {
        print("orderAcknowlegdement----")
        if status{
            if let id = Globals.loggedInUser?.id {
//                if (order_id?.count ?? 0 > 0) && (self.package?.s_id?.count ?? 0 > 0) {
                    //                Toast.showToast(message: "Complete Order Start", controller: self)
                    HomeRequest().completeOrder(c_id: "\(id)", subscription_id: self.order_id ?? "", order_id: self.order_id ?? "", trans_id: trans_id, paymentData: trans_id, status: status,receiptData: receiptData) { response, result in
                        print(response as Any)
                        print("orderAcknowlegdement:-",result as Any)
                        //                    Toast.showToast(message: "Complete order response: \(response)", controller: self)
                        DispatchQueue.main.async {
                            if Network.reachability?.status != .unreachable
                            {
                                DispatchQueue.global(qos: .background).async {
                                    
                                    HTTPRequests.getSubscribedPackage { response in
                                        if let res = response {
                                            Globals.activeSubscribe = res
                                            Globals.isSubscribe = res.is_subscriber == "1" ? true : false
                                            
                                           

                                    
                                            //                                        Toast.showToast(message: "Get subscriber details", controller: self)
                                            DispatchQueue.main.async {
                                                
                                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "SubscribeInfoNotification"), object: nil, userInfo: nil)
                                                self.activityIndicatorView.isHidden = true
                                                DispatchQueue.main.async {
                                                    self.paymentButton.isUserInteractionEnabled = true
                                                }
                                                if res.is_subscriber == "1"
                                                {
                                                    
                                                    let story = UIStoryboard(name: "Login", bundle: nil)
                                                    let vc = story.instantiateViewController(withIdentifier: "SubscriptionDetailsViewController") as? SubscriptionDetailsViewController
                                                    vc?.subscriptionDetails = res
                                                    self.navigationController?.pushViewController(vc!, animated: true)
                                                    
                                                    //                                                SceneDelegate.getSceneDelegate().showDashboard()
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            
                            
                            
                          //  Utils.showMessagePop(message: "something went wrong", type: 1)
                            
                        }
                    }
//                }
            }else{
                print("skjdbkjshbdvkbdfkhjb")
            }
        }
        else{
//            Utils.showMessagePop(message: "something went wrong", type: 1)
        }
    }
    
    
    
    
//    // Function to log a purchase event
//    func logPurchaseEvent(itemID: String, itemName: String, price: Double, currency: String, quantity: Int, PackageID: String) {
//        Analytics.logEvent(AnalyticsEventPurchase, parameters: [
//            AnalyticsParameterTransactionID: UUID().uuidString,
//            AnalyticsParameterItemID: itemID,                   // Item ID
//            AnalyticsParameterItemName: itemName,               // Item name
//            AnalyticsParameterPrice: price,                     // Price of the item
//            AnalyticsParameterCurrency: currency,               // Currency (e.g., USD)
//            AnalyticsParameterQuantity: quantity,               // Quantity of the items purchased
//            AnalyticsParameterValue: price * Double(quantity)   // Total value of the purchase
//        ])
//    }
//
    
    @IBAction func autoRenewButtonAction(_ sender: Any) {
        self.autoReniewButton.setImage(UIImage(named: "radioButtonGreen"), for: .normal)
        self.oneTimeButton.setImage(UIImage(named: "radioButton"), for: .normal)
        // Log the auto_renew_selected event to Firebase
        let analyticsManager = AnalyticsManager.shared
        analyticsManager.logEvent(eventId: "auto_renew_selected", parameters: nil)
    }
    
    @IBAction func oneTimeButtonAction(_ sender: Any) {
        self.autoReniewButton.setImage(UIImage(named: "radioButton"), for: .normal)
        self.oneTimeButton.setImage(UIImage(named: "radioButtonGreen"), for: .normal)
        // Log the one_time_selected event to Firebase
        let analyticsManager = AnalyticsManager.shared
        analyticsManager.logEvent(eventId: "one_time_selected", parameters: nil)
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
        }
        dropDown.show()
    }
}
