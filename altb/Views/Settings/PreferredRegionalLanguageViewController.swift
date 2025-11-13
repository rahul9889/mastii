//
//  PreferredRegionalLanguageViewController.swift
//  altb
//
//  Created by Rajeev Sharma on 29/09/22.
//

import UIKit

class PreferredRegionalLanguageViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var updateButton: UIButton!

    //var languageList: [[String:Any]]!
    var languageList: [languageDetail]?
    var selectedIndex = -1

    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "PREFERRED REGIONAL LANGUAGE")
        
        updateButton.layer.cornerRadius = 10
        self.languageList = Globals.appConfigPopups?.PopupList.first?.language.languages as? [languageDetail]
        if let row = self.languageList?.firstIndex(where: {$0.name == Globals.preferredRegionalLanguage}) {
            if let newValue = self.languageList?[row]
            {
                newValue.selected = true
                self.languageList?[row] = newValue
            }
        }
    }
    
    func updateSettings(quailty:String, notificaton:String, downlaod:String, autoplay:String, language:String, completion : @escaping (Bool) -> Void) {
        
        DispatchQueue.global(qos: .background).async {
            
            if let id = Globals.loggedInUser?.id {
                HTTPRequests.updateSettings(userId: "\(id)", videoQuality: quailty, notificatonStatus: notificaton, downlaodStatus: downlaod, autoplayStatus: autoplay, language: language) { result, error in
                    completion(result)
                }
            }
            else {
                completion(false)
            }
        }
    }
    
    @IBAction func updatePreferredRegionalLanguage(_ button : UIButton) {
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
        
        if selectedIndex > -1 {
            
            if let item = languageList?[self.selectedIndex] as? languageDetail {
                if let name = item.name
                {
                    // Example usage for Language_Set event:
                    var languagePreferences: [String: Any] = [
                        "Hindi": false,
                        "Telugu": false,
                        "Gujarati": false,
                        "Tamil": false,
                        "Marathi": false,
                        "Punjabi": false,
                        "Others": false,
                        "Haryanvi": false,
                        "Kannada": false,
                        "Malayalam": false,
                        "Odia": false,
                        "Bengali": false,
                        "English": false,
                        "Urdu": false,
                        "Rajasthani": false,
                        "Assamese": false,
                        "Bhojpuri": false
                    ]
                        // If 'name' matches a language, set it to true
                    if languagePreferences.keys.contains(name) {
                        languagePreferences[name] = true
                    }
                    else {
                        languagePreferences[name] = true
                    }

                 //   AnalyticsHandler.trackMoEngageEvent(eventName: "Language_Set", attributes: languagePreferences)

                    self.updateSettings(quailty: "", notificaton: "", downlaod: "", autoplay: "", language: name) { result in
                        
                        DispatchQueue.main.async {
                            
                            if result == true {
                                Globals.preferredRegionalLanguage = item.name!
                                
                                UserDefaults.standard.set(name, forKey: "PreferredRegionalLanguage")
                                //Utils.showMessagePop(message: "Preferred regional language set successfully ", type: 2)
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "ReloadHomeNotification"), object: nil)
                                self.dismissMe(animated: true)
                            }
                            else {
                                Utils.showMessagePop(message: "Please try again ", type: 1)
                            }
                        }
                    }
                    
                }
            }
        }
        else {
            Utils.showMessagePop(message: "Please choose preferred regional language ", type: 1)
        }
    }

}

extension PreferredRegionalLanguageViewController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
               return languageList?.filter { $0.is_allow == 1 }.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        
        if let item = languageList?.filter({ $0.is_allow == 1 })[indexPath.section] as? languageDetail{
            
            let cell = UITableViewCell(style: .default, reuseIdentifier: "LanguageTableCell")
            cell.textLabel?.text = item.name
            cell.textLabel?.font = UIFont(name: "Gotham HTF-Medium", size: 18.0)
            cell.textLabel?.numberOfLines = 0
            let isSelected = item.selected ?? false
            if isSelected
            {
                selectedIndex = indexPath.section
                cell.contentView.backgroundColor = UIColor.colorWithHexString(hexStr: "#3B3B3B")
                cell.textLabel?.textColor = UIColor.white
            }
            else {
                cell.contentView.backgroundColor = UIColor.colorWithHexString(hexStr: "#2D2D2D")
                cell.textLabel?.textColor = UIColor.colorWithHexString(hexStr: "#B4B4B4")
            }
            return cell
        }
    
        else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: "LanguageTableCell")
            if #available(iOS 14.0, *) {
                var config = cell.defaultContentConfiguration()
                config.text = "no item"
                cell.contentConfiguration = config
            } else {
                // Fallback on earlier versions
                cell.textLabel?.text = "no item"
            }
           
            return cell
        }
       
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        if self.selectedIndex >= 0
        {
            if let item = languageList?.filter({ $0.is_allow == 1 })[selectedIndex] as? languageDetail {
                item.selected = false
                languageList?[selectedIndex].name = item.name
                
                tableView.reloadSections(IndexSet(integer: selectedIndex), with: .automatic)

            }
            
            selectedIndex = -1
        }
        selectedIndex = indexPath.section
        if let item = languageList?.filter({ $0.is_allow == 1 })[indexPath.section] as? languageDetail  {
            item.selected = true
            languageList?[indexPath.section].name = item.name
        }
        
        tableView.reloadSections(IndexSet(integer: indexPath.section), with: .automatic)
        
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0
        {
            return 44.0
        }
        else
        {
            return 0
        }
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 0
        {
            let view = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.size.width, height: 44))
            let label = UILabel(frame: CGRect(x: 10, y: 13, width: tableView.frame.size.width, height: 18))
            label.font = UIFont(name: "Gotham HTF-Medium", size: 16.0)
            label.textColor = UIColor.colorWithHexString(hexStr: "#B4B4B4")
            label.text = "Change Preferred Regional Language."
            view.addSubview(label)
            view.backgroundColor = UIColor.clear
            return view
        }
        else {
            return UIView()
        }
    }
    
}
