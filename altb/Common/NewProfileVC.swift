//
//  NewProfileVC.swift
//  altb
//
//  Created by Sandeep Kumar on 22/04/24.
//

import UIKit

class NewProfileVC: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    
    var transactionList = [ModelTransactionHistory]()
    @IBOutlet weak var profileView: UIView!
    
    
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var mailId: UILabel!
    @IBOutlet weak var editButton: UIButton!
    
    @IBOutlet weak var listTableView: UITableView!
    
    @IBOutlet weak var backButton: UIBarButtonItem!
    
    
    @IBOutlet weak var testButton: UIButton!
    
    @IBOutlet weak var loginMailBtn: UIButton!
    
    var currentPackage: ModelTransactionHistory?
    
    var array = ["Notification","Subscription","Parental Controls","WatchList","Terms & Conditions","Privacy Policy","Support","Share App","Logout"]
    var subscription: Bool = false
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        listTableView.separatorStyle = .none
        if Globals.isloggedIn{
            let footerView = createFooterView()
            listTableView.tableFooterView = footerView
        }else{
            
        }
        //   GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Profile")
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "Profile")
        
        
        
        
        if #available(iOS 13.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(red: 16, green: 14, blue: 34, alpha: 0) // Set your desired color here
            
            // Customize title color if needed
            appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
            
            navigationController?.navigationBar.standardAppearance = appearance
            navigationController?.navigationBar.scrollEdgeAppearance = appearance
            
            // Optionally customize tint color of bar button items
            navigationController?.navigationBar.tintColor = UIColor.white
        } else {
            // Fallback for earlier iOS versions
            self.navigationController?.navigationBar.barTintColor = UIColor.blue // Set your desired color here
            self.navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        }
        
        
//        DispatchQueue.global(qos: .background).async {
//            if let userId = Globals.loggedInUser?.id {
//                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { [self] response in
//                    if let res = response {
//                        self.transactionList = res
//                        
//                        if Globals.isSubscribe == false{
//                            
//                            if transactionList.count != 0{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Plans"
//                                }
//                            }
//                            
//                            else{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Now"
//                                }
//                            }
//                        }
//                        else{
//                            
//                            if let index = array.firstIndex(of: "Subscribe Plans") {
//                                array[index] = "Subscribe Plans"
//                            }
//                            
//                        }
//
//                        
//                        
//                        
//                    }
//                })
//            }
//        }
        
      
        
        fetchTransactionDetails()
        
        
//        if Globals.isSubscribe == false{
//            if let index = array.firstIndex(of: "Subscribe Plans") {
//                array[index] = "Subscribe Now"
//            }
//        }
//        else{
//            
//            if let index = array.firstIndex(of: "Subscribe Plans") {
//                array[index] = "Subscribe Plans"
//            }
//            
//        }
        
//        DispatchQueue.global(qos: .background).async { [self] in
//            if let userId = Globals.loggedInUser?.id {
////                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { [self] response in
////                    print("response data:---", response ?? [ModelTransactionHistory]())
//                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { [self] response in
//                    if let res = response {
//                        self.transactionList = res
//                        if Globals.isloggedIn == false{
//                            if transactionList.count != 0{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Plans"
//                                }
//                            }
//                            
//                            else{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Now"
//                                }
//                            }
//                        }
//                        else{
//                            if transactionList.count != 0{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Plans"
//                                }
//                            }
//                            
//                            else{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Now"
//                                }
//                            }
//                        }
//                        
//                        
//                        
//                        if let res = response {
//                            if res.count > 0 {
//                                if let item = res[0] as? ModelTransactionHistory {
//                                    self.currentPackage = item
//                                    if self.currentPackage != nil{
//                                        print("Current Package",currentPackage)
//                                        if let index = array.firstIndex(of: "Subscribe Plans") {
//                                            array[index] = "Subscribe Plans"
//                                        }
//                                    }else{
//                                        print("Current Package",currentPackage)
//                                        if let index = array.firstIndex(of: "Subscribe Plans") {
//                                            array[index] = "Subscribe Now"
//                                        }
//                                    }
//                                }
//                            }else{
//                                print("ResCount is null ",res.count)
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Now"
//                                }
//                            }
//                        }
//                    }
////                    if Globals.isloggedIn == false{
////                        if transactionList.count != 0{
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Plans"
////                            }
////                        }
////                        
////                        else{
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Now"
////                            }
////                        }                   
////                    }
////                    else{
////                        if transactionList.count != 0{
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Plans"
////                            }
////                        }
////                        
////                        else{
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Now"
////                            }
////                        }
////                    }
////                    
////                    
////                    
////                    if let res = response {
////                        if res.count > 0 {
////                            if let item = res[0] as? ModelTransactionHistory {
////                                self.currentPackage = item
////                                if self.currentPackage != nil{
////                                    print("Current Package",currentPackage)
////                                    if let index = array.firstIndex(of: "Subscribe Plans") {
////                                        array[index] = "Subscribe Plans"
////                                    }
////                                }else{
////                                    print("Current Package",currentPackage)
////                                    if let index = array.firstIndex(of: "Subscribe Plans") {
////                                        array[index] = "Subscribe Now"
////                                    }
////                                }
////                            }
////                        }else{
////                            print("ResCount is null ",res.count)
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Now"
////                            }
////                        }
////                    }
//                })
//            }
//            else{
//                if let index = array.firstIndex(of: "Subscribe Plans") {
//                    array[index] = "Subscribe Now"
//                }
//            }
//        }
        
        
        
        if Globals.isloggedIn == false{
            loginMailBtn.isHidden = false
            mailId.text == " LOGIN "
        }else{
            loginMailBtn.isHidden = true
        }
        listTableView.delegate = self
        listTableView.dataSource = self
        reloadProfile()
        if Globals.isloggedIn == true{
            print(Globals.isloggedIn)
            let lastIndex = array.count - 1
            array[lastIndex] = "Logout"
        }else{
            let lastIndex = array.count - 1
            array[lastIndex] = "Sign In"
            print(Globals.isloggedIn)
        }
        //        if Globals.isloggedIn == false{
        //            if let index = array.firstIndex(of: "Subscribe Plans") {
        //                // Replace the element at the found index
        //                array[index] = "Subscribe Now"
        //            }
        //        }
        //        if Globals.isloggedIn == true{
        //            if Globals.isSubscribe == false{
        //                if let index = array.firstIndex(of: "Subscribe Plans") {
        //
        //                    array[index] = "Subscribe Now"
        //                }
        //            }else{
        //                if let index = array.firstIndex(of: "Subscribe Plans") {
        //
        //                    array[index] = "Subscribe Plans"
        //                }
        //            }
        //
        //        }
        
        
        
        //MARK: Added for crash
        //        let button = UIButton(type: .roundedRect)
        //              button.frame = CGRect(x: 20, y: 50, width: 100, height: 30)
        //              button.setTitle("Test Crash", for: [])
        //              button.addTarget(self, action: #selector(self.crashButtonTapped(_:)), for: .touchUpInside)
        //              view.addSubview(button)
        
    }
//    func createFooterView() -> UIView {
//            let footerView = UIView()
//        footerView.backgroundColor = UIColor(hex: 0x100E22, alpha: 0)
//        
//        
//            
//            let button = UIButton(type: .system)
//            button.setTitle("I want to delete my account", for: .normal)
//            button.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
//        button.tintColor = .white
//        let button2 = UIButton(type: .system)
//        button2.setTitle("Subscription", for: .normal)
//        button2.addTarget(self, action: #selector(buttonTapped2), for: .touchUpInside)
//    button2.tintColor = .white
//        let attributes: [NSAttributedString.Key: Any] = [
//                    .underlineStyle: NSUnderlineStyle.single.rawValue
//                ]
//                let attributedTitle = NSAttributedString(string: "I want to delete my account", attributes: attributes)
//                button.setAttributedTitle(attributedTitle, for: .normal)
//            // Set button's frame or use Auto Layout
//            button.translatesAutoresizingMaskIntoConstraints = false
//            footerView.addSubview(button)
//        footerView.addSubview(button2)
//            
//            // Set up Auto Layout constraints
//            NSLayoutConstraint.activate([
//                button.centerXAnchor.constraint(equalTo: footerView.centerXAnchor),
//                button.centerYAnchor.constraint(equalTo: footerView.centerYAnchor),
//                button.heightAnchor.constraint(equalToConstant: 44),
//                button.widthAnchor.constraint(equalToConstant: 300)
//            ])
//        NSLayoutConstraint.activate([
//            button2.centerXAnchor.constraint(equalTo: footerView.centerXAnchor),
//            button2.centerYAnchor.constraint(equalTo: footerView.centerYAnchor),
//            button2.heightAnchor.constraint(equalToConstant: 44),
//            button2.widthAnchor.constraint(equalToConstant: 300)
//        ])
//            
//            // Set the size of the footer view
//            footerView.frame.size = CGSize(width: listTableView.bounds.width, height: 120)
//            return footerView
//        }
    func createFooterView() -> UIView {
            let footerView = UIView()
            footerView.backgroundColor = UIColor(hex: 0x100E22, alpha: 0)
            
            // Create the first button
            let button1 = UIButton(type: .system)
            button1.setTitle("I want to delete my account", for: .normal)
            button1.tintColor = .white
            button1.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
        
            let button2 = UIButton(type: .system)
            button2.setTitle("Unsubscribed", for: .normal)
            button2.tintColor = .white
            button2.addTarget(self, action: #selector(buttonTapped2), for: .touchUpInside)
            // Set attributes for the first button
            let attributes: [NSAttributedString.Key: Any] = [
                .underlineStyle: NSUnderlineStyle.single.rawValue
            ]
            let attributedTitle = NSAttributedString(string: "I want to delete my account", attributes: attributes)
            button1.setAttributedTitle(attributedTitle, for: .normal)
            
            // Add buttons to footer view
            footerView.addSubview(button1)
            footerView.addSubview(button2)
            
            // Disable autoresizing masks
            button1.translatesAutoresizingMaskIntoConstraints = false
            button2.translatesAutoresizingMaskIntoConstraints = false
            
            // Set up Auto Layout constraints for the first button
        NSLayoutConstraint.activate([
                    button2.centerXAnchor.constraint(equalTo: footerView.centerXAnchor),
                    button2.topAnchor.constraint(equalTo: footerView.topAnchor, constant: 2),
                    button2.heightAnchor.constraint(equalToConstant: 44),
                    button2.widthAnchor.constraint(equalToConstant: 300)
                ])
                
                // Set up Auto Layout constraints for the first button (below button2)
                NSLayoutConstraint.activate([
                    button1.centerXAnchor.constraint(equalTo: footerView.centerXAnchor),
                    button1.topAnchor.constraint(equalTo: button2.bottomAnchor, constant: 2),
                    button1.heightAnchor.constraint(equalToConstant: 44),
                    button1.widthAnchor.constraint(equalToConstant: 300)
                ])
            
            // Set the size of the footer view
            footerView.frame.size = CGSize(width: listTableView.bounds.width, height: 120)
        if Globals.isSubscribe{
            button2.isHidden = false
        }else{
            button2.isHidden = true
        }
            return footerView
        }
    @objc func buttonTapped() {
        let story = UIStoryboard(name: "Settings", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "DeleteAccountViewController")
        self.navigationController?.pushViewController(screen, animated: true)
        }
    @objc func buttonTapped2() {
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    
    @IBAction func loGinMailButton(_ sender: Any) {
        
        if Globals.isloggedIn == true{
            let vc = UIStoryboard(name: "Settings", bundle: nil).instantiateViewController(withIdentifier: "SettingsViewController") as! SettingsViewController
            navigationController?.pushViewController(vc, animated: true)
        }else{
            let story = UIStoryboard(name: "Login", bundle: nil)
            let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
            let navigationController = UINavigationController(rootViewController: vc)
            navigationController.modalPresentationStyle = .fullScreen
            UIApplication.topViewController()?.present(navigationController, animated: true)
        }
        
        
    }
    
    //MARK: Added for crash
    @IBAction func crashButtonTapped(_ sender: AnyObject) {
        let numbers = [0]
        let _ = numbers[1]
    }
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.isHidden = false
        reloadProfile()
        if Globals.isloggedIn == true{
            print(Globals.isloggedIn)
            let lastIndex = array.count - 1
            array[lastIndex] = "Logout"
        }else{
            let lastIndex = array.count - 1
            array[lastIndex] = "Sign In"
            print(Globals.isloggedIn)
        }
        //        if Globals.isloggedIn == false{
        //            if let index = array.firstIndex(of: "Subscribe Plans") {
        //
        //                array[index] = "Subscribe Now"
        //            }
        //        }
        //        if Globals.isloggedIn == true{
        //            if Globals.isSubscribe == false{
        //                if let index = array.firstIndex(of: "Subscribe Plans") {
        //
        //                    array[index] = "Subscribe Now"
        //                }
        //            }else{
        //                if let index = array.firstIndex(of: "Subscribe Plans") {
        //
        //                    array[index] = "Subscribe Plans"
        //                }
        //            }
        //
        //        }
        
        
        
//        if Globals.isSubscribe == false{
//            if let index = array.firstIndex(of: "Subscribe Plans") {
//                array[index] = "Subscribe Now"
//            }
//        }
//        else{
//            
//            if let index = array.firstIndex(of: "Subscribe Plans") {
//                array[index] = "Subscribe Plans"
//            }
//            
//        }
        
//        DispatchQueue.global(qos: .background).async { [self] in
//            if let userId = Globals.loggedInUser?.id {
//                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { [self] response in
//                    print("response data:---", response ?? [ModelTransactionHistory]())
//                    if Globals.isloggedIn == false{
//                        if let index = array.firstIndex(of: "Subscribe Plans") {
//                            array[index] = "Subscribe Now"
//                        }
//                    }
//                    else{
//                        
//                        if let index = array.firstIndex(of: "Subscribe Plans") {
//                            array[index] = "Subscribe Plans"
//                        }
//                        
//                    }
//                    
//                    
//                    
//                    if let res = response {
//                        if res.count > 0 {
//                            if let item = res[0] as? ModelTransactionHistory {
//                                self.currentPackage = item
//                                if self.currentPackage != nil{
//                                    print("Current Package",currentPackage)
//                                    if let index = array.firstIndex(of: "Subscribe Plans") {
//                                        array[index] = "Subscribe Plans"
//                                    }
//                                }else{
//                                    print("Current Package",currentPackage)
//                                    if let index = array.firstIndex(of: "Subscribe Plans") {
//                                        array[index] = "Subscribe Now"
//                                    }
//                                }
//                            }
//                        }else{
//                            print("ResCount is null ",res.count)
//                            if let index = array.firstIndex(of: "Subscribe Plans") {
//                                array[index] = "Subscribe Now"
//                            }
//                        }
//                    }
//                })
//            }else{
//                if let index = array.firstIndex(of: "Subscribe Plans") {
//                    array[index] = "Subscribe Now"
//                }
//            }
//        }
        
//        DispatchQueue.global(qos: .background).async { [self] in
//            if let userId = Globals.loggedInUser?.id {
////                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { [self] response in
////                    print("response data:---", response ?? [ModelTransactionHistory]())
//                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { [self] response in
//                    if let res = response {
//                        self.transactionList = res
//                        if Globals.isloggedIn == false{
//                            if transactionList.count != 0{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Plans"
//                                }
//                            }
//                            
//                            else{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Now"
//                                }
//                            }
//                        }
//                        else{
//                            if transactionList.count != 0{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Plans"
//                                }
//                            }
//                            
//                            else{
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Now"
//                                }
//                            }
//                        }
//                        
//                        
//                        
//                        if let res = response {
//                            if res.count > 0 {
//                                if let item = res[0] as? ModelTransactionHistory {
//                                    self.currentPackage = item
//                                    if self.currentPackage != nil{
//                                        print("Current Package",currentPackage)
//                                        if let index = array.firstIndex(of: "Subscribe Plans") {
//                                            array[index] = "Subscribe Plans"
//                                        }
//                                    }else{
//                                        print("Current Package",currentPackage)
//                                        if let index = array.firstIndex(of: "Subscribe Plans") {
//                                            array[index] = "Subscribe Now"
//                                        }
//                                    }
//                                }
//                            }else{
//                                print("ResCount is null ",res.count)
//                                if let index = array.firstIndex(of: "Subscribe Plans") {
//                                    array[index] = "Subscribe Now"
//                                }
//                            }
//                        }
//                    }
////                    if Globals.isloggedIn == false{
////                        if transactionList.count != 0{
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Plans"
////                            }
////                        }
////
////                        else{
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Now"
////                            }
////                        }
////                    }
////                    else{
////                        if transactionList.count != 0{
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Plans"
////                            }
////                        }
////
////                        else{
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Now"
////                            }
////                        }
////                    }
////
////
////
////                    if let res = response {
////                        if res.count > 0 {
////                            if let item = res[0] as? ModelTransactionHistory {
////                                self.currentPackage = item
////                                if self.currentPackage != nil{
////                                    print("Current Package",currentPackage)
////                                    if let index = array.firstIndex(of: "Subscribe Plans") {
////                                        array[index] = "Subscribe Plans"
////                                    }
////                                }else{
////                                    print("Current Package",currentPackage)
////                                    if let index = array.firstIndex(of: "Subscribe Plans") {
////                                        array[index] = "Subscribe Now"
////                                    }
////                                }
////                            }
////                        }else{
////                            print("ResCount is null ",res.count)
////                            if let index = array.firstIndex(of: "Subscribe Plans") {
////                                array[index] = "Subscribe Now"
////                            }
////                        }
////                    }
//                })
//            }
//            else{
//                if let index = array.firstIndex(of: "Subscribe Plans") {
//                    array[index] = "Subscribe Now"
//                }
//            }
//        }
        
        
        
        
        
        
    }
    
    func fetchTransactionDetails(){
        DispatchQueue.global(qos: .background).async { [self] in
            if let userId = Globals.loggedInUser?.id {
//                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { [self] response in
//                    print("response data:---", response ?? [ModelTransactionHistory]())
                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { [self] response in
                    if let res = response {
                        self.transactionList = res
                        if Globals.isloggedIn == false{
                            if transactionList.count != 0{
                                if let index = array.firstIndex(of: "Subscription") {
                                    array[index] = "Subscription"
                                }
                            }
                            
                            else{
                                if let index = array.firstIndex(of: "Subscription") {
                                    array[index] = "Subscription"
                                }
                            }
                        }
                        else{
                            if transactionList.count != 0{
                                if let index = array.firstIndex(of: "Subscription") {
                                    array[index] = "Subscription"
                                }
                            }
                            
                            else{
                                if let index = array.firstIndex(of: "Subscription") {
                                    array[index] = "Subscription"
                                }
                            }
                        }
                        
                        
                        
                        if let res = response {
                            if res.count > 0 {
                                if let item = res[0] as? ModelTransactionHistory {
                                    self.currentPackage = item
                                    if self.currentPackage != nil{
                                        print("Current Package",currentPackage)
                                        if let index = array.firstIndex(of: "Subscription") {
                                            array[index] = "Subscription"
                                        }
                                    }else{
                                        print("Current Package",currentPackage)
                                        if let index = array.firstIndex(of: "Subscription") {
                                            array[index] = "Subscription"
                                        }
                                    }
                                }
                            }else{
                                print("ResCount is null ",res.count)
                                if let index = array.firstIndex(of: "Subscription") {
                                    array[index] = "Subscription"
                                }
                            }
                        }
                    }
//                    if Globals.isloggedIn == false{
//                        if transactionList.count != 0{
//                            if let index = array.firstIndex(of: "Subscribe Plans") {
//                                array[index] = "Subscribe Plans"
//                            }
//                        }
//
//                        else{
//                            if let index = array.firstIndex(of: "Subscribe Plans") {
//                                array[index] = "Subscribe Now"
//                            }
//                        }
//                    }
//                    else{
//                        if transactionList.count != 0{
//                            if let index = array.firstIndex(of: "Subscribe Plans") {
//                                array[index] = "Subscribe Plans"
//                            }
//                        }
//
//                        else{
//                            if let index = array.firstIndex(of: "Subscribe Plans") {
//                                array[index] = "Subscribe Now"
//                            }
//                        }
//                    }
//
//
//
//                    if let res = response {
//                        if res.count > 0 {
//                            if let item = res[0] as? ModelTransactionHistory {
//                                self.currentPackage = item
//                                if self.currentPackage != nil{
//                                    print("Current Package",currentPackage)
//                                    if let index = array.firstIndex(of: "Subscribe Plans") {
//                                        array[index] = "Subscribe Plans"
//                                    }
//                                }else{
//                                    print("Current Package",currentPackage)
//                                    if let index = array.firstIndex(of: "Subscribe Plans") {
//                                        array[index] = "Subscribe Now"
//                                    }
//                                }
//                            }
//                        }else{
//                            print("ResCount is null ",res.count)
//                            if let index = array.firstIndex(of: "Subscribe Plans") {
//                                array[index] = "Subscribe Now"
//                            }
//                        }
//                    }
                })
            }
            else{
                if let index = array.firstIndex(of: "Subscription") {
                    array[index] = "Subscription"
                }
            }
        }
    }
    
    
    @IBAction func testButtonAction(_ sender: Any) {
        
        let vc = UIStoryboard(name: "Settings", bundle: nil).instantiateViewController(withIdentifier: "SettingsViewController") as! SettingsViewController
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func editProfile(_ sender: Any) {
        //        let vc = UIStoryboard(name: "Settings", bundle: nil).instantiateViewController(withIdentifier: "EditProfileViewController") as! EditProfileViewController
        
        
        if Globals.isloggedIn == true{
            let story = UIStoryboard(name: "Settings", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "EditProfileViewController")
//            let screen = story.instantiateViewController(withIdentifier: "SettingsViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }else{
            let story = UIStoryboard(name: "Login", bundle: nil)
            let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
            let navigationController = UINavigationController(rootViewController: vc)
            navigationController.modalPresentationStyle = .fullScreen
            UIApplication.topViewController()?.present(navigationController, animated: true)
        }
    }
    
    @IBAction func backBtn(_ sender: Any) {
        (self.tabBarController as? CustomTabBarController)!.selectHome()
        
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return array.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = listTableView.dequeueReusableCell(withIdentifier: "NewProfileVCTableViewCell", for: indexPath) as! NewProfileVCTableViewCell
        cell.notificationLabel.text = array[indexPath.row]
        
        
        
        
        //        if Globals.isloggedIn == false{
        //            if array[indexPath.row] == "Parental Controls"{
        //                cell.isUserInteractionEnabled = false
        //                cell.notificationLabel.textColor = .lightGray
        //
        //            cell.textLabel?.isEnabled = false
        //            } else if array[indexPath.row] == "WatchList"{
        //                cell.isUserInteractionEnabled = false
        //                cell.notificationLabel.textColor = .lightGray
        //
        //                cell.textLabel?.isEnabled = false
        //            } else if array[indexPath.row] == "Support" {
        //                cell.isUserInteractionEnabled = false
        //                cell.notificationLabel.textColor = .lightGray
        //
        //                cell.textLabel?.isEnabled = false
        //            }
        //            else {
        //                cell.isUserInteractionEnabled = true
        //                cell.textLabel?.isEnabled = true
        //            }
        //        }
        //        else if Globals.isloggedIn == true{
        //            if Globals.isSubscribe == false{
        //                if array[indexPath.row] == "Parental Controls"{
        //                    cell.isUserInteractionEnabled = false
        //                    cell.notificationLabel.textColor = .lightGray
        //
        //                    cell.textLabel?.isEnabled = false
        //                }
        //                else {
        //                    cell.isUserInteractionEnabled = true
        //                    cell.textLabel?.isEnabled = true
        //                }
        //            }
        //        }
        //        else{
        //            cell.isUserInteractionEnabled = true
        //            cell.textLabel?.isEnabled = true
        //        }
        
        
        
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        //        let vc = UIStoryboard(name: "Login", bundle: nil).instantiateViewController(withIdentifier: "TermsOfUseViewController") as! TermsOfUseViewController
        //
        //        navigationController?.pushViewController(vc, animated: true)
        
        
        
        if array[indexPath.row] == "Notification"
        {
            
            
            if Globals.isloggedIn == false{
                let story = UIStoryboard(name: "Login", bundle: nil)
                let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                let navigationController = UINavigationController(rootViewController: vc)
                navigationController.modalPresentationStyle = .fullScreen
                UIApplication.topViewController()?.present(navigationController, animated: true)
            }else{
                let story = UIStoryboard(name: "SideMenu", bundle: nil)
                let screen = story.instantiateViewController(withIdentifier: "NotificationController")
                self.navigationController?.pushViewController(screen, animated: true)
            }
        }
        else if array[indexPath.row] == "Subscription"
        {
            let _ = Utils.checkUserSubscribeVaildityPush(viewController: self)
        }
        
        
        else if array[indexPath.row] == "Parental Controls"
        {
            if Globals.isloggedIn == false{
                let story = UIStoryboard(name: "Login", bundle: nil)
                let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                let navigationController = UINavigationController(rootViewController: vc)
                navigationController.modalPresentationStyle = .fullScreen
                UIApplication.topViewController()?.present(navigationController, animated: true)
            }else{
                if Globals.isSubscribe == true{
                    if Globals.loggedInUser?.is_parental == 1{
                        let story = UIStoryboard(name: "Settings", bundle: nil)
                        let screen = story.instantiateViewController(withIdentifier: "ParentalLockNewViewController")
                        self.navigationController?.pushViewController(screen, animated: true)
                    }
                    else{
                        let story = UIStoryboard(name: "Settings", bundle: nil)
                        let screen = story.instantiateViewController(withIdentifier: "ParentalLockViewController")
                        self.navigationController?.pushViewController(screen, animated: true)
                    }
                }
                else{
                    let story = UIStoryboard(name: "Login", bundle: nil)
                    let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController")
                    self.navigationController?.pushViewController(screen, animated: true)
                }

            }
        }
        else if array[indexPath.row] == "WatchList"
        {
            if Globals.isloggedIn == false{
                let story = UIStoryboard(name: "Login", bundle: nil)
                let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                let navigationController = UINavigationController(rootViewController: vc)
                navigationController.modalPresentationStyle = .fullScreen
                UIApplication.topViewController()?.present(navigationController, animated: true)
            }else{
                let story = UIStoryboard(name: "Home", bundle: nil)
                let screen = story.instantiateViewController(withIdentifier: "WatchListViewController") as! WatchListViewController
                screen.isfromProfile = true
                self.navigationController?.pushViewController(screen, animated: true)
            }
        }
        else if array[indexPath.row] == "Terms & Conditions"
        {
            let story = UIStoryboard(name: "Login", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "TermsOfUseViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
        else if array[indexPath.row] == "Support"
        {
            if Globals.isloggedIn == false{
                let story = UIStoryboard(name: "Login", bundle: nil)
                let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                let navigationController = UINavigationController(rootViewController: vc)
                navigationController.modalPresentationStyle = .fullScreen
                UIApplication.topViewController()?.present(navigationController, animated: true)
            }else{
                let story = UIStoryboard(name: "SideMenu", bundle: nil)
                let screen = story.instantiateViewController(withIdentifier: "ContactUssViewController")
                self.navigationController?.pushViewController(screen, animated: true)
            }
        }
        else if array[indexPath.row] == "Privacy Policy"
        {
            let story = UIStoryboard(name: "Login", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "PrivacyPolicyViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
//        else if array[indexPath.row] == "Share App"
//        {
//            //            let fileURL = URL(string: "https://itunes.apple.com/app/idXXXXXXXXX")
//            //            let objectsToShare = [fileURL]
//            //            let activityVC = UIActivityViewController(activityItems: objectsToShare as [Any], applicationActivities: nil)
//            //            self.present(activityVC, animated: true, completion: nil)
//            Utils.showMessagePop(message: "This functionality is not working now", type: 1)
//        }
        else if array[indexPath.row] == "Share App" {
            if let fileURL = URL(string: "https://apps.apple.com/in/app/mastii/id6502628755") {
                let objectsToShare: [Any] = [fileURL]
                let activityVC = UIActivityViewController(activityItems: objectsToShare, applicationActivities: nil)
                
                // Exclude unnecessary activities if required
                activityVC.excludedActivityTypes = [
                    .addToReadingList,
                    .assignToContact
                ]
                
                // For iPad support (mandatory)
                if let popoverController = activityVC.popoverPresentationController {
                    popoverController.sourceView = self.view
                    popoverController.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
                    popoverController.permittedArrowDirections = []
                }
                
                // Present the share sheet
                self.present(activityVC, animated: true, completion: nil)
            } else {
                Utils.showMessagePop(message: "Invalid App URL", type: 1)
            }
        }
        
        else if array[indexPath.row] == "FAQ's"
        {
            let story = UIStoryboard(name: "SideMenu", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "ContactUsViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
        

        else if array[indexPath.row] == "Logout"
        {
            let story = UIStoryboard(name: "Login", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "LogoutViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
        else if array[indexPath.row] == "Sign In"
        {
            let story = UIStoryboard(name: "Login", bundle: nil)
            let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
            let navigationController = UINavigationController(rootViewController: vc)
            navigationController.modalPresentationStyle = .fullScreen
            UIApplication.topViewController()?.present(navigationController, animated: true)
            
        }
    }
    
    
    @objc func reloadProfile() {
        DispatchQueue.main.async {
            print("Globals.loggedInUser",Globals.loggedInUser)
            if let userData = Globals.loggedInUser
            {
                let name = userData.first_name + userData.last_name
                
                self.nameLabel.text = name.count > 0  ? userData.first_name + " " + userData.last_name : " "
                
                if userData.email.isEmpty{
                    self.mailId.text = userData.contact_no
                }
                else{
                    self.mailId.text = userData.email.count > 0 ? userData.email : " LOGIN "
                }
                
                if userData.contact_no.count > 0 {
                    let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
                    
                }
                else {
                    
                }
            }
        }
        
    }
}







