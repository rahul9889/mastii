//
//  ParentalLockSectionViewController.swift
//  altb
//
//  Created by Rajeev on 16/12/22.
//

import UIKit

class ParentalLockSectionViewController: UIViewController {
    @IBOutlet weak var tableViewApp: UITableView!
    var appSettingsList = NSMutableArray()

    var isParentalLockEnabled : Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "PARENTAL LOCK")
       
        tableViewApp.register(UINib(nibName: "SettingsViewCell", bundle: nil), forCellReuseIdentifier: "SettingsViewCell")

    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.reloadTableData()

        self.tableViewApp.reloadData()
    }
    
    func reloadTableData() {
        appSettingsList.removeAllObjects()
        
        self.isParentalLockEnabled = Globals.isParentalLockEnabled
        let temp1 = SettingsItem()
        temp1.title = "Parental Lock"
        if Globals.loggedInUser?.is_parental == 1 {
            temp1.detail = "Enabled"
        }
        else if Globals.loggedInUser?.is_parental == 2 {
            temp1.detail = "Disabled"
        }
        else {
            temp1.detail = (Globals.isParentalLockEnabled) ? "Enabled" : "Disabled"
        }
        temp1.isSwitchEnabled = Globals.isParentalLockEnabled
        temp1.showSwitch = true

        self.appSettingsList.add(temp1)
        
        if self.isParentalLockEnabled == true {
            let temp2 = SettingsItem()
            temp2.title = "Change PIN"
            temp2.detail = "Create New PIN"
            temp2.isSwitchEnabled = false
            temp2.showSwitch = false
            
            self.appSettingsList.add(temp2)
            
            let temp3 = SettingsItem()
            temp3.title = "Change Viewing Restrictions"
            if let title = Globals.loggedInUser?.restriction_title
            {
                temp3.detail = title
            }
            else {
                temp3.detail = "undefined"
            }
            temp3.isSwitchEnabled = false
            temp3.showSwitch = false
            self.appSettingsList.add(temp3)
        }
        
        self.tableViewApp.reloadData()
    }
    
    @objc func switchChanged(mySwitch: UISwitch) {
        let value = mySwitch.isOn

        self.isParentalLockEnabled = value
        
        if Globals.loggedInUser?.login_type == "phone"
        {
            
            Utils().showVerifyOTPViewNew(delegate: self, from: "parental")
        }
        else {
            if ((Globals.loggedInUser?.password == nil) || (Globals.loggedInUser?.password?.count == 0)) {
                Utils().showSetPasswordView(delegate: self)
                return
            }
            Utils().showVerifyPasswordView(delegate: self)
            // TODO enter password.
        }
    }
}

extension ParentalLockSectionViewController: SetPasswordViewControllerDelegate {
    func setPasswordSuccessfully() {
        
    }
}

extension ParentalLockSectionViewController: VerifyOTPViewControllerDelegate {

    func verifyOTPFailed()
    {
        if self.isParentalLockEnabled {
            self.isParentalLockEnabled = false
        }
        else {
            self.isParentalLockEnabled = true
        }
        self.reloadTableData()

    }
    
    func verifyOTP() {
       // UserDefaults.standard.set( self.isParentalLockEnabled, forKey: "isParentalLockEnabled")
       // Globals.isParentalLockEnabled =  self.isParentalLockEnabled
        
        self.updateParentalLock(isEnabled: self.isParentalLockEnabled, levelPass: "\(Globals.loggedInUser?.restriction_level ?? 0)")
//        if self.isParentalLockEnabled {
//            Toast.show(message: "Your Parental Lock enabled successfully", controller: self)
//        }
//        else {
//            Toast.show(message: "Your Parental Lock disabled successfully", controller: self)
//        }
//
//        self.reloadTableData()
    }
    
    func updateParentalLock(isEnabled:Bool, levelPass:String?) {
        if let user_id = Globals.loggedInUser?.id
        {
//            let level = "\(Globals.loggedInUser?.restriction_level ?? 0)"

            HTTPRequests.createParentalLock(userId:"\(user_id)" , pin: "0000", statue: (isEnabled ? "1" : "2"), level:levelPass ?? "\(Globals.loggedInUser?.restriction_level ?? 0)", parental_id: "", title: "") { result, message in

                DispatchQueue.main.async {

                    if result == true
                    {

                        Globals.isParentalLockEnabled = self.isParentalLockEnabled
                        Globals.loggedInUser?.is_parental = isEnabled ? 1 : 2

                        UserDefaults.standard.set(isEnabled, forKey: "isParentalLockEnabled")
                        self.dismissMe(animated: true)
                        if self.isParentalLockEnabled {
                            Utils.showMessagePop(message: message ?? "Your Parental Lock is enabled", type: 8)
                        }
                        else {
                            Utils.showMessagePop(message: message ?? "Your Parental Lock is disabled", type: 8)
                        }
                        if let d = UserDefaults.standard.data(forKey: "userData") {
                            do {
                                if var jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
                                    print(jsonObjects)
                                    jsonObjects["is_parental"] = Globals.loggedInUser?.is_parental
                                    let data = try JSONSerialization.data(withJSONObject: jsonObjects)
                                    UserDefaults.standard.set(data, forKey: "userData")
                                }
                            }catch {
                            }
                        }


                        self.reloadTableData()
                    }
                    else {
                        Utils.showMessagePop(message: message ?? "Please try again", type: 1)
                        self.reloadTableData()

                    }
                }
            }
        }
    }
}

extension ParentalLockSectionViewController : VerifyPasswordViewControllerDelegate {
    
    func verifyPasswordFailed()
    {
        if self.isParentalLockEnabled {
            self.isParentalLockEnabled = false
        }
        else {
            self.isParentalLockEnabled = true
        }
        self.reloadTableData()
    }
    
    func verifyPassword() {
        UserDefaults.standard.set( self.isParentalLockEnabled, forKey: "isParentalLockEnabled")
        Globals.isParentalLockEnabled =  self.isParentalLockEnabled
        
        self.updateParentalLock(isEnabled: self.isParentalLockEnabled, levelPass: "disable")
    }
}

extension ParentalLockSectionViewController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return self.appSettingsList.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if let item = self.appSettingsList[indexPath.section] as? SettingsItem {
            if let cell = tableView.dequeueReusableCell(withIdentifier: "SettingsViewCell", for: indexPath) as? SettingsViewCell {
                
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.textProperties.alignment = .natural
                    config.textProperties.color = .white
                    config.textProperties.font = UIFont.systemFont(ofSize: 16)
                } else {
                    // Fallback on earlier versions
                }
                
                cell.labelTitle.text = item.title


                if item.title == "Parental Lock"
                {
                    cell.switchContr.isOn = Globals.isParentalLockEnabled
                    if Globals.loggedInUser?.is_parental == 1 {
                        cell.labelSubTitle.text = "Enabled"
                    }
                    else if Globals.loggedInUser?.is_parental == 2 {
                        cell.labelSubTitle.text = "Disabled"
                    }
                    else {
                        cell.labelSubTitle.text = Globals.isParentalLockEnabled ? "Enabled" : "Disabled"
                    }
                    cell.switchContr.isHidden = false
                    cell.arrowImageView.isHidden = true
                    cell.switchContr.tag = 101
                    cell.switchContr.addTarget(self, action: #selector(switchChanged), for: UIControl.Event.valueChanged)
                }
                
                else if item.title == "Change PIN"
                {
                    cell.labelSubTitle.text = item.detail
                    cell.switchContr.isHidden = true
                    cell.arrowImageView.isHidden = false
                }
                else if item.title == "Change Viewing Restrictions"
                {
                    if let title = Globals.loggedInUser?.restriction_title
                    {
                        cell.labelSubTitle.text = title
                    }
                    else {
                        cell.labelSubTitle.text = "undefined"
                    }

                    cell.switchContr.isHidden = true
                    cell.arrowImageView.isHidden = false
                }
                return cell
            }
            else {
                let cell = UITableViewCell(style: .default, reuseIdentifier: "SettingsViewCell")
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    cell.contentConfiguration = config
                    config.text = item.title
                } else {
                    // Fallback on earlier versions
                }
                return cell
            }
        }
        else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: "SettingsViewCell")
            if #available(iOS 14.0, *) {
                var config = cell.defaultContentConfiguration()
                config.text = "no item"
                cell.contentConfiguration = config

            } else {
                // Fallback on earlier versions
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if indexPath.section == 1
        {
            let story = UIStoryboard(name: "Settings", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "ParentalLockViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
        else if indexPath.section == 2
        {
            let story = UIStoryboard(name: "Settings", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "ChangeViewingRestructionsViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
    }
}
