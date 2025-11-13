//
//  SubscriptionController.swift
//  DemoIOS
//
//  Created by Rajeev Sharma on 28/09/22.
//

import UIKit

class SubscriptionController: UIViewController {
    @IBOutlet weak var lblCurrentPlan: UILabel!
    @IBOutlet weak var lblStartDate: UILabel!
    @IBOutlet weak var lblExpiryDate: UILabel!
    @IBOutlet weak var lblAccount: UILabel!
    @IBOutlet weak var lblOrderId: UILabel!
    @IBOutlet weak var lblTotal: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        
		self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
		self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
		self.navigationItem.titleView = Utils.navigationTitle(title: "Subscription")
        
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            //vc.modalPresentationStyle = .fullScreen
            vc.viewController = self
                self.present(vc, animated: true)
            return
        }
        
        DispatchQueue.global(qos: .background).async {
            HTTPRequests.getSubscribedPackage { response in
                if let res = response {
                    
					if !res.packages_list.isEmpty {
						DispatchQueue.main.async {
							self.lblCurrentPlan.text = res.packages_list[0].title
							self.lblStartDate.text = res.packages_list[0].start_date
							self.lblExpiryDate.text = res.packages_list[0].end_date
							if Globals.loggedInUser?.login_type == "phone"
							{
                                let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
							
                                self.lblAccount.text = userName
							}
							else {
								self.lblAccount.text = Globals.loggedInUser?.email
							}
							self.lblOrderId.text = res.packages_list[0].order_id
							self.lblTotal.text = res.packages_list[0].currency + " " + res.packages_list[0].price
						}
					}
                }
            }
        }
        
        Utils.appsFlyerLogging(name: "SubscriptionPage", values: Utils.appsFlyerPageLogging(title: "pack-list"))

        // API for get Subcription Packages
        /*DispatchQueue.global(qos: .background).async {
            
            // Background Thread
            HTTPRequests.getSubscriptionInfo { response in
                if let res = response {
                    
                    DispatchQueue.main.async {
                        self.tableView.reloadData()
                    }
                }
            }
        }*/
     

        
            
    }
    

}
