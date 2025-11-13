//
//  CustomTabBarController.swift
//  CurvedTabbar
//
//  Created by Gagan  Vishal on 3/25/21.
//

import UIKit

class CustomTabBarController: UITabBarController, NoNetworkMessagePopUpViewControllerDelegate {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        NotificationCenter.default.addObserver(self, selector: #selector(DownloadPagechangeOption(_:)), name: NSNotification.Name(rawValue: "DownloadpageChangeOption"), object: nil)
        
        
        
        if Network.reachability?.status == .unreachable {
            self.presentNoNetworkPopup()
        }
		self.delegate = self
        UITabBar.appearance().shadowImage = UIImage()

        /*
         // if you dont have storyboard then uncomment below code
         let tabBar = { () -> CustomizedTabBar in
                 let tabBar = CustomizedTabBar()
                 tabBar.delegate = self
                 return tabBar
             }()
         self.setValue(tabBar, forKey: "tabBar")
         */
        createTabBarItems()
    }
    
    
    
    @objc func DownloadPagechangeOption(_ notification: NSNotification){
            
          //  DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                
                self.selectedIndex = 3
          //  }
        }
    
    
    func refreshCurrentPage() {
        if Network.reachability?.status == .unreachable {
            self.presentNoNetworkPopup()
        }
    }
    func presentNoNetworkPopup() {
        DispatchQueue.main.async {
                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                vc.viewController = self
                vc.delegate = self
                self.present(vc, animated: true)
            return
        }
    }
    //MARK:- Create View Controllerss and apply to tabbar
    fileprivate func createTabBarItems(){
        let storyboard = UIStoryboard(name: "Home", bundle: .main)
        let storyboardSideMenu = UIStoryboard(name: "SideMenu", bundle: .main)
        let storyboardSetting = UIStoryboard(name: "Settings", bundle: .main)

        //1.
        let nav1 = storyboard.instantiateViewController(withIdentifier: "HomeViewController") as! UINavigationController
        nav1.tabBarItem = UITabBarItem(title: "Home", image: #imageLiteral(resourceName: "home_white"), selectedImage: #imageLiteral(resourceName: "home_white"))
        
        //2.
        let searchController = storyboard.instantiateViewController(withIdentifier: "SearchViewController") as! SearchViewController
        let nav2 = UINavigationController(rootViewController: searchController)
        nav2.tabBarItem = UITabBarItem(title: "Search", image: #imageLiteral(resourceName: "Search_gray"), selectedImage: #imageLiteral(resourceName: "search_white"))
        
        
        let ReelsView = storyboard.instantiateViewController(withIdentifier: "ReelsViewViewController") as! ReelsViewViewController
        let nav3 = UINavigationController(rootViewController: ReelsView)
        nav3.tabBarItem = UITabBarItem(title: "Reels", image: #imageLiteral(resourceName: "reels_unselected"), selectedImage: #imageLiteral(resourceName: "reels_selected"))


        
//        let DownloadsViewController = storyboard.instantiateViewController(withIdentifier: "WatchListViewController") as! WatchListViewController
//       // let nav4 = storyboard.instantiateViewController(withIdentifier: "DownloadsViewController") as! DownloadsViewController
//        let nav4 = UINavigationController(rootViewController: DownloadsViewController)
//        nav4.tabBarItem = UITabBarItem(title: "Watchlist", image: #imageLiteral(resourceName: "watchlist"), selectedImage: #imageLiteral(resourceName: "watchlist"))
        
        var nav4: UINavigationController // Declare nav4 outside the conditional statement
        
//        if Globals.isloggedIn == true
//        {
//            let downloadsController = storyboardSetting.instantiateViewController(withIdentifier: "SettingsViewController") as! SettingsViewController
//        let downloadController = storyboard.instantiateViewController(withIdentifier: "DownloadsViewController") as! DownloadsViewController
        
        _ = UIStoryboard(name: "Home", bundle: nil)
        let downloadController = storyboard.instantiateViewController(withIdentifier: "DownloadCarbonkitViewController") as! DownloadCarbonkitViewController
        
        
        
//        downloadController.isFirstAppearance = true
            nav4 = UINavigationController(rootViewController: downloadController)
            nav4.tabBarItem = UITabBarItem(title: "Downlaods", image: #imageLiteral(resourceName: "downloads"), selectedImage: nil)
        
        /*
        
        
        let storyLogin = UIStoryboard(name: "Login", bundle: nil)
        var nav4: UINavigationController // Declare nav4 outside the conditional statement
        
//        if Globals.isloggedIn == true
//        {
            let downloadsController = storyboardSetting.instantiateViewController(withIdentifier: "SettingsViewController") as! SettingsViewController
            downloadsController.isFirstAppearance = true
            nav4 = UINavigationController(rootViewController: downloadsController)
            nav4.tabBarItem = UITabBarItem(title: "Account", image: #imageLiteral(resourceName: "userIcon"), selectedImage: nil)
//        }
//        else {
//            let downloadsController = storyLogin.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
//            nav4 = UINavigationController(rootViewController: downloadsController)
//            nav4.tabBarItem = UITabBarItem(title: "Account", image: #imageLiteral(resourceName: "userIcon"), selectedImage: nil)
//        }
        
        //sideMenuBtn.action = #selector(revealViewController()?.revealSideMenu)
        
        
        
        
        
        
        */
        
        
        
        
        let watchListController = storyboardSideMenu.instantiateViewController(withIdentifier: "NewProfileVC") as! NewProfileVC

        let nav5 = UINavigationController(rootViewController: watchListController)
        nav5.tabBarItem = UITabBarItem(title: "More", image: #imageLiteral(resourceName: "🦆 icon _profile circle_"), selectedImage: nil)
        
        self.viewControllers = [nav1,nav2,nav3,nav4,nav5]
		
        
        selectedIndex = 0
		
//		for tabBarItem in self.tabBar.items! where tabBarItem == nav3.tabBarItem {
//			
//			var inset = tabBarItem.imageInsets
//			inset.top = -22
//			tabBarItem.imageInsets = inset
//		}
        clearNavigationStack()
        
    }
    func clearNavigationStack(){
        guard let navController = self.navigationController else {
            return
        }
        let navigationArray = navController.viewControllers
        let lastVC = navigationArray.last
        self.navigationController?.viewControllers = [lastVC!]
    }
    
    func selectHome( ) {
        
        if let viewcont = self.viewControllers?.first {
            
            _ = self.tabBarController(self, shouldSelect: viewcont)
        }
        selectedIndex = 0
    }
    
    func selectPremium( ) {
    
        selectedIndex = 2
    }
}

extension CustomTabBarController : UITabBarControllerDelegate {
    
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        
        var fromV : UIViewController?
        if let fromView = tabBarController.selectedViewController as? UINavigationController {
            
            print("shouldSelect fromView - \(fromView.viewControllers)")
            if let first = fromView.viewControllers.first {
                fromV = first
            }
        }
        
        var toV : UIViewController?
        if let toView = viewController as? UINavigationController {
            
            print("shouldSelect toView - \(toView.viewControllers)")
            if let first = toView.viewControllers.first {
                toV = first
            }
        }
        if let fr = fromV, let to = toV {
            
            if let premium = to as? PremiumViewController
            {
                if Globals.isloggedIn == true
                {
                    for item in Globals.leftMeneCatVod {
                        if item.name.uppercased() == "PREMIUM" {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                premium.changeHomeDataCategory(catId: item.id)
                            }
                        }
                    }
                    
                    let index = Globals.leftMeneCatVod.firstIndex { item in
                        return item.name.uppercased() == "PREMIUM"
                    }
                    
                    if let i = index
                    {
                        Globals.leftMenuSelectedIndex = IndexPath(row: i, section: 0)
                    }
                    return true
                }
                else {
                    Utils.showMessagePop(message: "", type: 0)
                    return false
                }
            }
            else if to is DownloadCarbonkitViewController
            {
                
                //                Utils.showMessagePop(message: "", type: 0)
                //				let story = UIStoryboard(name: "Login", bundle: nil)
                //				let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                //				let nav = UINavigationController(rootViewController: vc)
                //			nav.modalPresentationStyle = .fullScreen
                //				UIApplication.topViewController()?.present(nav, animated: true)
                //                return false
                
                if Globals.isloggedIn == false
                {
                    //                    Utils.showMessagePop(message: "", type: 0)
                    //                    let story = UIStoryboard(name: "Login", bundle: nil)
                    //                    let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                    //                let nav = UINavigationController(rootViewController: vc)
                    //                nav.modalPresentationStyle = .fullScreen
                    //                UIApplication.topViewController()?.present(nav, animated: true)
                    
                    Utils.showMessagePop(message: "", type: 0)
                    return false
                    
                }
                else {
                    if let viewController = to as? DownloadCarbonkitViewController {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            
                            viewController.getDownloadList()
                        }
                        return true
                    }
                }
                
            }
            else if to is SignInViewController
            {
                return true
            }
            else if to is NewProfileVC{
                return true
            }
            else if to is WatchListViewController
            {
                if Globals.isloggedIn == false
                {
                    //                    Utils.showMessagePop(message: "", type: 0)
                    //					let story = UIStoryboard(name: "Login", bundle: nil)
                    //					let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                    //				let nav = UINavigationController(rootViewController: vc)
                    //				nav.modalPresentationStyle = .fullScreen
                    //				UIApplication.topViewController()?.present(nav, animated: true)
                    
                    Utils.showMessagePop(message: "", type: 0)
                    return false
                    
                }
                else {
                    if let viewController = to as? WatchListViewController {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            
                            viewController.getWatchList()
                        }
                        return true
                    }
                }
                return false
            }
            else if to is SettingsViewController
            {
                if Globals.isloggedIn == false
                {
                    let story = UIStoryboard(name: "Login", bundle: nil)
                    let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                    let nav = UINavigationController(rootViewController: vc)
                    nav.modalPresentationStyle = .fullScreen
                    UIApplication.topViewController()?.present(nav, animated: true)
                    
//                    Utils.showMessagePop(message: "", type: 0)
                    return false
                    
                }
                else {
                    if let viewController = to as? SettingsViewController {
                        viewController.isFirstAppearance = true
                        return true
                    }
                }
                return false
            }

            else {
                let index = Globals.leftMeneCatVod.firstIndex { item in
                    return item.name.uppercased() == "PREMIUM"
                }
                
                if Globals.leftMenuSelectedIndex.row == index {
                    Globals.leftMenuSelectedIndex = IndexPath(row: 0, section: 0)
                }
                
                if fr.isKind(of: HomeViewController.self)
                    && to.isKind(of: HomeViewController.self) {
                    
                    
                    if ( tabBarController.selectedIndex == 0 ){
                        if let homeNav = tabBarController.viewControllers?.first as? UINavigationController {
                            homeNav.popToRootViewController(animated: true)
                            if let home = homeNav.viewControllers.first as? HomeViewController {
                                if let cat = Globals.leftMeneCatVod.first?.id {
//                                    home.changeHomeDataCategory(catId: cat)
                                }
                            }
                        }
                    }
                    
                    return false
                }
            }
            
            UIView.transition(from: fr.view, to: to.view, duration: 0.35, options: .transitionCrossDissolve) { completion in
                
            }
        }
        return true
    }
}
