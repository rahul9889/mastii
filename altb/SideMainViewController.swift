//
//  SideMainViewController.swift
//  altb
//
//  Created by Raju Panwar on 28/09/22.
//

import SafariServices
import UIKit


class SideMainViewController: UIViewController {
    private var sideMenuViewController: SideMenuViewController!
    private var sideMenuShadowView: UIView!
//    private var sideMenuRevealWidth: CGFloat = 260
    private var sideMenuRevealWidth: CGFloat = isPad ? UIScreen.main.bounds.width * 0.8 : UIScreen.main.bounds.width * 0.8
    private let paddingForRotation: CGFloat = 150
    private var isExpanded: Bool = false
    private var draggingIsEnabled: Bool = false
    private var panBaseLocation: CGFloat = 0.0
    
    // Expand/Collapse the side menu by changing trailing's constant
    private var sideMenuTrailingConstraint: NSLayoutConstraint!

    private var revealSideMenuOnTop: Bool = true
    
    var gestureEnabled: Bool = false
    
    var homeViewController : UIViewController?

    var premiumViewController : UIViewController?

    override func viewDidLoad() {
        super.viewDidLoad()
//        self.view.backgroundColor = #colorLiteral(red: 0.737254902, green: 0.1294117647, blue: 0.2941176471, alpha: 1)
        // Navigation Bar Appearance
        self.setNavBarAppearance(tintColor: .white, barColor: .black)
        
        self.setNavBarAppearance(tintColor: .systemOrange, barColor: .black)
        //self.setNavBarAppearance(tintColor: .white, barColor: UIColor(#colorLiteral(red: 10/255, green: 10/255, blue: 10/255, alpha: 0.3)))
        
//        self.setNavBarAppearance(tintColor: .white, barColor: UIColor.clear)

        // Shadow Background View
        self.sideMenuShadowView = UIView(frame: self.view.bounds)
        self.sideMenuShadowView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.sideMenuShadowView.backgroundColor = .black
        self.sideMenuShadowView.alpha = 0.0
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(TapGestureRecognizer))
        tapGestureRecognizer.numberOfTapsRequired = 1
        tapGestureRecognizer.delegate = self
        self.sideMenuShadowView.addGestureRecognizer(tapGestureRecognizer)
        if self.revealSideMenuOnTop {
            view.insertSubview(self.sideMenuShadowView, at: 1)
        }

        // Side Menu
        let storyboard = UIStoryboard(name: "SideMenu", bundle: Bundle.main)
        self.sideMenuViewController = storyboard.instantiateViewController(withIdentifier: "SideMenuID") as? SideMenuViewController
        self.sideMenuViewController.defaultHighlightedCell = 0 // Default Highlighted Cell
        self.sideMenuViewController.delegate = self
        view.insertSubview(self.sideMenuViewController!.view, at: self.revealSideMenuOnTop ? 2 : 0)
        addChild(self.sideMenuViewController!)
        self.sideMenuViewController!.didMove(toParent: self)

        // Side Menu AutoLayout

        self.sideMenuViewController.view.translatesAutoresizingMaskIntoConstraints = false

        if self.revealSideMenuOnTop {
            self.sideMenuTrailingConstraint = self.sideMenuViewController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: -self.sideMenuRevealWidth - self.paddingForRotation)
            self.sideMenuTrailingConstraint.isActive = true
        }
        NSLayoutConstraint.activate([
            self.sideMenuViewController.view.widthAnchor.constraint(equalToConstant: self.sideMenuRevealWidth),
            self.sideMenuViewController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            self.sideMenuViewController.view.topAnchor.constraint(equalTo: view.topAnchor)
        ])

        // Side Menu Gestures
        let panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture))
        panGestureRecognizer.delegate = self
        view.addGestureRecognizer(panGestureRecognizer)

        // Default Main View Controller
        showViewHomeController(viewController: CustomTabBarController.self, storyboardId: "HomeNavID")
    }

    func setNavBarAppearance(tintColor: UIColor, barColor: UIColor) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = barColor
        appearance.titleTextAttributes = [.foregroundColor: tintColor]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().isTranslucent = true
        UINavigationBar.appearance().tintColor = tintColor
    }

    // Keep the state of the side menu (expanded or collapse) in rotation
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate { _ in
            if self.revealSideMenuOnTop {
                self.sideMenuTrailingConstraint.constant = self.isExpanded ? 0 : (-self.sideMenuRevealWidth - self.paddingForRotation)
            }
        }
    }

    func animateShadow(targetPosition: CGFloat) {
        UIView.animate(withDuration: 0.5) {
            // When targetPosition is 0, which means side menu is expanded, the shadow opacity is 0.6
            self.sideMenuShadowView.alpha = (targetPosition == 0) ? 0.6 : 0.0
        }
    }

    // Call this Button Action from the View Controller you want to Expand/Collapse when you tap a button
    @IBAction open func revealSideMenu() {
        Globals.cellAutoPlaying?.pauseAutoPlay()
        self.sideMenuState(expanded: self.isExpanded ? false : true)
    }

    func sideMenuState(expanded: Bool) {
        if expanded {
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "refreshLeftMenuNotification"), object: nil)

            self.animateSideMenu(targetPosition: self.revealSideMenuOnTop ? 0 : self.sideMenuRevealWidth) { _ in
                self.isExpanded = true
            }
            // Animate Shadow (Fade In)
            UIView.animate(withDuration: 0.5) { self.sideMenuShadowView.alpha = 0.6 }
        }
        else {
            self.animateSideMenu(targetPosition: self.revealSideMenuOnTop ? (-self.sideMenuRevealWidth - self.paddingForRotation) : 0) { _ in
                self.isExpanded = false
            }
            // Animate Shadow (Fade Out)
            UIView.animate(withDuration: 0.5) { self.sideMenuShadowView.alpha = 0.0 }
        }
    }
    
    func animateSideMenu(targetPosition: CGFloat, completion: @escaping (Bool) -> ()) {
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 1.0, initialSpringVelocity: 0, options: .layoutSubviews, animations: {
            if self.revealSideMenuOnTop {
                self.sideMenuTrailingConstraint.constant = targetPosition
                self.view.layoutIfNeeded()
            }
            else {
                self.view.subviews[1].frame.origin.x = targetPosition
            }
        }, completion: completion)
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
}

extension SideMainViewController: SideMenuViewControllerDelegate {
    
    func selectedCell(_ title: String, catId : String) {
                        
        if let id = Int(catId) {
            if id == 0 {
                self.sideMenuState(expanded: false)
                return
            }
        }
        switch title.uppercased() {
        
        case "HOME":
            // home
            if !Globals.isloggedIn{
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }
            if let home = homeViewController as? HomeViewController {
//                (home.tabBarController as? CustomTabBarController)!.selectHome()
                (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0

                home.changeHomeDataCategory(catId: catId)
                self.sideMenuState(expanded: false)
            }
        case "SHOWS":
            // Shows
            if !Globals.isloggedIn{
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }
            if let home = homeViewController as? HomeViewController {
                (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0

                home.changeHomeDataCategory(catId: catId)
                self.sideMenuState(expanded: false)
            }
//            SceneDelegate.getSceneDelegate().showDashboard()
        case "MOVIES":
            // Movie
            if !Globals.isloggedIn{
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }
            if let home = homeViewController as? HomeViewController {
//                (home.tabBarController as? CustomTabBarController)!.selectHome()
                (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0

                home.changeHomeDataCategory(catId: catId)
                self.sideMenuState(expanded: false)
            }
        case "COMEDY":
            // Comedy
            if !Globals.isloggedIn{
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }
            if let home = homeViewController as? HomeViewController {
//                (home.tabBarController as? CustomTabBarController)!.selectHome()
                (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0

                home.changeHomeDataCategory(catId: catId)
                self.sideMenuState(expanded: false)
            }
        case "MUSIC VIDEOS":
            // Music video
            if !Globals.isloggedIn{
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }
            if let home = homeViewController as? HomeViewController {
//                (home.tabBarController as? CustomTabBarController)!.selectHome()
                (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0

                home.changeHomeDataCategory(catId: catId)
                self.sideMenuState(expanded: false)
            }
        case "NEWS":
            // News
            if !Globals.isloggedIn{
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }
            if let home = homeViewController as? HomeViewController {
//                (home.tabBarController as? CustomTabBarController)!.selectHome()
                (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0

                home.changeHomeDataCategory(catId: catId)
                self.sideMenuState(expanded: false)
            }
        case "PREMIUM":
            if !Globals.isloggedIn{
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }
            if Utils.checkUserVaildity() {
                if  Utils.checkUserSubscribeVaildityPush(viewController: self)
                {
                    if let premium = premiumViewController as? PremiumViewController {
                        (premium.tabBarController as? CustomTabBarController)!.selectPremium()
                        premium.changeHomeDataCategory(catId: catId)
                        self.sideMenuState(expanded: false)
                    }
                }
            }
        case "SUBSCRIPTION" :
            let story = UIStoryboard(name: "SideMenu", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "SubscriptionController")
            moveToSideMenuOption(screen : screen)
        case "SUBSCRIBE":
            // Subscription
            let story = UIStoryboard(name: "Login", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController")
            moveToSideMenuOption(screen : screen)
        case "NOTIFICATIONS":
            // Notifications
            let story = UIStoryboard(name: "SideMenu", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "NotificationController")
            moveToSideMenuOption(screen : screen)
        case "DOWNLOADS":
            // Downloads
            if let home = homeViewController as? HomeViewController {
                home.tabBarController?.selectedIndex = 3
            }
        case "SETTINGS":
            // Settings
            let story = UIStoryboard(name: "Settings", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "SettingsViewController") as? SettingsViewController
            screen?.isShowAccount = (catId == "-2") ? true : false
            moveToSideMenuOption(screen : screen!)
        case "FAQS/CONTACT US":
            // Contact Us
            let story = UIStoryboard(name: "SideMenu", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "ContactUsViewController")
            moveToSideMenuOption(screen : screen)
        case "ABOUT":
            let story = UIStoryboard(name: "SideMenu", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "AboutViewController")
            moveToSideMenuOption(screen : screen)
        case "LOGIN":
            let story = UIStoryboard(name: "Login", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "SignInViewController")
            moveToSideMenuOption(screen : screen)
        default:
            break
        }

        // Collapse side menu with animation
        DispatchQueue.main.async { self.sideMenuState(expanded: false) }
    }
    
    //MARK: Comment the above function and uncomment the below function for manage category wise and all the code related to this 
//    func selectedCell(_ title: String, catId : String, selectedCell category_type: String) {
//        
//        if let id = Int(catId) {
//            if id == 0 {
//                self.sideMenuState(expanded: false)
//                return
//            }
//        }
//        
//        if category_type != ""{
//            switch category_type.uppercased() {
//            case "DEFAULT":
//                //            if !Globals.isloggedIn{
//                //                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
//                //            }
//                if let home = homeViewController as? HomeViewController {
//                    //                (home.tabBarController as? CustomTabBarController)!.selectHome()
//                    (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0
//                    
//                    home.changeHomeDataCategory(catId: catId)
//                    self.sideMenuState(expanded: false)
//                }
//            case "HOME":
//                //            if !Globals.isloggedIn{
//                //                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
//                //            }
//                if let home = homeViewController as? HomeViewController {
//                    //                (home.tabBarController as? CustomTabBarController)!.selectHome()
//                    (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0
//                    
//                    home.changeHomeDataCategory(catId: catId)
//                    self.sideMenuState(expanded: false)
//                }
//            case "SHOWS":
//                // Shows
//                //            if !Globals.isloggedIn{
//                //                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
//                //            }
//                if let home = homeViewController as? HomeViewController {
//                    (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0
//                    
//                    home.changeHomeDataCategory(catId: catId)
//                    self.sideMenuState(expanded: false)
//                }
//            case "MOVIES":
//                // Movie
//                if !Globals.isloggedIn{
//                    UserDefaults.standard.set(false, forKey: "isAgeGroup18")
//                }
//                if let home = homeViewController as? HomeViewController {
//                    //                (home.tabBarController as? CustomTabBarController)!.selectHome()
//                    (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0
//                    
//                    home.changeHomeDataCategory(catId: catId)
//                    self.sideMenuState(expanded: false)
//                }
//            case "EPG":
//                let story = UIStoryboard(name: "EPG", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "EPGViewController")
//                moveToSideMenuOption(screen : screen)
//            case "LIST":
//                if let home = homeViewController as? HomeViewController {
//                    //               (home.tabBarController as? CustomTabBarController)!.selectHome()
//                    (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0
//                    home.changeHomeDataCategory(catId: catId)
//                    self.sideMenuState(expanded: false)
//                }
//                
//                
//            default:
//                //            if !Globals.isloggedIn{
//                //                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
//                //            }
//                if let home = homeViewController as? HomeViewController {
//                    //                (home.tabBarController as? CustomTabBarController)!.selectHome()
//                    (home.tabBarController as? CustomTabBarController)?.selectedIndex = 0
//                    
//                    home.changeHomeDataCategory(catId: catId)
//                    self.sideMenuState(expanded: false)
//                }
//            }
//        }
//        else{
//            
//            switch title.uppercased() {
//                
//            case "SUBSCRIPTION" :
//                let story = UIStoryboard(name: "SideMenu", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "SubscriptionController")
//                moveToSideMenuOption(screen : screen)
//            case "SUBSCRIBE":
//                // Subscription
//                let story = UIStoryboard(name: "Login", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController")
//                moveToSideMenuOption(screen : screen)
//            case "NOTIFICATIONS":
//                // Notifications
//                let story = UIStoryboard(name: "SideMenu", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "NotificationController")
//                moveToSideMenuOption(screen : screen)
//            case "NOTIFICATION":
//                // Notifications
//                let story = UIStoryboard(name: "SideMenu", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "NotificationController")
//                moveToSideMenuOption(screen : screen)
//            case "DOWNLOADS":
//                // Downloads
//                if let home = homeViewController as? HomeViewController {
//                    home.tabBarController?.selectedIndex = 3
//                }
//            case "DOWNLOAD":
//                // Downloads
//                if let home = homeViewController as? HomeViewController {
//                    home.tabBarController?.selectedIndex = 3
//                }
//            case "SETTINGS":
//                // Settings
//                let story = UIStoryboard(name: "Settings", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "SettingsViewController") as? SettingsViewController
//                screen?.isShowAccount = (catId == "-2") ? true : false
//                moveToSideMenuOption(screen : screen!)
//            case "SETTING":
//                // Settings
//                let story = UIStoryboard(name: "Settings", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "SettingsViewController") as? SettingsViewController
//                screen?.isShowAccount = (catId == "-2") ? true : false
//                moveToSideMenuOption(screen : screen!)
//            case "FAQS/CONTACT US":
//                // Contact Us
//                let story = UIStoryboard(name: "SideMenu", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "ContactUsViewController")
//                moveToSideMenuOption(screen : screen)
//            case "FAQ/CONTACT US":
//                // Contact Us
//                let story = UIStoryboard(name: "SideMenu", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "ContactUsViewController")
//                moveToSideMenuOption(screen : screen)
//            case "ABOUT":
//                let story = UIStoryboard(name: "SideMenu", bundle: nil)
//                let screen = story.instantiateViewController(withIdentifier: "AboutViewController")
//                moveToSideMenuOption(screen : screen)
//            default:
//                break
//            }
//        }
//        
//        
//
//        // Collapse side menu with animation
//        DispatchQueue.main.async { self.sideMenuState(expanded: false) }
//    }
    
    
    func moveToSideMenuOption(screen : UIViewController) {
        
//        if let home = homeViewController as? HomeViewController {
//            DispatchQueue.main.async {
//                screen.tabBarController?.tabBar.isHidden = true
//            }
//            home.navigationController?.pushViewController(screen, animated: true)
//        }
        
        var tabbar = self.tabBarController
        if tabbar == nil {
            tabbar = homeViewController?.tabBarController
        }
        if tabbar == nil {
            tabbar = premiumViewController?.tabBarController
        }
        
        if tabbar?.selectedIndex == 0 {

            if let home = homeViewController as? HomeViewController {
                home.navigationController?.pushViewController(screen, animated: true)
            }
        }
        else if let premium = premiumViewController as? PremiumViewController {
            premium.navigationController?.pushViewController(screen, animated: true)
        }
    }
    
    func showViewHomeController<T: UIViewController>(viewController: T.Type, storyboardId: String) -> () {
        // Remove the previous View
        for subview in view.subviews {
            if subview.tag == 99 {
                subview.removeFromSuperview()
            }
        }
        let storyboard = UIStoryboard(name: "Home", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: storyboardId) as! T
        vc.view.tag = 99
        view.insertSubview(vc.view, at: self.revealSideMenuOnTop ? 0 : 1)
        addChild(vc)
        DispatchQueue.main.async {
            vc.view.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                vc.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
                vc.view.topAnchor.constraint(equalTo: self.view.topAnchor),
                vc.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
                vc.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor)
            ])
        }
        if !self.revealSideMenuOnTop {
            if isExpanded {
                vc.view.frame.origin.x = self.sideMenuRevealWidth
            }
            if self.sideMenuShadowView != nil {
                vc.view.addSubview(self.sideMenuShadowView)
            }
        }
        
        if let tabBarController = vc as? UITabBarController {
            
            if let firstNav = tabBarController.viewControllers![0] as? UINavigationController {
                
                if let home = firstNav.viewControllers.first {
                    
                    homeViewController = home
                    Globals.homeViewController = home
                    print("first view controller - \(homeViewController)")
                }
            }
            
            if let thridNav = tabBarController.viewControllers![2] as? UINavigationController {
                
                if let premium = thridNav.viewControllers.first {
                    
                    premiumViewController = premium
                    print("first view controller - \(premiumViewController)")
                }
            }
        }
        vc.didMove(toParent: self)
    }
    
    func showViewSettingsController<T: UIViewController>(viewController: T.Type, storyboardId: String) -> () {
        // Remove the previous View
        for subview in view.subviews {
            if subview.tag == 99 {
                subview.removeFromSuperview()
            }
        }
        let storyboard = UIStoryboard(name: "Settings", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: storyboardId) as! T
        vc.view.tag = 99
        view.insertSubview(vc.view, at: self.revealSideMenuOnTop ? 0 : 1)
        addChild(vc)
        DispatchQueue.main.async {
            vc.view.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                vc.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
                vc.view.topAnchor.constraint(equalTo: self.view.topAnchor),
                vc.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
                vc.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor)
            ])
        }
        if !self.revealSideMenuOnTop {
            if isExpanded {
                vc.view.frame.origin.x = self.sideMenuRevealWidth
            }
            if self.sideMenuShadowView != nil {
                vc.view.addSubview(self.sideMenuShadowView)
            }
        }
        vc.didMove(toParent: self)
    }

    func showViewController<T: UIViewController>(viewController: T.Type, storyboardId: String) -> () {
        // Remove the previous View
                for subview in view.subviews {
            if subview.tag == 99 {
                subview.removeFromSuperview()
            }
        }
        let storyboard = UIStoryboard(name: "SideMenu", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: storyboardId) as! T
        vc.view.tag = 99
        view.insertSubview(vc.view, at: self.revealSideMenuOnTop ? 0 : 1)
        addChild(vc)
        DispatchQueue.main.async {
            vc.view.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                vc.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
                vc.view.topAnchor.constraint(equalTo: self.view.topAnchor),
                vc.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
                vc.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor)
            ])
        }
        if !self.revealSideMenuOnTop {
            if isExpanded {
                vc.view.frame.origin.x = self.sideMenuRevealWidth
            }
            if self.sideMenuShadowView != nil {
                vc.view.addSubview(self.sideMenuShadowView)
            }
        }
        vc.didMove(toParent: self)
    }
    
}


extension SideMainViewController: UIGestureRecognizerDelegate {
    @objc func TapGestureRecognizer(sender: UITapGestureRecognizer) {
        if sender.state == .ended {
            if self.isExpanded {
                self.sideMenuState(expanded: false)
            }
        }
    }

    // Close side menu when you tap on the shadow background view
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if (touch.view?.isDescendant(of: self.sideMenuViewController.view))! {
            return false
        }
        return true
    }
    
    // Dragging Side Menu
    @objc private func handlePanGesture(sender: UIPanGestureRecognizer) {
        
        guard gestureEnabled == true else { return }

        let position: CGFloat = sender.translation(in: self.view).x
        let velocity: CGFloat = sender.velocity(in: self.view).x

        switch sender.state {
        case .began:

            // If the user tries to expand the menu more than the reveal width, then cancel the pan gesture
            if velocity > 0, self.isExpanded {
                sender.state = .cancelled
            }

            // If the user swipes right but the side menu hasn't expanded yet, enable dragging
            if velocity > 0, !self.isExpanded {
                self.draggingIsEnabled = true
            }
            // If user swipes left and the side menu is already expanded, enable dragging
            else if velocity < 0, self.isExpanded {
                self.draggingIsEnabled = true
            }

            if self.draggingIsEnabled {
                // If swipe is fast, Expand/Collapse the side menu with animation instead of dragging
                let velocityThreshold: CGFloat = 550
                if abs(velocity) > velocityThreshold {
                    self.sideMenuState(expanded: self.isExpanded ? false : true)
                    self.draggingIsEnabled = false
                    return
                }

                if self.revealSideMenuOnTop {
                    self.panBaseLocation = 0.0
                    if self.isExpanded {
                        self.panBaseLocation = self.sideMenuRevealWidth
                    }
                }
            }

        case .changed:

            // Expand/Collapse side menu while dragging
            if self.draggingIsEnabled {
                if self.revealSideMenuOnTop {
                    // Show/Hide shadow background view while dragging
                    let xLocation: CGFloat = self.panBaseLocation + position
                    let percentage = (xLocation * 150 / self.sideMenuRevealWidth) / self.sideMenuRevealWidth

                    let alpha = percentage >= 0.6 ? 0.6 : percentage
                    self.sideMenuShadowView.alpha = alpha

                    // Move side menu while dragging
                    if xLocation <= self.sideMenuRevealWidth {
                        self.sideMenuTrailingConstraint.constant = xLocation - self.sideMenuRevealWidth
                    }
                }
                else {
                    if let recogView = sender.view?.subviews[1] {
                        // Show/Hide shadow background view while dragging
                        let percentage = (recogView.frame.origin.x * 150 / self.sideMenuRevealWidth) / self.sideMenuRevealWidth

                        let alpha = percentage >= 0.6 ? 0.6 : percentage
                        self.sideMenuShadowView.alpha = alpha

                        // Move side menu while dragging
                        if recogView.frame.origin.x <= self.sideMenuRevealWidth, recogView.frame.origin.x >= 0 {
                            recogView.frame.origin.x = recogView.frame.origin.x + position
                            sender.setTranslation(CGPoint.zero, in: view)
                        }
                    }
                }
            }
        case .ended:
            self.draggingIsEnabled = false
            // If the side menu is half Open/Close, then Expand/Collapse with animation
            if self.revealSideMenuOnTop {
                let movedMoreThanHalf = self.sideMenuTrailingConstraint.constant > -(self.sideMenuRevealWidth * 0.5)
                self.sideMenuState(expanded: movedMoreThanHalf)
            }
            else {
                if let recogView = sender.view?.subviews[1] {
                    let movedMoreThanHalf = recogView.frame.origin.x > self.sideMenuRevealWidth * 0.5
                    self.sideMenuState(expanded: movedMoreThanHalf)
                }
            }
        default:
            break
        }
    }
}

extension UIViewController {
    
    // With this extension you can access the SideMainViewController from the child view controllers.
    func revealViewController() -> SideMainViewController? {
        var viewController: UIViewController? = self
        
        if viewController != nil && viewController is SideMainViewController {
            return viewController! as? SideMainViewController
        }
        while (!(viewController is SideMainViewController) && viewController?.parent != nil) {
            viewController = viewController?.parent
        }
        if viewController is SideMainViewController {
            return viewController as? SideMainViewController
        }
        return nil
    }
}
