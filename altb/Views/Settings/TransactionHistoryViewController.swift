//
//  TransactionHistoryViewController.swift
//  altb
//
//  Created by Rajeev Sharma on 03/10/22.
//

import UIKit

class TransactionHistoryViewController: UIViewController {
    @IBOutlet weak var tableView: UITableView!

    var expiredPack = ""
    
    @IBOutlet weak var tableViewTopConst: NSLayoutConstraint!
    @IBOutlet weak var subscribeButtonHeight: NSLayoutConstraint!
    @IBOutlet weak var subscribeNowBtn: UIButton!
    
    var transactionList = [ModelTransactionHistory]()

    var isPlanActive : Bool?
    var onePlenIsActive = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        print(expiredPack)
        self.navigationController?.navigationBar.isHidden = false
        subscribeNowBtn.layer.cornerRadius = 10
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "TRANSACTION HISTORY")
       
        tableView.register(UINib(nibName: "TransactionHistoryTableViewCell", bundle: nil), forCellReuseIdentifier: "TransactionHistoryTableViewCell")
                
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
            if let userId = Globals.loggedInUser?.id {
                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { response in
                    if let res = response {
                        self.transactionList = res
                        
                        DispatchQueue.main.async {
                            self.tableView.reloadData()
                        }
                    }
                })
            }
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        print(expiredPack)
        self.navigationController?.navigationBar.isHidden = false
    }
    
    
    @IBAction func subscribeNowAction(_ sender: Any) {
        let story = UIStoryboard(name: "Login", bundle: nil)
        let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController")
        self.navigationController?.pushViewController(screen, animated: true)
    }
    
}

extension TransactionHistoryViewController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return (transactionList.count == 0) ? 1 :  transactionList.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if transactionList.count > 0 {
            
            if let cell = tableView.dequeueReusableCell(withIdentifier: "TransactionHistoryTableViewCell", for: indexPath) as? TransactionHistoryTableViewCell {
                
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.textProperties.alignment = .natural
                    config.textProperties.color = .white
                    config.textProperties.font = UIFont.systemFont(ofSize: 16)
                } else {
                    // Fallback on earlier versions
                }
                 
                if let item = transactionList[indexPath.section] as? ModelTransactionHistory {
                    cell.invoiceURL = item.invoice_link
                    cell.packageName.text = item.package_title
                    cell.packageCost.text = "\(item.currency)" + " " + "\(item.amount)"
                    cell.packageOrderId.text = "Order ID : " + item.order_id
                    cell.packageExpDate.text = item.exp_date
                    
                   // cell.packageStatue.text = (item.payment_status == "1") ? "Active" : "Expired"
                    self.expiredPack = item.status
                    if item.status == "2" {
                        cell.packageStatue.text = "Active"
                        subscribeNowBtn.isHidden = true
                        subscribeButtonHeight.constant = 0
                        isPlanActive = true
                    }else if item.status == "3" {
                        if isPlanActive == true{
                            cell.packageStatue.text = "Cancelled"
                            subscribeButtonHeight.constant = 0
                            subscribeNowBtn.isHidden = true
                        }else{
                            isPlanActive = false
                            cell.packageStatue.text = "Cancelled"
                            subscribeButtonHeight.constant = 45
                            subscribeNowBtn.isHidden = false
                        }
                    }else if item.status == "7" {
                        if isPlanActive == true{
                            cell.packageStatue.text = "Expired"
                            subscribeButtonHeight.constant = 0
                            subscribeNowBtn.isHidden = true
                        }else{
                            isPlanActive = false
                            cell.packageStatue.text = "Expired"
                            subscribeButtonHeight.constant = 45
                            subscribeNowBtn.isHidden = false
                        }
                    }else{
                        cell.packageStatue.text = ""
                        isPlanActive = false
                        subscribeButtonHeight.constant = 45
                        subscribeNowBtn.isHidden = false
                    }
                    
//                    if item.payment_status == "1"{
//                        onePlenIsActive = "1"
//                        subscribeNowBtn.isHidden = true
//                        subscribeButtonHeight.constant = 0
//                    }
//                    else{
//                        if onePlenIsActive == "1"{
//                            subscribeButtonHeight.constant = 0
//                            subscribeNowBtn.isHidden = true
//                        }else{
//                            subscribeButtonHeight.constant = 45
//                            subscribeNowBtn.isHidden = false
//                        }
//                    }
                    
                    cell.packageStatueBg.backgroundColor = (item.status == "2") ? UIColor(hex: 0x0A9800) : UIColor.red
                }
                return cell
            }
            else {
                let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
                cell.backgroundColor = UIColor.clear
                cell.textLabel?.font = UIFont(name: "GothamHTF-Medium", size: 15)!
                cell.textLabel?.text = "No Transactions"
                cell.textLabel?.textAlignment = NSTextAlignment.center
                cell.textLabel?.textColor = UIColor.white
                
                return cell
            }
        }
        else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.backgroundColor = UIColor.clear
            cell.textLabel?.font = UIFont(name: "GothamHTF-Medium", size: 15)!
            cell.textLabel?.text = "No Transactions"
            cell.textLabel?.textAlignment = NSTextAlignment.center
            cell.textLabel?.textColor = UIColor.white
            return cell
        }
    }
    
    
}
