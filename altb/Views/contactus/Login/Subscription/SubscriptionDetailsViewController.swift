//
//  SubscriptionDetailsViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 14/11/22.
//

import UIKit

class SubscriptionDetailsViewController: UIViewController {

    @IBOutlet weak var transactionMessageLabel: UILabel!
    @IBOutlet weak var totalAmountLabel: UILabel!
    @IBOutlet weak var orderIdLabel: UILabel!
    @IBOutlet weak var accountNameLabel: UILabel!
    @IBOutlet weak var expiryDateLabel: UILabel!
    @IBOutlet weak var startDateLabel: UILabel!
    @IBOutlet weak var currentPlanLabel: UILabel!
    
    var subscriptionDetails: ModelActivePackage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        totalAmountLabel.text = (subscriptionDetails?.packages_list[0].currency ?? "") + " " + (subscriptionDetails?.packages_list[0].price ?? "")
        orderIdLabel.text = subscriptionDetails?.packages_list[0].order_id
        startDateLabel.text = convertDateFormat(inputDate: subscriptionDetails?.packages_list[0].subscription_start ?? "")
        expiryDateLabel.text = convertDateFormat(inputDate: subscriptionDetails?.packages_list[0].subscription_end ?? "")
        currentPlanLabel.text = subscriptionDetails?.packages_list[0].title
        if Globals.loggedInUser?.login_type == "phone"
        {
            let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
        
            self.accountNameLabel.text = userName
        }
        else {
            self.accountNameLabel.text = Globals.loggedInUser?.email
        }
    }
    
    @IBAction func startWatchinhButtonAction(_ sender: Any) {
        SceneDelegate.getSceneDelegate().showDashboard()
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        SceneDelegate.getSceneDelegate().showDashboard()
    }
    
    func convertDateFormat(inputDate: String) -> String {
        print("Date: ", inputDate)
         let olDateFormatter = DateFormatter()
         olDateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

         let oldDate = olDateFormatter.date(from: inputDate)

         let convertDateFormatter = DateFormatter()
         convertDateFormatter.dateFormat = "yyyy-MM-dd"

         return convertDateFormatter.string(from: oldDate!)
    }
    
}
