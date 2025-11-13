//
//  SideMenuViewController.swift
//  altb
//
//  Created by Raju Panwar on 28/09/22.
//

import UIKit

protocol SideMenuViewControllerDelegate {
    func selectedCell(_ title: String, catId : String)
//    func selectedCell(_ title: String, catId : String, selectedCell: String)
}

class SideMenuViewController: UIViewController {
    @IBOutlet var headerImage: UIImageView!
    @IBOutlet var headerView: UIView!
    @IBOutlet var buttonCancel : UIButton!
    @IBOutlet var headerButton : UIButton!
    @IBOutlet var sideMenuTableView: UITableView!
    @IBOutlet weak var signInButton: UIButton!
    @IBOutlet var footerLabel: UILabel!
    @IBOutlet weak var profileImageButton: UIButton!
    //    var selectedIndexPath = IndexPath(row: 0, section: 0)

    @IBOutlet weak var profileImage: UIImageView!
    var delegate: SideMenuViewControllerDelegate?

    var defaultHighlightedCell: Int = 0
    
    var menuItems = LeftMenuItem()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.profileImage.layer.cornerRadius = 15
        self.sideMenuTableView.delegate = self
        self.sideMenuTableView.dataSource = self
        self.sideMenuTableView.separatorStyle = .none
        if UserDefaults.standard.value(forKey: "userData") != nil {
            signInButton.setTitle("Welcome", for: .normal)
        }else {
            signInButton.setTitle("Sign In", for: .normal)
        }
        // Set Highlighted Cell
//        DispatchQueue.main.async {
//            let defaultRow = IndexPath(row: self.defaultHighlightedCell, section: 0)
//            self.sideMenuTableView.selectRow(at: defaultRow, animated: false, scrollPosition: .none)
//        }

        // Footer
        self.footerLabel.textColor = UIColor.white
        self.footerLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        self.footerLabel.text = ""

        // Register TableView Cell
        self.sideMenuTableView.register(SideMenuCell.nib, forCellReuseIdentifier: SideMenuCell.identifier)

        // Update TableView with the data
        self.sideMenuTableView.reloadData()
        
        if Globals.leftMeneCatVod.count > 0 {
           
            let vod = Globals.leftMeneCatVod.filter { $0.name.uppercased() != "PREMIUM" }

            self.menuItems.catOptions.append(contentsOf: vod)
            DispatchQueue.main.async {
                self.sideMenuTableView.reloadData()
            }
        }
        else {
            getLeftMenuItems()
        }
        
        if var menu = Globals.appConfig?.App.first?.menu {
            self.menuItems.appOptions.removeAll()
            let allowedMenuItems = menu.filter { $0.is_allow == 1 }
            
            // Update the menu items and reload the table view
            self.menuItems.appOptions = allowedMenuItems
            DispatchQueue.main.async {
                self.sideMenuTableView.reloadData()
            }

            if Globals.isSubscribe == true
            {
                let index = menu.firstIndex { item in
                    return item.name.uppercased() == "SUBSCRIBE"
                }
                if let i = index {
                    let item = menu[i]
                    item.name = "Subscription"
                    menu[i] = item
                }
            }
            if Globals.isloggedIn == false {
                menu = menu.filter { $0.name.uppercased() != "DOWNLOADS" }
            }

            DispatchQueue.main.async {
                self.sideMenuTableView.reloadData()
                
            }
            
            if let icon = Globals.appConfig?.App.first?.user_logo {
                
                self.showDefaultIconOfUser(path: icon)
            }
            self.showHeaderImage()
        }
        else {
            getAppConfigs()

        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(refreshController(_:)), name: NSNotification.Name(rawValue: "refreshLeftMenuNotification"), object: nil)
        
        let c1 = UIColor(red: 255.0 / 255.0, green: 150.0 / 255.0, blue: 0.0/255.0, alpha: 1)
        let c2 = UIColor(red: 255.0 / 255.0, green: 150.0 / 255.0, blue: 0.0/255.0, alpha: 1)
        let c3 = UIColor(red: 255.0 / 255.0, green: 0.0 / 255.0, blue: 50.0/255.0, alpha: 1)
        let c4 = UIColor(red: 255.0 / 255.0, green: 0.0 / 255.0, blue: 155.0/255.0, alpha: 1)
        let l1 = [NSNumber(0.0), NSNumber(0.1), NSNumber(0.5), NSNumber(1)]
        configureGradientLayer(view: self.headerButton, colors: [c1.cgColor, c2.cgColor, c3.cgColor, c4.cgColor], locations: l1)
//        headerButton.layer.cornerRadius = 10.0
    }
    
    override func viewWillAppear(_ animated: Bool) {
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "hamburger")
    }
    
    func configureGradientLayer(view : UIView, colors: Array<CGColor>, locations :Array<NSNumber> ){
        
        view.backgroundColor = .clear
            let gradient = CAGradientLayer()
        gradient.colors = colors
        gradient.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradient.endPoint = CGPoint(x: 1.0, y: 0.0)
        gradient.locations = locations
        print("bounds - \(view.bounds)")
        gradient.frame = view.bounds
        print("frame - \(gradient.frame)")
        view.layer.insertSublayer(gradient, at: 0)
    }
    
    @IBAction func headerButtonClick(button: UIButton) {
        if Globals.isSubscribe == true
        {
            if Globals.appConfig?.App[0].hamburger_navigation?.count ?? 0 > 0 {
                print(Globals.appConfig?.App[0].hamburger_navigation ?? "")
                
                if let del = self.delegate as? SideMainViewController
                {
                
                    if let vc = del.homeViewController as? HomeViewController
                    {
                        let stringArray = Globals.appConfig?.App[0].hamburger_navigation?.components(separatedBy: "/")
                        if let contId = stringArray?.last
                        {
                            vc.contentSelected(contentId: contId, cat_type: "", cont: ModelHomeCategoryContent())
                        }

                    }
                    else  if let vc = del.premiumViewController as? PremiumViewController {
                        let stringArray = Globals.appConfig?.App[0].hamburger_navigation?.components(separatedBy: "/")
                        if let contId = stringArray?.last{
                            vc.contentSelected(contentId: contId)
                        }
                    }
                    del.revealSideMenu()
                }
            }
        }else {
            Globals.loadTime = Date().currentTimeMillis()
            self.delegate?.selectedCell("Subscribe", catId: "-1")
//            self.delegate?.selectedCell("Subscribe", catId: "-1", selectedCell: "")

        }
    }
    
    @objc func refreshController(_ notification: NSNotification) {
        self.getAppConfigs()
        self.getLeftMenuItems()
        if Globals.isloggedIn == true {
            if Globals.loggedInUser != nil
            {
                guard let firstname = Globals.loggedInUser?.first_name else {
                    return
                }
                guard let lastname = Globals.loggedInUser?.last_name else {
                    return
                }
               
                if ((firstname.count > 0) || (lastname.count > 0)) {
                   
                    let username = "\(firstname )" + " " + "\(lastname )"
                    
                    signInButton.setTitle(username, for: .normal)
                }
                else if Globals.loggedInUser?.login_type == "phone" {
                    //\(Globals.loggedInUser?.country_code ?? "")" +
                    let userName = "\(Globals.loggedInUser?.contact_no ?? "")"
                    signInButton.setTitle(userName, for: .normal)

                }
                else  if Globals.loggedInUser?.login_type == "email" {
                    let name = Globals.loggedInUser?.email.components(separatedBy: "@")
                    signInButton.setTitle(name?.first, for: .normal)
                }
                else  if Globals.loggedInUser?.login_type == "social" {
                    
                    let name = Globals.loggedInUser?.email.components(separatedBy: "@")
                    signInButton.setTitle(name?.first, for: .normal)
                }
                else {
                    let name = Globals.loggedInUser?.email.components(separatedBy: "@")
                    signInButton.setTitle(name?.first, for: .normal)
                }
//
//
//
//
//                if username == " ",  Globals.loggedInUser?.email != ""{
//                    let name = Globals.loggedInUser?.email.components(separatedBy: "@")
//                    signInButton.setTitle(name?.first, for: .normal)
//                }else if Globals.loggedInUser?.contact_no != ""{
//
//                    let userName = "\(Globals.loggedInUser?.country_code ?? "")" + "\(Globals.loggedInUser?.contact_no ?? "")"
//                    signInButton.setTitle(userName, for: .normal)
//                }
                
                
                if Globals.isSubscribe == false {
                    headerButton.setTitle("Subscribe Now", for: UIControl.State.normal)
                }
                else {
                    headerButton.setTitle("Watch Now", for: UIControl.State.normal)

                }
            }
            else {
                signInButton.setTitle("Sign In", for: .normal)
                headerButton.setTitle("Subscribe Now", for: UIControl.State.normal)
                headerButton.isHidden = false
            }
        }
        else {
            headerButton.setTitle("Subscribe Now", for: UIControl.State.normal)
            headerButton.isHidden = false

            if self.menuItems.appOptions.count > 0 && Globals.leftMenuSelectedIndex.row < self.menuItems.appOptions.count {
                let title = self.menuItems.appOptions[Globals.leftMenuSelectedIndex.row].name
                if ( title == "Notifications" || title == "Settings") {
                    self.delegate?.selectedCell("HOME", catId: "0")
//                    self.delegate?.selectedCell("HOME", catId: "0", selectedCell: "")
                }
            }
            signInButton.setTitle("Sign In", for: .normal)
        }
        if !(Globals.isloggedIn )  {
            self.menuItems.appOptions.removeAll{$0.name == "Download"}
        }
        
        self.sideMenuTableView.reloadData()
    }


     func getLeftMenuItems() {
        if Network.reachability?.status == .unreachable {
            return
        }

        DispatchQueue.global().async {
            HomeRequest().getLeftMenuData { (response, error) in
                DispatchQueue.main.async {
                    if let res = response as? ModelLeftMenu {
                        // Check if vodItems is not empty
                        if !res.cat.vod.isEmpty {
                            // Clear the previous data
                            Globals.leftMeneCatVod.removeAll()

                            // Append new data
                            Globals.leftMeneCatVod.append(contentsOf: res.cat.vod)
//                            print("Left Menu Items: \(res.cat.vod.map { $0.name })")
//                            print("Left Menu IDs: \(res.cat.vod.map { $0.id })")

                            // Filter and update the menuItems.catOptions
                            let filteredItems = res.cat.vod.filter { $0.name.uppercased() != "PREMIUM" }
                            self.menuItems.catOptions.removeAll()
                            self.menuItems.catOptions.append(contentsOf: filteredItems)
                        }

                        // Reload table view and post notification on the main thread
                        self.sideMenuTableView.reloadData()
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "RefreshHome"), object: nil, userInfo: nil)
                    } else if let e = error {
                        print(e)
                        // Handle the error or show an alert here
                    }
                }
            }
        }
    }
    
    func getAppConfigs() {
        
        DispatchQueue.global().async {
            
            if let url = URL(string: ServerEndPoints.APP_CONFIGURATION_JSON) {
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let config = try JSONDecoder().decode(ModelConfigurations.self, from: data)
                        print("getAppConfigs JSONDecoder - \(config)")
                        Globals.appConfig = config
                        if var menu = config.App.first?.menu {
                            if Globals.isSubscribe == true
                            {
                                let index = menu.firstIndex { item in
                                    return item.name.uppercased() == "SUBSCRIBE"
                                }
                                if let i = index {
                                    let item = menu[i]
                                    item.name = "Subscription"
                                    menu[i] = item
                                }
                            }
                            
                            if Globals.isloggedIn == false {
                                menu = menu.filter { $0.name.uppercased() != "DOWNLOADS" }
                            }

                            
                            self.menuItems.appOptions.removeAll()
                            let allowedMenuItems = menu.filter { $0.is_allow == 1 }
                            
                            // Update the menu items and reload the table view
                            self.menuItems.appOptions = allowedMenuItems
                            DispatchQueue.main.async {
                                self.sideMenuTableView.reloadData()
                            }
                        }
                        if let icon = config.App.first?.user_logo {
                            
                            self.showDefaultIconOfUser(path: icon)
                        }
                        self.showHeaderImage()
                    }
                    catch {
                        print("getAppConfigs JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in getAppConfigs - \( error)")
                }
            }
        }
        
    }
    
    func showHeaderImage() {
        if let url = Globals.appConfig?.App.first?.hamburger?[8].url {
            
            print("Globals.appConfig?.App.first?.hamburger!",url)
            if Globals.appConfig?.App.first?.banner_type == "ads"{
                DispatchQueue.main.async {
                    self.headerButton.isHidden = true
                    let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tappedMe))
                    self.headerImage.isUserInteractionEnabled = true
                    self.headerImage.addGestureRecognizer(tapGestureRecognizer)
                }

            }else{
                DispatchQueue.main.async {
                    self.headerButton.isHidden = false
                }
            }
            
           // headerImage.setImageWithURLAlamofire(url, placeholderImageName: "masti-placeholder1 (1)")
//            DispatchQueue.main.async {
//              self.headerImage.contentMode = .scaleToFill
//            }
        }
        
    }
    
    @objc func tappedMe() {
        if let url = Globals.appConfig?.App.first?.hamburger_navigation{
            guard let ad_Url = URL(string:url) else {
                    return
            }
            UIApplication.shared.open(ad_Url, options: [:], completionHandler: nil)
        }
    }
    
    func showDefaultIconOfUser(path : String) {
            if Globals.loggedInUser?.login_type == "social"{
                DispatchQueue.main.async {
                    //self.profileImageButton.imageView?.setImageWithURLAlamofire(URL(string: Globals.loggedInUser?.image ?? "" ))
                    if Globals.loggedInUser?.image != "" {
                        self.profileImage.setImageWithURLAlamofire(URL(string: Globals.loggedInUser?.image ?? ""))
                    }
                    print(Globals.loggedInUser?.image)
                }
            }else{
                DispatchQueue.main.async {
                    //self.profileImageButton.imageView?.setImageWithURLAlamofire(URL(string: Globals.appConfig?.App.first?.user_logo ?? "" ))
                    self.profileImage.setImageWithURLAlamofire(URL(string: Globals.appConfig?.App.first?.user_logo ?? ""))
                    print(Globals.appConfig?.App.first?.user_logo)
                }
            }

    }
    
    @IBAction func cancelMenu(_ button : UIButton) {
        self.delegate?.selectedCell("HOME", catId: "0")
//        self.delegate?.selectedCell("HOME", catId: "0", selectedCell: "")
    }
    
    @IBAction func clickToLogin(_ button : UIButton) {
        if Globals.isloggedIn == true
        {
            self.delegate?.selectedCell("SETTINGS", catId: "-2")
//            self.delegate?.selectedCell("SETTINGS", catId: "-2", selectedCell: "")
        }
        else {
            self.delegate?.selectedCell("LOGIN", catId: "-1")
//            self.delegate?.selectedCell("LOGIN", catId: "-1", selectedCell: "")
        }
    }
}


// MARK: - UITableViewDelegate

extension SideMenuViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1 && indexPath.row == 2 {
              
            return 0.0   //set height 0.0 for hide download button
           }
        else{
            return 55
        }
    }
}

// MARK: - UITableViewDataSource

extension SideMenuViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        var count = 0
        switch section {
        case 0:
            count = self.menuItems.catOptions.count
        case 1:
            count = self.menuItems.appOptions.count
        default:
            count = 0
        }
        return count
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        var count = 0.0
        switch section {
        case 0:
            count = 20
        case 1:
            count = 0
        default:
            count = 0
        }
        return count
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 10))
        view.backgroundColor = .clear
        let line = UIView(frame: CGRect(x: 15, y: 10, width: tableView.frame.size.width - 50, height: 2))
        line.backgroundColor = .darkGray
        view.addSubview(line)
        return view
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if ( indexPath == Globals.leftMenuSelectedIndex) {
            cell.setSelected(true, animated: true)
        }
        else {
            cell.setSelected(false, animated: true)
        }
        if let cell = cell as? SideMenuCell {
            if indexPath.section == 1 {
                // Check if indexPath.row is within the bounds of the appOptions array
                if indexPath.row < self.menuItems.appOptions.count {
                    let title = self.menuItems.appOptions[indexPath.row].name
                    if title == "Notification" || title == "Notifications" || title == "Settings" {
                        cell.setEnable(enable: Globals.isloggedIn)
                    } else if title == "Download" || title == "Downloads" {
                        if Globals.isloggedIn && Globals.isSubscribe {
                            cell.setEnable(enable: true)
                        } else {
                            cell.setEnable(enable: false)
                        }
                    } else {
                        cell.setEnable(enable: true)
                    }
                } else {
                    // Handle the case where indexPath.row is out of bounds
                    // You can provide a default behavior or log an error message.
                }
            }

            else {
                if ( indexPath.section == 0 ){
                    let title = self.menuItems.catOptions[indexPath.row].name
                    if ( title == "Premium") {
                        if Globals.isloggedIn && Globals.isSubscribe
                        {
                            cell.setEnable(enable: true)
                        }
                        else {
                            cell.setEnable(enable: false)
                        }
                    }
                    else {
                        cell.setEnable(enable: true)
                    }
                }
                else {
                    cell.setEnable(enable: true)
                }
            }
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: SideMenuCell.identifier, for: indexPath) as? SideMenuCell else { fatalError("xib doesn't exist") }

        var title = ""
        
        switch indexPath.section {
        case 0:
            if indexPath.row < self.menuItems.catOptions.count {
                title = self.menuItems.catOptions[indexPath.row].name
            }
        case 1:
            if indexPath.row < self.menuItems.appOptions.count {
                title = self.menuItems.appOptions[indexPath.row].name
            }
        default:
            title = ""
        }

        cell.titleLabel.text = title

        // Highlighted color
        let myCustomSelectionColorView = UIView()
        myCustomSelectionColorView.backgroundColor = .clear
        cell.selectedBackgroundView = myCustomSelectionColorView
        if indexPath.section == 1 && indexPath.row == 2 {
              
               cell.isHidden = true    //for hide download bttn
           }

           return cell

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        if ( indexPath.section == 0 ) {
            Globals.leftMenuSelectedIndex = indexPath
        }
        else {
            Globals.leftMenuSelectedIndex = IndexPath(row: 0, section: 0)
        }
        var title = ""
//        var category_type = ""
        var id = "-1"
        switch indexPath.section {
        case 0:
            title = self.menuItems.catOptions[indexPath.row].name
            id = self.menuItems.catOptions[indexPath.row].id
//            category_type = self.menuItems.catOptions[indexPath.row].category_type
        case 1:
            title = self.menuItems.appOptions[indexPath.row].name
        default:
            title = ""
        }
        self.delegate?.selectedCell(title, catId: id)
//        self.delegate?.selectedCell(title, catId: id, selectedCell: category_type)
        
        DispatchQueue.main.async {
            tableView.reloadData()
        }
    }
}
