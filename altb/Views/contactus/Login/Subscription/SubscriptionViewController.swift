//
//  SubscriptionViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 03/10/22.
//

import UIKit
import StoreKit
//import YouboraLib
//import YouboraAVPlayerAdapter
//import AppsFlyerLib

class SubscriptionViewController: UIViewController, SKRequestDelegate {
    
    var subscriptionInfoModel : SubscriptionInfoModel? = nil
    var isReload = false
    let transaction: SKPaymentTransaction = SKPaymentTransaction()
    var package : Package_list?
    var selectedIndex = -1
    
    @IBOutlet weak var continueWatchingButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var activityIndicatorView: UIActivityIndicatorView!
    
    @IBOutlet weak var continueHeaderLbl: UILabel!
    @IBOutlet weak var continueSubLbl: UILabel!
    @IBOutlet weak var continueFreeView: UIView!
    var lastUserPackage : userLastPackage_Result?
    var userRegion : String = ""
    var jsonObject = NSMutableDictionary()
    var order_id : String?
    var createOrderResponse : CreateOrderResponse?
    
    @IBOutlet weak var topViewHeight: NSLayoutConstraint!
    @IBOutlet weak var bottomSubscriptionView: UIView!
    @IBOutlet weak var priceView: UIView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var daysLabel: UILabel!
    @IBOutlet weak var subscribeButton: UIButton!
    @IBOutlet weak var textView: UITextView!
    var model: Package_list?
    var SelectedPackagemodel: Package_list?
    var iscomingFromSubscription : Bool = false
    var selectedIndexPath: IndexPath?
    let longDescription = "Payments will be charged by iTunes at confirmation of purchase. Subscription automatically renews unless auto renew is trurned off at least 24 hours before end. Subscription may be managed by the user and auto renews ,  and can be cancel from active subscription.Subscription renewal tenure is mention on the on given pacakage."
    override func viewDidLoad() {
        super.viewDidLoad()
       // GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Subscribe")
        //subscribeNowButton.layer.cornerRadius = 8
        textView.text = longDescription
        textView.isEditable = false
        priceView.layer.cornerRadius = 5
        priceView.layer.borderColor = UIColor(named: "button_yellow")?.cgColor
        priceView.layer.borderWidth = 1
        subscribeButton.layer.cornerRadius = 5
        self.activityIndicatorView.isHidden = true
        self.navigationController?.navigationBar.isHidden = true
        getSubscriptionInfo()
        Utils.appsFlyerLogging(name: "SubscribePage", values: Utils.appsFlyerPageLogging(title: "subscribe"))
        if Globals.isloggedIn == true {
            topView.isHidden = true
            topViewHeight.constant = 0
        }
        
        tableView.showsVerticalScrollIndicator = false
        tableView.showsHorizontalScrollIndicator = false
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.navigationBar.isHidden = true
        
        Globals.loadTime = Date().currentTimeMillis()
        let config = Globals.appConfig?.Others?.restore_purchase
        if config?.is_allow == 1{
            self.getCurrentLocation()
        }
    }
    
    func getCurrentLocation() {
        Subscription().getLocationDetail(){ (model) in
            DispatchQueue.main.async {
                self.userRegion = model?.regionName ?? ""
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
    @IBAction func backButtonAction(_ sender: Any) {
        
        if iscomingFromSubscription{
            SceneDelegate.getSceneDelegate().showDashboard()
            
        }
        else{
            
            if self.presentingViewController != nil {
                dismiss(animated: true, completion: nil)
            }
            else {
                self.navigationController?.popViewController(animated: true)
            }
        }

    }
    
    @IBAction func subscribeButtonAction(_ sender: Any) {
//        clickToSubscribeButton(sender: sender as! UIButton)
    }
    
    @IBAction func continueWatchingButtonAction(_ sender: Any) {
        if Globals.isloggedIn == true {
            SceneDelegate.getSceneDelegate().showDashboard()
        }
        else {
            if self.presentingViewController != nil {
                dismiss(animated: true) {
                    let story = UIStoryboard(name: "Login", bundle: nil)
                    let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                    let nav = UINavigationController(rootViewController: vc)
                nav.modalPresentationStyle = .fullScreen
                    UIApplication.topViewController()?.present(nav, animated: true)
                }
            }
            else {
                
                self.navigationController?.popViewController(animated: true)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    
                    let story = UIStoryboard(name: "Login", bundle: nil)
                    let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                    let nav = UINavigationController(rootViewController: vc)
                nav.modalPresentationStyle = .fullScreen
                    UIApplication.topViewController()?.present(nav, animated: true)
                }
                
            }
            
        }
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

                 // wifi = ["en0"]
                 // wired = ["en2", "en3", "en4"]
                 // cellular = ["pdp_ip0","pdp_ip1","pdp_ip2","pdp_ip3"]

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
    
    func getSubscriptionInfo() {
     if Network.reachability?.status == .unreachable {
         let storyboard = UIStoryboard(name: "Login", bundle: nil)
         let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
         vc.viewController = self
         self.present(vc, animated: true)
         return
     }

//     Subscription().getSubscriptionInfo(reAuthorizeForExpiredToken: true) { [weak self] response in
//         guard let self = self else { return }
//         DispatchQueue.main.async {
//             self.subscriptionInfoModel = response
//             self.tableView.reloadData()
//
//              // default to first row
//             if self.iscomingFromSubscription{
//                 if let packageList = self.subscriptionInfoModel?.package_list {
//                     if self.iscomingFromSubscription, let selectedModel = self.SelectedPackagemodel {
//                         if let matchIndex = packageList.firstIndex(where: { $0.s_package?.package_id == selectedModel.s_package?.package_id }) {
//                             var selectedIndex = IndexPath(row: matchIndex, section: 0)
//                             DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [self] in
//                                 self.tableView.selectRow(at: selectedIndex, animated: false, scrollPosition: .none)
//                                 self.tableView(self.tableView, didSelectRowAt: selectedIndex)
//                             }
//                         }
//                     }
//
//
//                 }
//             }
//                 else{
//                     var selectedIndex: IndexPath = IndexPath(row: 0, section: 0)
//                     self.tableView.selectRow(at: selectedIndex, animated: false, scrollPosition: .none)
//                     self.tableView(self.tableView, didSelectRowAt: selectedIndex)
//                 }
//
//
//
//                 // In-App Purchase setup
//                 if let packageList = self.subscriptionInfoModel?.package_list{
//                     if let ids = packageList.map({ $0.s_package?.iosplan_id }) as? [String] {
//                         print("new ids - ", ids)
//                         InAppPurchaseManager.sharedManager.productIds.removeAll()
//                         InAppPurchaseManager.sharedManager.productIds.append(contentsOf: ids)
//                         InAppPurchaseManager.sharedManager.start(withHandler: DemoTransactionHandler())
//                     }
//                 }
//
//         }
//     }
        
        Subscription().getSubscriptionInfo(reAuthorizeForExpiredToken: true) { [weak self] response in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.subscriptionInfoModel = response
                self.tableView.reloadData()
                self.tableView.layoutIfNeeded() // ensure rows are laid out

                let restoreAllowed = (Globals.appConfig?.Others?.restore_purchase?.is_allow == 1 && Globals.isloggedIn)

                if self.iscomingFromSubscription,
                   let packageList = self.subscriptionInfoModel?.package_list,
                   let selectedModel = self.SelectedPackagemodel,
                   let matchIndex = packageList.firstIndex(where: { $0.s_package?.package_id == selectedModel.s_package?.package_id }) {
                    
                    // Adjust for restore row
                    let row = restoreAllowed ? matchIndex + 1 : matchIndex
                    let indexPath = IndexPath(row: row, section: 0)
                    self.tableView.selectRow(at: indexPath, animated: false, scrollPosition: .none)
                    self.tableView(self.tableView, didSelectRowAt: indexPath)

                } else {
                    // Default to first package
                    let row = restoreAllowed ? 1 : 0
                    let indexPath = IndexPath(row: row, section: 0)
                    self.tableView.selectRow(at: indexPath, animated: false, scrollPosition: .none)
                    self.tableView(self.tableView, didSelectRowAt: indexPath)
                }

                // In-App Purchase setup
                if let packageList = self.subscriptionInfoModel?.package_list {
                    let ids = packageList.compactMap { $0.s_package?.iosplan_id }
                    print("new ids - ", ids)
                    InAppPurchaseManager.sharedManager.productIds = ids
                    InAppPurchaseManager.sharedManager.start(withHandler: DemoTransactionHandler())
                }
            }
        }

 }

    
    @objc func termsAction(sender: UIButton) {
        let story = UIStoryboard(name: "Login", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "TermsOfUseViewController")
        self.navigationController?.pushViewController(screen, animated: true)
    }
    
    @objc func clickToSubscribeButton(sender: UIButton) {
        Globals.loadTime = Date().currentTimeMillis()
        
        guard let model = subscriptionInfoModel?.package_list?[sender.tag] else { return }
        print(sender.tag)
        // Check if discount_val is empty and treat it as zero
        let discountValString = model.s_package?.discount_val?.isEmpty ?? true ? "0.0" : model.s_package?.discount_val
        
        if Globals.isloggedIn {
            let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscriptionPaymentViewController") as? SubscriptionPaymentViewController
            
            if let discountedValue: Float = Float(discountValString ?? "0.0") {
                if discountedValue > 0.0 {
                    vc?.price = model.s_package?.discounted_price ?? ""
                } else {
                    vc?.price =  model.s_package?.p_price ?? ""
                }
            }
            
            let totalPeriod = "\(model.s_package?.period_interval ?? "") \(model.s_package?.period ?? "") Pack"
            vc?.totalPeriod = totalPeriod
            vc?.package = model
            self.navigationController?.pushViewController(vc!, animated: true)
            
        } else {
            let vc = UIStoryboard.init(name: "Login", bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscriptontEnterDetailViewController") as? SubscriptontEnterDetailViewController
            
            if let discountedValue: Float = Float(discountValString ?? "0.0") {
                if discountedValue > 0.0 {
                    let price = model.s_package?.discounted_price ?? ""
                    UserDefaults.standard.set(price, forKey: "price")
                } else {
                    let price = model.s_package?.p_price ?? ""
                    UserDefaults.standard.set(price, forKey: "price")
                }
            }
            
            let totalPeriod = "\(model.s_package?.period_interval ?? "") \(model.s_package?.period ?? "") Pack"
            vc?.package = model
            self.navigationController?.pushViewController(vc!, animated: true)
        }
    }

    
//    @objc func clickToCollapseButton(sender: UIButton) {
//        self.selectedIndex = sender.tag
//        if subscriptionInfoModel?.package_list?[sender.tag].isSelected ?? false {
//            subscriptionInfoModel?.package_list?[sender.tag].isSelected = false
//            isReload = true
//            self.tableView.reloadData()
//        }else {
//            for i in 0..<(subscriptionInfoModel?.package_list?.count ?? 0){
//                if subscriptionInfoModel?.package_list?[i].s_id == subscriptionInfoModel?.package_list?[sender.tag].s_id{
//                    subscriptionInfoModel?.package_list?[i].isSelected = true
//                }else{
//                    subscriptionInfoModel?.package_list?[i].isSelected = false
//                }
//            }
//            isReload = true
//            self.tableView.reloadData()
//
//        }
//    }
    
    @objc func restoringPurchase(_ sender: UIButton) {
        
//       LoginRequest().getSubscriptionDetailNew()
        
//       self.getUserLastPackage()
        
//        let productIDsToRestore = [String]()
//        let refresh = SKReceiptRefreshRequest()
//        refresh.delegate = self
//        refresh.start()
//        guard let identifier = transaction.transactionIdentifier else {return}
//        if productIDsToRestore.contains(identifier) {
//        // Re-download the Apple-hosted content
//        }
//        SKPaymentQueue.default().finishTransaction(transaction)
        
        sender.isEnabled = false
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            sender.isEnabled = true
        }
        
        self.activityIndicatorView.isHidden = false
        self.activityIndicatorView.style = .large
        self.activityIndicatorView.color = .systemYellow
        self.activityIndicatorView.startAnimating()
        
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                guard let self = self else { return }
                if self.activityIndicatorView.isAnimating {
                    self.activityIndicatorView.stopAnimating()
                    self.activityIndicatorView.isHidden = true
                    print("Restore timed out – hiding loader")
                }
            }
       
        
        InAppPurchaseManager.sharedManager.revalidateAllPurchases { receipts, error in
            DispatchQueue.main.async {
                
                self.activityIndicatorView.stopAnimating()
                self.activityIndicatorView.isHidden = true
                if let error = error {
                    print("error restoring purchases: \(error)")
                    // Inform user (e.g., UIAlertController with error.description())
                } else if let receipts = receipts, receipts.count > 0 {
                    // Success – unlock content or subscriptions
                } else {
                    // Nothing to restore – show appropriate message
                }
            }
        }
    }
    
    func getUserLastPackage() {
        
        DispatchQueue.global(qos: .background).async {
            
            // Background Thread
            
            DispatchQueue.global().async {
                HTTPRequests().getLastPackage(reAuthorizeForExpiredToken: true) { (response, error) in
                    if let res = response as? userLastPackage_Result {
                        self.lastUserPackage = res
                        if Int(self.lastUserPackage?.package_detail?.package_id ?? "") ?? 0 > 0 {
                            
                            DispatchQueue.main.async {
                                
                                self.paymentApi(isPlanId: self.lastUserPackage?.package_detail?.iosplan_id ?? "", packageMode: self.package?.s_package?.package_mode ?? "", location : self.jsonObject, state: self.userRegion, packageId : self.lastUserPackage?.package_detail?.package_id ?? "")
                                
                            }
                            //                            DispatchQueue.main.async {
                            //                                UIApplication.shared.open(URL(string: "https://apps.apple.com/account/subscriptions")!, options: [:], completionHandler: nil)
                            //                            }
                        }else{
                            Utils.showAlert(message: "You have not subscribed any package yet") {
                                print("Hello")
                            }
                        }
                    }else if let e = error {
                        print("lastUserPackage - \(e)")
                        if e == "status code: 0" {
                            Utils.showAlert(message: "You have not subscribed any package yet"){
                                print("Hello")
                            }
                        }
                    }
                }
            }
        }
    }
    
    
    
    func paymentApi(isPlanId : String, packageMode : String, location: NSMutableDictionary, state: String, packageId : String){
        if let id = Globals.loggedInUser?.id, let mob = Globals.loggedInUser?.contact_no {
            self.activityIndicatorView.isHidden = false
            self.activityIndicatorView.startAnimating()
            
            var params = [String:String]()
            params["id"] = packageId
            params["package_mode"] = packageMode
            
            if let id = Globals.loggedInUser?.id, let mob = Globals.loggedInUser?.contact_no {
                var params = [String: String]()
                params["id"] = self.package?.s_id
                params["package_mode"] = self.package?.s_package?.package_mode
                
                HomeRequest().createOrder(c_id: "\(id)", cart: params, payment_mode: "1", mobile_number: mob, state: state, location: self.jsonObject) { response, error in
                    if  response != nil{
                        self.createOrderResponse = response as? CreateOrderResponse
                        if let orderId = self.createOrderResponse?.id{
                            self.order_id = "\(orderId)"
                        }
                        
                        
                        if let products = InAppPurchaseManager.sharedManager.availableProducts() {
                            let filters = products.filter { prod in
                                return prod.productIdentifier == isPlanId
                            }
                            
                            if filters.count > 0 {
                                DispatchQueue.main.async {
                                    Toast.showToast(message: "Please wait.", controller: self)
                                }
                                
                                if let product = filters.first {
                                    DispatchQueue.main.async {
                                       // self.paymentButton.isEnabled = false
                                    }
                                    
                                    InAppPurchaseManager.sharedManager.purchaseProduct(product) { (receipts, error) in
                                        DispatchQueue.main.async {
                                           // self.paymentButton.isEnabled = true
                                            
                                            if let error = error {
                                                Utils.showMessagePop(message: String(describing: error), type: 1)
                                                self.orderAcknowlegdement(status: false, trans_id: receipts?.first?.transactionID ?? "", receiptData: "")
                                                print("Error In APP Purchase", String(describing: error))
                                            } else if let receipts = receipts {
                                                print("receipts In APP Purchase", String(describing: receipts))
                                                print("Congratulations! You're subscribed.")
                                                Toast.showToast(message: "Congratulations! You're subscribed.", controller: self)
                                                
//                                                self.receiptsToString(receipts)!
                                               // self.orderAcknowlegdement(status: true, trans_id: receipts.first?.transactionID ?? "", receiptData: self.receiptsToString(receipts)!)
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
        }
    }
    
    
    // Function to convert receipts to a string
    func receiptsToString(_ receipts: [InAppPurchaseReceipt]) -> String? {
        if let latestTransaction = receipts.first,
           let receiptURL = Bundle.main.appStoreReceiptURL,
           let receiptData = try? Data(contentsOf: receiptURL) {
            self.validateAppReceipt(receiptData) { (appReceiptJSON, error) in
                if let appReceiptJSON = appReceiptJSON as? String {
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
           // let validationURLString = "https://sandbox.itunes.apple.com/verifyReceipt"  // this works but as noted above it's best to use your own trusted server
             let validationURLString = "https://buy.itunes.apple.com/verifyReceipt" // for production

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
            

    
    func orderAcknowlegdement (status : Bool, trans_id: String,receiptData:String) {
        
        if status{
            if let id = Globals.loggedInUser?.id {
                if (order_id?.count ?? 0 > 0) && (Int(self.lastUserPackage?.package_detail?.package_id ?? "") ?? 0 > 0) {
                    //                Toast.showToast(message: "Complete Order Start", controller: self)
                    HomeRequest().completeOrder(c_id: "\(id)", subscription_id: self.lastUserPackage?.package_detail?.package_id ?? "", order_id: self.order_id ?? "", trans_id: trans_id, paymentData: trans_id, status: status,receiptData: receiptData) { response, result in
                        print(response)
                        print(result)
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
                                                
                                                if res.is_subscriber == "1"
                                                {
                                                    //
                                                    let story = UIStoryboard(name: "Login", bundle: nil)
                                                    let vc = story.instantiateViewController(withIdentifier: "SubscriptionDetailsViewController") as? SubscriptionDetailsViewController
                                                    vc?.subscriptionDetails = res
                                                    self.navigationController?.pushViewController(vc!, animated: true)
                                                    //SceneDelegate.getSceneDelegate().showDashboard()
                                                }
                                                //
                                            }
                                        }
                                    }
                                }
                            }
                            
                            
                            
                            //Utils.showMessagePop(message: String(describing: error), type: 1)
                            
                        }
                    }
                }
            }
        }
    }
    
    func extractListItems(from string: String) -> [String] {
        do {
            let regex = try NSRegularExpression(pattern: "<li>(.*?)</li>", options: [])
            let nsString = string as NSString
            let results = regex.matches(in: string, options: [], range: NSRange(location: 0, length: nsString.length))

            return results.map {
                nsString.substring(with: $0.range(at: 1))
            }
        } catch let error {
            print("Invalid regex pattern: \(error.localizedDescription)")
            return []

        }

        let listItems = extractListItems(from: string)
        print(listItems)
    }


}
extension SubscriptionViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if Globals.isloggedIn {
            let config = Globals.appConfig?.Others
            if config?.restore_purchase?.is_allow == 1 {
                return (subscriptionInfoModel?.package_list?.count ?? 0) + 1
            } else {
                return subscriptionInfoModel?.package_list?.count ?? 0
            }
        } else {
            return subscriptionInfoModel?.package_list?.count ?? 0
        }
    }
    
    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let config = Globals.appConfig?.Others
//        let restoreAllowed = (config?.restore_purchase?.is_allow == 1)
//        // Reset cell state
//        let cell: UITableViewCell
//        if indexPath.row < (subscriptionInfoModel?.package_list?.count ?? 0) {
//            cell = tableView.dequeueReusableCell(withIdentifier: "SubscriptionTableViewCell", for: indexPath) as! SubscriptionTableViewCell
//        } else {
//            cell = tableView.dequeueReusableCell(withIdentifier: "RestorePurchaseCell", for: indexPath) as! RestorePurchaseCell
//        }
//
//        // Configure cell based on indexPath and data
//        if indexPath.row < (subscriptionInfoModel?.package_list?.count ?? 0) {
//            if let subscriptionCell = cell as? SubscriptionTableViewCell {
//                subscriptionCell.selectionStyle = .none
//                if let model = subscriptionInfoModel?.package_list?[indexPath.row] {
//                    subscriptionCell.cellIndex = indexPath.row
//                    subscriptionCell.configureCellData(model: model)
//                    subscriptionCell.subscribeNowButton.tag = indexPath.row
//                 //   subscriptionCell.subscribeNowButton.addTarget(self, action: #selector(clickToSubscribeButton(sender:)), for: .touchUpInside)
//                    subscriptionCell.termsbtn.addTarget(self, action: #selector(termsAction(sender: )), for: .touchUpInside)
//                   // subscriptionCell.collapseButton.tag = indexPath.row
////                    subscriptionCell.collapseButton.addTarget(self, action: #selector(clickToCollapseButton(sender:)), for: .touchUpInside)
//                }
//                subscriptionCell.labelStrings = ["jbjvh"]
//            }
//        } else {
//            if let restoreCell = cell as? RestorePurchaseCell {
//                restoreCell.selectionStyle = .none
//                if let restoreConfig = config?.restore_purchase, restoreConfig.is_allow == 1 {
//                    restoreCell.restoreButton.setTitle(restoreConfig.btn, for: .normal)
//                    restoreCell.restoreButton.isUserInteractionEnabled = true
//                    restoreCell.restoreButton.addTarget(self, action: #selector(restoringPurchase(_:)), for: .touchUpInside)
//                    restoreCell.bottomLabel.text = restoreConfig.text?.htmlToString
//                    restoreCell.headerLabel.text = restoreConfig.heading
//                }
//            }
//        }
//
//        // Configure cell visibility based on config
//        if let continueConfig = config?.ContinueFree {
//            if continueConfig.is_allow == 1 {
//                if let subscriptionCell = cell as? SubscriptionTableViewCell {
//                    self.continueHeaderLbl.text = continueConfig.text1
//                    self.continueSubLbl.text = continueConfig.text2
//                    self.continueFreeView.isHidden = false
//                }
//            } else {
//                self.continueFreeView.isHidden = true
//            }
//        }
//
//        return cell
//    }

//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        if Globals.isloggedIn {
//            let config = Globals.appConfig?.Others?.restore_purchase
//            if config?.is_allow == 1 {
//                if indexPath.row >= subscriptionInfoModel?.package_list?.count ?? 0 {
//                    return
//                }
//            }
//        }
//        self.selectedIndex = indexPath.row
//        if subscriptionInfoModel?.package_list?[indexPath.row].isSelected ?? false {
//            subscriptionInfoModel?.package_list?[indexPath.row].isSelected = false
//            let cell: UITableViewCell
//            if indexPath.row < (subscriptionInfoModel?.package_list?.count ?? 0) {
//                cell = tableView.dequeueReusableCell(withIdentifier: "SubscriptionTableViewCell", for: indexPath) as! SubscriptionTableViewCell
//            } else {
//                cell = tableView.dequeueReusableCell(withIdentifier: "RestorePurchaseCell", for: indexPath) as! RestorePurchaseCell
//            }
//            let subscriptionCell = cell as? SubscriptionTableViewCell
//            subscriptionCell?.boundryColor1.backgroundColor = .red
//            subscriptionCell?.boundryColor2.backgroundColor = .red
//            subscriptionCell?.boundryColor3.backgroundColor = .red
//            subscriptionCell?.boundryColor4.backgroundColor = .red
//            subscriptionCell?.boundryColor5.backgroundColor = .red
//            isReload = true
//            self.tableView.reloadData()
//        } else {
//            for i in 0..<(subscriptionInfoModel?.package_list?.count ?? 0) {
//                if subscriptionInfoModel?.package_list?[i].s_id == subscriptionInfoModel?.package_list?[indexPath.row].s_id {
//                    subscriptionInfoModel?.package_list?[i].isSelected = true
//                } else {
//                    subscriptionInfoModel?.package_list?[i].isSelected = false
//                }
//            }
//            isReload = true
//            self.tableView.reloadData()
//        }
//    }
    
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        if Globals.isloggedIn {
//            let config = Globals.appConfig?.Others
//            let packageCount = subscriptionInfoModel?.package_list?.count ?? 0
//            if config?.restore_purchase?.is_allow == 1 {
//                return packageCount + 1 // +1 for restore cell at top
//            } else {
//                return packageCount
//            }
//        } else {
//            return subscriptionInfoModel?.package_list?.count ?? 0
//        }
//    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let config = Globals.appConfig?.Others
        let restoreAllowed = (Globals.isloggedIn && config?.restore_purchase?.is_allow == 1)

        // ✅ Row 0 = RestorePurchaseCell
        if restoreAllowed && indexPath.row == 0 {
            let restoreCell = tableView.dequeueReusableCell(withIdentifier: "RestorePurchaseCell", for: indexPath) as! RestorePurchaseCell
            restoreCell.selectionStyle = .none
            if let restoreConfig = config?.restore_purchase {
                restoreCell.restoreButton.setTitle(restoreConfig.btn, for: .normal)
                restoreCell.restoreButton.isUserInteractionEnabled = true
                restoreCell.restoreButton.addTarget(self, action: #selector(restoringPurchase(_:)), for: .touchUpInside)
                restoreCell.bottomLabel.text = restoreConfig.text?.htmlToString
                restoreCell.headerLabel.text = restoreConfig.heading
            }
            return restoreCell
        }

        // ✅ Subscription cells (shift index if restore cell exists)
        let adjustedIndex = restoreAllowed ? indexPath.row - 1 : indexPath.row
        let subscriptionCell = tableView.dequeueReusableCell(withIdentifier: "SubscriptionTableViewCell", for: indexPath) as! SubscriptionTableViewCell
        subscriptionCell.selectionStyle = .none

        if let model = subscriptionInfoModel?.package_list?[adjustedIndex] {
            subscriptionCell.cellIndex = adjustedIndex
            subscriptionCell.configureCellData(model: model)
            subscriptionCell.subscribeNowButton.tag = adjustedIndex
            subscriptionCell.termsbtn.addTarget(self, action: #selector(termsAction(sender:)), for: .touchUpInside)
        }
        subscriptionCell.labelStrings = ["jbjvh"]

        // ContinueFree config
        if let continueConfig = config?.ContinueFree {
            if continueConfig.is_allow == 1 {
                self.continueHeaderLbl.text = continueConfig.text1
                self.continueSubLbl.text = continueConfig.text2
                self.continueFreeView.isHidden = false
            } else {
                self.continueFreeView.isHidden = true
            }
        }

        return subscriptionCell
    }


//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        guard let config = Globals.appConfig?.Others?.restore_purchase,
//              indexPath.row < (subscriptionInfoModel?.package_list?.count ?? 0) else { return }
//
//        subscribeButton.tag = indexPath.row
//        subscribeButton.addTarget(self, action: #selector(clickToSubscribeButton(sender:)), for: .touchUpInside)
//
//
//
//
//        // Deselect the previously selected cell
//        if let previousIndexPath = selectedIndexPath, previousIndexPath != indexPath {
//            subscriptionInfoModel?.package_list?[previousIndexPath.row].isSelected = false
//            if let previousCell = tableView.cellForRow(at: previousIndexPath) as? SubscriptionTableViewCell {
//                // Set the boundary color of the previous cell to white
//                previousCell.boundryColor1.backgroundColor = .white
//                previousCell.boundryColor2.backgroundColor = .white
//                previousCell.boundryColor3.backgroundColor = .white
//                previousCell.boundryColor4.backgroundColor = .white
//                previousCell.boundryColor5.backgroundColor = .white
//                previousCell.recommendedLabel.layer.borderColor = UIColor.white.cgColor
//                previousCell.totalAmountLbl.textColor = .white
//                previousCell.perMonthLbl.textColor = .white
//                previousCell.totalMonthLbl.textColor = .white
//                previousCell.currencyLbl.textColor = .white
//                previousCell.recommendedLabel.textColor = .white
//                previousCell.subscriptionValidLabel.textColor = .white
//
//            }
//        }
//
//        // Update the selected cell
//        let isSelected = subscriptionInfoModel?.package_list?[indexPath.row].isSelected ?? false
//        subscriptionInfoModel?.package_list?[indexPath.row].isSelected = !isSelected
//
//        if let selectedCell = tableView.cellForRow(at: indexPath) as? SubscriptionTableViewCell {
//            if !isSelected {
//                // Set the boundary color of the selected cell to yellow
//                selectedCell.boundryColor1.backgroundColor = UIColor(named: "button_red")
//                selectedCell.boundryColor2.backgroundColor = UIColor(named: "button_red")
//                selectedCell.boundryColor3.backgroundColor = UIColor(named: "button_red")
//                selectedCell.boundryColor4.backgroundColor = UIColor(named: "button_red")
//                selectedCell.boundryColor5.backgroundColor = UIColor(named: "button_red")
//                selectedCell.recommendedLabel.layer.borderColor = UIColor(named: "button_red")?.cgColor
//                selectedCell.totalAmountLbl.textColor = UIColor(named: "button_red")
//                selectedCell.perMonthLbl.textColor = UIColor(named: "button_red")
//                selectedCell.totalMonthLbl.textColor = UIColor(named: "button_red")
//                selectedCell.currencyLbl.textColor = UIColor(named: "button_red")
//                selectedCell.recommendedLabel.textColor = UIColor(named: "button_red")
//                selectedCell.subscriptionValidLabel.textColor = UIColor(named: "button_red")
//
//
//            }
////            else {
////                // Deselecting the cell, revert to white
////                selectedCell.boundryColor1.backgroundColor = .lightGray
////                selectedCell.boundryColor2.backgroundColor = .lightGray
////                selectedCell.boundryColor3.backgroundColor = .lightGray
////                selectedCell.boundryColor4.backgroundColor = .lightGray
////                selectedCell.boundryColor5.backgroundColor = .lightGray
////                selectedCell.recommendedLabel.layer.borderColor = UIColor.lightGray.cgColor
////            }
//        }
//        // Store the currently selected indexPath
//        let discountValString = model?.s_package?.discount_val?.isEmpty ?? true ? "0.0" : model?.s_package?.discount_val
//        if !isSelected {
//            selectedIndexPath = indexPath
//            if let selectedPackage = subscriptionInfoModel?.package_list?[indexPath.row] {
//                // Update the price label with the price of the selected package
//                if let currency = selectedPackage.s_package?.p_currency,
//                   let price = selectedPackage.s_package?.discounted_price {
//                    priceLabel.text = "\(currency) \(price)"
////                    subscribeButton.setTitle("PAY - \(currency) \(price)", for: .normal)
////                    textView.text = "\(selectedPackage.s_package?.description)" + "\(longDescription)"
//                } else {
//                    priceLabel.text = "₹ 0.00" // Provide a default or fallback
//                }
//                if let htmlDescription = selectedPackage.s_package?.description?.htmlToAttributedString {
//                    let combinedAttributedString = NSMutableAttributedString()
//                    let mutableHtmlDescription = NSMutableAttributedString(attributedString: htmlDescription)
//                    let htmlAttributes: [NSAttributedString.Key: Any] = [
//                        .font: UIFont.systemFont(ofSize: 12),
//                        .foregroundColor: UIColor.white // Set your desired color for the HTML description
//                    ]
//                    mutableHtmlDescription.addAttributes(htmlAttributes, range: NSRange(location: 0, length: mutableHtmlDescription.length))
//                    combinedAttributedString.append(mutableHtmlDescription)
//                    let subsinterval = (selectedPackage.s_package?.period_interval ?? "") + " " + (selectedPackage.s_subscription_validity ?? "")
//                    let staticText = "Payments will be charged by iTunes at confirmation of purchase. Subscription automatically renews unless auto renew is turned off at least 24 hours before the end. Subscription may be managed by the user and auto renews, and can be canceled from active subscription. Subscription renewal tenure is mentioned on the given package."
//                    let staticAttributes: [NSAttributedString.Key: Any] = [
//                        .font: UIFont.systemFont(ofSize: 12), // Adjust font size and type as needed
//                        .foregroundColor: UIColor.white // Set your desired color
//                    ]
//                    let staticAttributedString = NSAttributedString(string: staticText, attributes: staticAttributes)
//                    combinedAttributedString.append(staticAttributedString)
//                    self.textView.attributedText = combinedAttributedString
//                } else {
//                    self.textView.text = ""
//                }
////                priceLabel.text = "@\(selectedPackage.s_package?.p_currency) \(selectedPackage.s_package?.discounted_price ?? "0.00")"
////                daysLabel.text = "\(selectedPackage.s_package?.p_name)"
//                if selectedPackage.s_package?.p_name == "1 Year"{
//                    daysLabel.text = "Yearly Plan"
//                }else if selectedPackage.s_package?.p_name == "6 Month"{
//                    daysLabel.text = "Half Yearly Plan"
//                }else if selectedPackage.s_package?.p_name == "3 Month"{
//                    daysLabel.text = "Quarterly Plan"
//                }else if selectedPackage.s_package?.p_name == "1 Month"{
//                    daysLabel.text = "Monthly Plan"
//                }else if selectedPackage.s_package?.p_name == "1 Year  - Pack"{
//                    daysLabel.text = "Yearly Plan"
//                }else if selectedPackage.s_package?.p_name == "6 Month - Pack"{
//                    daysLabel.text = "Half Yearly Plan"
//                }else if selectedPackage.s_package?.p_name == "3 Month - Pack"{
//                    daysLabel.text = "Quarterly Plan"
//                }else if selectedPackage.s_package?.p_name == "1 Month - Pack"{
//                    daysLabel.text = "Monthly Plan"
//                }else{
//                    daysLabel.text = selectedPackage.s_package?.p_name
//                    print(model?.s_package?.p_name)
//                }
//            }
//        } else {
////            selectedIndexPath = nil // If deselected, clear the selection
////            priceLabel.text = "Select Plan" // Clear the price label if nothing is selected
////            daysLabel.text = ""
//        }
//    }
    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        if Globals.isloggedIn {
//            let config = Globals.appConfig?.Others?.restore_purchase
//            if config?.is_allow == 1 {
//                if indexPath.row < subscriptionInfoModel?.package_list?.count ?? 0 {
//                    if subscriptionInfoModel?.package_list?[indexPath.row].isSelected ?? false {
//                        return 130
//                    } else {
//                        return 130
//                    }
//                } else {
//                    return 160
//                }
//            } else {
//                if subscriptionInfoModel?.package_list?[indexPath.row].isSelected ?? false {
//                    return 120
//                } else {
//                    return 120
//                }
//            }
//        } else {
//            if subscriptionInfoModel?.package_list?[indexPath.row].isSelected ?? false {
//                return 130
//            } else {
//                return 130
//            }
//        }
//    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let restoreAllowed = (Globals.appConfig?.Others?.restore_purchase?.is_allow == 1 && Globals.isloggedIn)

        // ✅ Ignore tap on RestorePurchaseCell
        if restoreAllowed && indexPath.row == 0 {
            return
        }

        // ✅ Adjust index if restore cell exists
        let adjustedIndex = restoreAllowed ? indexPath.row - 1 : indexPath.row
        guard adjustedIndex >= 0, adjustedIndex < (subscriptionInfoModel?.package_list?.count ?? 0) else { return }

        subscribeButton.tag = adjustedIndex
        subscribeButton.addTarget(self, action: #selector(clickToSubscribeButton(sender:)), for: .touchUpInside)

        // Deselect previous
        if let previousIndexPath = selectedIndexPath, previousIndexPath != indexPath {
            let previousAdjusted = restoreAllowed ? previousIndexPath.row - 1 : previousIndexPath.row
            subscriptionInfoModel?.package_list?[previousAdjusted].isSelected = false
            if let previousCell = tableView.cellForRow(at: previousIndexPath) as? SubscriptionTableViewCell {
                previousCell.boundryColor1.backgroundColor = .white
                previousCell.boundryColor2.backgroundColor = .white
                previousCell.boundryColor3.backgroundColor = .white
                previousCell.boundryColor4.backgroundColor = .white
                previousCell.boundryColor5.backgroundColor = .white
                previousCell.recommendedLabel.layer.borderColor = UIColor.white.cgColor
                previousCell.totalAmountLbl.textColor = .white
                previousCell.perMonthLbl.textColor = .white
                previousCell.totalMonthLbl.textColor = .white
                previousCell.currencyLbl.textColor = .white
                previousCell.recommendedLabel.textColor = .white
                previousCell.subscriptionValidLabel.textColor = .white
            }
        }

        // Toggle selected state
        let isSelected = subscriptionInfoModel?.package_list?[adjustedIndex].isSelected ?? false
        subscriptionInfoModel?.package_list?[adjustedIndex].isSelected = !isSelected

        if let selectedCell = tableView.cellForRow(at: indexPath) as? SubscriptionTableViewCell {
            if !isSelected {
                // Highlight selected cell
                let red = UIColor(named: "button_red") ?? .red
                selectedCell.boundryColor1.backgroundColor = red
                selectedCell.boundryColor2.backgroundColor = red
                selectedCell.boundryColor3.backgroundColor = red
                selectedCell.boundryColor4.backgroundColor = red
                selectedCell.boundryColor5.backgroundColor = red
                selectedCell.recommendedLabel.layer.borderColor = red.cgColor
                selectedCell.totalAmountLbl.textColor = red
                selectedCell.perMonthLbl.textColor = red
                selectedCell.totalMonthLbl.textColor = red
                selectedCell.currencyLbl.textColor = red
                selectedCell.recommendedLabel.textColor = red
                selectedCell.subscriptionValidLabel.textColor = red
            }
        }

        // Update labels and description
        if !isSelected {
            selectedIndexPath = indexPath
            if let selectedPackage = subscriptionInfoModel?.package_list?[adjustedIndex] {
                // Update price
                if let currency = selectedPackage.s_package?.p_currency,
                   let price = selectedPackage.s_package?.discounted_price {
                    priceLabel.text = "\(currency) \(price)"
                } else {
                    priceLabel.text = "₹ 0.00"
                }

                // Update description
                if let htmlDescription = selectedPackage.s_package?.description?.htmlToAttributedString {
                    let combinedAttributedString = NSMutableAttributedString()
                    let mutableHtmlDescription = NSMutableAttributedString(attributedString: htmlDescription)
                    let htmlAttributes: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 12),
                        .foregroundColor: UIColor.white
                    ]
                    mutableHtmlDescription.addAttributes(htmlAttributes, range: NSRange(location: 0, length: mutableHtmlDescription.length))
                    combinedAttributedString.append(mutableHtmlDescription)

                    let staticText = "Payments will be charged by iTunes at confirmation of purchase. Subscription automatically renews unless auto renew is turned off at least 24 hours before the end. Subscription may be managed by the user and auto renews, and can be canceled from active subscription. Subscription renewal tenure is mentioned on the given package."
                    let staticAttributes: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 12),
                        .foregroundColor: UIColor.white
                    ]
                    let staticAttributedString = NSAttributedString(string: staticText, attributes: staticAttributes)
                    combinedAttributedString.append(staticAttributedString)

                    self.textView.attributedText = combinedAttributedString
                } else {
                    self.textView.text = ""
                }

                // Update plan name
                switch selectedPackage.s_package?.p_name {
                case "1 Year", "1 Year  - Pack": daysLabel.text = "Yearly Plan"
                case "6 Month", "6 Month - Pack": daysLabel.text = "Half Yearly Plan"
                case "3 Month", "3 Month - Pack": daysLabel.text = "Quarterly Plan"
                case "1 Month", "1 Month - Pack": daysLabel.text = "Monthly Plan"
                default: daysLabel.text = selectedPackage.s_package?.p_name
                }
            }
        }
    }

    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if Globals.isloggedIn {
            let restoreAllowed = Globals.appConfig?.Others?.restore_purchase?.is_allow == 1
            
            // ✅ Row 0 is RestorePurchaseCell when restore is allowed
            if restoreAllowed && indexPath.row == 0 {
                return 160
            }
            
            // ✅ Subscription cells (shift index if restore exists)
            let adjustedIndex = restoreAllowed ? indexPath.row - 1 : indexPath.row
            if subscriptionInfoModel?.package_list?[adjustedIndex].isSelected ?? false {
                return 130
            } else {
                return 130
            }
        } else {
            // ✅ Not logged in → only subscriptions
            if subscriptionInfoModel?.package_list?[indexPath.row].isSelected ?? false {
                return 130
            } else {
                return 130
            }
        }
    }

}


class RestorePurchaseCell: UITableViewCell{
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var bottomLabel: UILabel!
    @IBOutlet weak var restoreButton: UIButton!
}
