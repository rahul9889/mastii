//
//  BillingDetailViewController.swift
//  altb
//
//  Created by Rajeev Sharma on 03/10/22.
//

import UIKit

class BillingDetailViewController: UIViewController {
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var heightConstraint : NSLayoutConstraint!

    var billingList = NSMutableArray()
    
    var isNextBillDetail : Bool?


    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        if self.isNextBillDetail == true {
            self.navigationItem.titleView = Utils.navigationTitle(title: "NEXT BILLING DETAILS")
        }
        else {
            self.navigationItem.titleView = Utils.navigationTitle(title: "Transaction Details")
        }
       
        tableView.layer.cornerRadius = 10
        tableView.layer.masksToBounds = true
        
        tableView.register(UINib(nibName: "BillingTableViewCell", bundle: nil), forCellReuseIdentifier: "BillingTableViewCell")
        tableView.tableFooterView = UIView()

        DispatchQueue.global(qos: .background).async {
            HTTPRequests.getSubscribedPackage { response in
                if let res = response {
                    
                    DispatchQueue.main.async {
                        if self.isNextBillDetail == true {
                            let temp = BillingItem()
                            temp.title = "Plan :"
                            temp.detail = res.packages_list[0].title
                            self.billingList.add(temp)
                            
                            let temp1 = BillingItem()
                            temp1.title = "Account :"
                            if Globals.loggedInUser?.login_type == "phone"
                            {
                                let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
                                temp1.detail = userName
                                
                            }
                            else {
                                temp1.detail = Globals.loggedInUser?.email
                            }
                            self.billingList.add(temp1)
                            
                            let temp2 = BillingItem()
                            temp2.title = "Next Charge Date :"
                            temp2.detail = res.packages_list[0].subscription_end
                            self.billingList.add(temp2)
                            
                            let temp3 = BillingItem()
                            temp3.title = "Chargeable Amount :"
                            temp3.detail = res.packages_list[0].currency + " " + res.packages_list[0].price
                            self.billingList.add(temp3)
                            
                            self.heightConstraint.constant = CGFloat(self.billingList.count * 55)
                            self.tableView.reloadData()
                        }
                        else {
                            let temp = BillingItem()
                            temp.title = "Plan :"
                            temp.detail = res.packages_list[0].title
                            self.billingList.add(temp)
                            
                            let temp1 = BillingItem()
                            temp1.title = "Account :"
                            if Globals.loggedInUser?.login_type == "phone"
                            {
                                let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
                                temp1.detail = userName
                            }
                            else {
                                temp1.detail = Globals.loggedInUser?.email
                            }
                            self.billingList.add(temp1)
                            
                            let temp2 = BillingItem()
                            temp2.title = "Order Id :"
                            temp2.detail = res.packages_list[0].order_id
                            self.billingList.add(temp2)
                            
                            let temp3 = BillingItem()
                            temp3.title = "Transaction Id :"
                            temp3.detail = res.packages_list[0].order_id
                            self.billingList.add(temp3)
                            
                            let temp4 = BillingItem()
                            temp4.title = "Item Id :"
                            temp4.detail = res.packages_list[0].package_id
                            self.billingList.add(temp4)
                            
                            let temp5 = BillingItem()
                            temp5.title = "Start Date :"
                            temp5.detail = res.packages_list[0].subscription_start
                            self.billingList.add(temp5)
                            
                            let temp6 = BillingItem()
                            temp6.title = "End Date :"
                            temp6.detail = res.packages_list[0].subscription_end
                            self.billingList.add(temp6)
                            
                            let temp7 = BillingItem()
                            temp7.title = "Chargeable Amount :"
                            temp7.detail = res.packages_list[0].currency + " " + res.packages_list[0].price
                            self.billingList.add(temp7)
                            
                            self.heightConstraint.constant = CGFloat(self.billingList.count * 55)

                            self.tableView.reloadData()
                        }
                    }
                }
            }
        }
    }
}

extension BillingDetailViewController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return billingList.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 55
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if let item = billingList[indexPath.row] as? BillingItem {
            if let cell = tableView.dequeueReusableCell(withIdentifier: "BillingTableViewCell", for: indexPath) as? BillingTableViewCell {
                
                if (indexPath.row == 0)
                {
                    cell.viewLine.isHidden = true
                }
                cell.labelTitle.text = item.title
                cell.labelDetail.text = item.detail
                
                return cell
            }
            else {
                let cell = UITableViewCell(style: .default, reuseIdentifier: "BillingTableViewCell")
               
                return cell
            }
        }
        else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: "BillingTableViewCell")
            return cell
        }
    }
    
    
}
