//
//  NoNetworkMessagePopUpViewController.swift
//  altb
//
//  Created by multitv on 06/06/23.
//

import UIKit

@objc public protocol NoNetworkMessagePopUpViewControllerDelegate: AnyObject {
    func refreshCurrentPage()
    @objc optional func pageChangeOption()
}
class NoNetworkMessagePopUpViewController: UIViewController {
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var cancelButton: RoundedButton!
    @IBOutlet weak var headerLogo: UIImageView!
    @IBOutlet weak var downLodsButton: UIButton!
    @IBOutlet weak var retryButton: UIButton!
    @IBOutlet weak var smsLabel: UILabel!
    var DownloadViewController : UIViewController?
    
    var viewController: UIViewController?
    weak var delegate: NoNetworkMessagePopUpViewControllerDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mainView.layer.backgroundColor = UIColor.clear.cgColor
        downLodsButton.layer.borderColor = UIColor.white.cgColor
        downLodsButton.layer.borderWidth = 0.5
        downLodsButton.layer.cornerRadius = 5
        retryButton.layer.cornerRadius = 5
        getDownloads()
        //var tabbar = CustomTabBarController()
        
       // tabbar.selectedIndex = 3
        
        
        //if tabbar == nil {
       //     tabbar = DownloadViewController?.tabBarController as! CustomTabBarController
       // }

    }
    
    func getDownloads(){
            
            CoreDataHandler().fetchDownloadedUrl("DownloadContentModel") { [weak self] data in
                guard let self = self else { return }
                
                print("Fetched Data: \(data)")
                 let DownloadData = data
                if DownloadData.isEmpty{
                    downLodsButton.isHidden = true
                }
                else {
                    downLodsButton.isHidden = false
                }
                
            }
        }
    
    @IBAction func downLoadsButton(_ sender: UIButton) {
     //.   self.dismiss(animated: true) {
            
//        self.dismiss(animated: true) {
            //self.delegate?.pageChangeOption?()
//            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "DownloadpageChangeOption"), object: nil, userInfo:nil)
//        }
        if Globals.noNetworkPopUpBool == true{
            Globals.noNetworkPopUpBool = false
            self.dismiss(animated: true)
            return
        }
        
//        Globals.noNetworkPopUpBool = true
//        self.dismiss(animated: true) {
//            let story = UIStoryboard(name: "Home", bundle: nil)
//            let vc = story.instantiateViewController(withIdentifier: "DownloadCarbonkitViewController")
//            self.viewController?.navigationController?.pushViewController(vc, animated: true)
//            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0){
//                Globals.noNetworkPopUpBool = false
//            }
//        }
        self.dismiss(animated: true) {
            //self.delegate?.pageChangeOption?()
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "DownloadpageChangeOption"), object: nil, userInfo:nil)
        }

    }
    
    @IBAction func retryButton(_ sender: UIButton) {
        self.delegate?.refreshCurrentPage()
             self.dismiss(animated: true)
    }
    
    @IBAction func cancelButton(_ sender: UIButton) {
       //
        UIControl().sendAction(#selector(URLSessionTask.suspend), to: UIApplication.shared, for: nil)
               //Comment if you want to minimise app
               Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { (timer) in
                   exit(0)
               }
    }
}
