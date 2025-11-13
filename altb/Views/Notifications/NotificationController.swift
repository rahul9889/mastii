//
//  NotificationController.swift
//  DemoIOS
//
//  Created by Rajeev Sharma on 28/09/22.
//

import UIKit

class NotificationController: UIViewController {
    
    @IBOutlet weak var tblNotification: UITableView!
    @IBOutlet weak var sideMenuBtn: UIBarButtonItem!
    @IBOutlet weak var noContentLabel: UILabel!

    var notificationList = NSMutableArray()
    
    private var sharedContainer : UserDefaults?

    
    override func viewDidLoad() {
        super.viewDidLoad()
		
		self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
		self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
		self.navigationItem.titleView = Utils.navigationTitle(title: "Notifications")

        NotificationCenter.default.addObserver(self, selector: #selector(refreshTableView(_:)), name: NSNotification.Name(rawValue: "NewWebNotification"), object: nil)

        tblNotification.register(UINib(nibName: "NotificationTableCell", bundle: nil), forCellReuseIdentifier: "NotificationTableCell")
        
        self.sharedContainer = UserDefaults(suiteName: Constants.auth.kAppGroupName)
        self.removeOutDatedNotifications()

        self.fetchDataFromSharedContainer()


    }
    
    @objc func refreshTableView(_ notification: NSNotification) {
        self.removeOutDatedNotifications()

        DispatchQueue.main.async {
            self.fetchDataFromSharedContainer()
            self.tblNotification.reloadData()
        }
    }
    
    fileprivate func fetchDataFromSharedContainer()
    {
        notificationList.removeAllObjects()
        
        if let sharedContainer = self.sharedContainer
        {
            let dataArray = sharedContainer.object(forKey: "NotificationArray") as? [[String:Any]]
            if dataArray != nil {
                for aps in dataArray! {
                    let temp = NotificationData()
                    if let dateTime = aps["createdDateTime"] as? String {
                        temp.createdDateTime = dateTime
                    }
                    if let expandableDetails = aps["expandableDetails"] as? [String:Any]{
                        print(expandableDetails)
                        
                        if let imageURL = expandableDetails["image"] as? String {
                            temp.imageURL = imageURL
                            temp.isImageAvailable = imageURL.isEmpty ? true : false
                        }
                    }
                    if let customDataArray = aps["customData"] as? [[String:Any]] {
                        _ = customDataArray.filter { data in
                            
                            _ = data.filter { customData in
                                if let aString = customData.value as? String {
                                    
                                    let newString = aString.replacingOccurrences(of: "value: ", with: "")
                                    let data = newString.data(using: .utf8)!
                                    do {
                                        if let json = try JSONSerialization.jsonObject(with: data, options : .allowFragments) as? [String:Any]
                                        {
                                           print(json)
                                            if json["type"] as! String == "content"
                                            {
                                                temp.otherInfo = json["id"] as? String
                                            }
                                            
                                        } else {
                                            print("bad json")
                                        }
                                    } catch let error as NSError {
                                        print(error)
                                    }
                                }
                                return false
                            }
                            
                            return false
                        }
                    }
                    if let aps = aps["aps"] as? [String:Any]{
                        if let alert = aps["alert"] as? [String:Any] {
                            let title = alert["title"] as? String
                            let body = alert["body"] as? String
                            temp.hidden = true
                            temp.title = title
                            temp.detail = body
                            notificationList.add(temp)
                        }
                    }
                }
            }
            
        }
        
        if notificationList.count > 0 {
            notificationList =  NSMutableArray(array: notificationList.reverseObjectEnumerator().allObjects).mutableCopy() as! NSMutableArray

            self.noContentLabel.isHidden = true
            self.tblNotification.isHidden = false
        }
        else {
            self.noContentLabel.isHidden = false
            self.tblNotification.isHidden = true
        }
        
        self.tblNotification.reloadData()

    }
    
    fileprivate func removeOutDatedNotifications()
    {
        let dataArray = self.sharedContainer?.object(forKey: "NotificationArray") as? [[String:Any]]
        if dataArray != nil
        {
            
            let vod = dataArray?.filter { item in
                let currentTime = Date().timeIntervalSince1970 * 1000;
                let epochDate = TimeInterval(item["createdDateTime"] as! Substring)!
                if (currentTime - epochDate > 7*24*60*60*1000) {
                    return false
                }
                else {
                    return true
                }
            }
            self.sharedContainer?.set(vod, forKey: "NotificationArray")
            self.sharedContainer?.synchronize()
        }
    }
    
}

extension NotificationController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return notificationList.count > 0 ? notificationList.count : 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        
        if notificationList.count > 0 {
            if let cell = tableView.dequeueReusableCell(withIdentifier: "NotificationTableCell", for: indexPath) as? NotificationTableCell {
                
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.textProperties.alignment = .natural
                    config.textProperties.color = .white
                    config.textProperties.font = UIFont(name: "GothamHTF-Medium", size: 15)!
                } else {
                    // Fallback on earlier versions
                }
                let item = notificationList[indexPath.section] as? NotificationData
                cell.labelTitle.text = item?.title
                cell.labelDetail.text = item?.detail
                cell.detailView.isHidden = item?.hidden ?? true
                if item?.isImageAvailable == false {
                    cell.contentImage?.isHidden = false
                    cell.contentImage.setImageWithURLAlamofire((item?.imageURL ?? ""), placeholderImageName: "masti-placeholder1 (1)")
                }
                else {
                    cell.contentImage?.isHidden = true
                }
                if item?.isImageAvailable == false {
                    cell.contentImgWidthConstraint.constant = 120.0
                    cell.contentImgHeightConstraint.constant = 120.0
                }
                else {
                    cell.contentImgWidthConstraint.constant = 0.0
                    cell.contentImgHeightConstraint.constant = 0.0
                }
                if ( cell.detailView.isHidden ) {
                    cell.arrowDetail.image = UIImage(named: "ic_arrow_down")
                }
                else {
                    cell.arrowDetail.image = UIImage(named: "ic_arrow_up")
                }
                
                return cell
            }
            else {
                let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
                cell.backgroundColor = UIColor.clear
                cell.textLabel?.font = UIFont(name: "GothamHTF-Medium", size: 15)!
                var defaultMessage = "No data available"
                if let menu = Globals.appConfig?.App.first?.menu {
                    let index = menu.firstIndex { item in
                        return item.name.lowercased() == "notifications"
                    }
                    if let i = index {
                        let item = menu[i]
                        defaultMessage = item.no_content ?? "No data available"
                    }
                }
                cell.textLabel?.text = defaultMessage
                cell.textLabel?.textAlignment = NSTextAlignment.center
                cell.textLabel?.textColor = UIColor.white
                
                return cell
            }
        }
        else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.backgroundColor = UIColor.clear
            cell.textLabel?.font = UIFont(name: "GothamHTF-Medium", size: 15)!
            cell.textLabel?.text = "No result found"
            cell.textLabel?.textAlignment = NSTextAlignment.center
            cell.textLabel?.textColor = UIColor.white
            
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        
        if let item = notificationList[indexPath.section] as? NotificationData {
            item.hidden = !(item.hidden ?? false)
            
            notificationList.replaceObject(at: indexPath.section, with: item)
            
            tblNotification.reloadSections(IndexSet(integer: indexPath.section), with: .automatic)

            if item.hidden == true {
                if let id = item.otherInfo {
                    if let contentDetail = UIStoryboard(name: "Home", bundle: nil).instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                        
                        contentDetail.contentId = id
                        
                        self.navigationController?.pushViewController(contentDetail, animated: true)
                    }
                }
            }
          
        }
    }
}
