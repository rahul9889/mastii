//
//  SeasionCarbonkitViewController.swift
//  altb
//
//  Created by Gaurav Tiwari on 26/05/23.
//

import UIKit
import CarbonKit

class SeasionCarbonkitViewController: UIViewController, CarbonTabSwipeNavigationDelegate {
    // MARK: Override methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        let menuArray = Globals.appConfig?.App.first?.menu
        if let downloadMenu = menuArray?.first(where: { $0 .type == "download" }) {

            print(downloadMenu.name)
            self.navigationItem.titleView = Utils.navigationTitle(title: downloadMenu.name)
        } else {
            print("No download menu found.")
        }
      self.getDownloadList()
    }

    
    @objc func getDownloadList() {

        let items = ["Shows", "Movies", "Comedy"]
        DispatchQueue.main.async {
            let carbonTabSwipeNavigation = CarbonTabSwipeNavigation(items: items, delegate: self)
            carbonTabSwipeNavigation.toolbar.isTranslucent = false
            carbonTabSwipeNavigation.setIndicatorColor(.red)
            carbonTabSwipeNavigation.setNormalColor(.lightGray, font: UIFont(name: "GothamHTF-Medium", size: 18) ?? UIFont.systemFont(ofSize: 18))
            carbonTabSwipeNavigation.setSelectedColor(.white, font: UIFont(name: "GothamHTF-Medium", size: 18) ?? UIFont.systemFont(ofSize: 18))
            carbonTabSwipeNavigation.toolbar.tintColor = .black
            carbonTabSwipeNavigation.toolbar.backgroundColor = .black
            carbonTabSwipeNavigation.toolbar.barTintColor = .black
            carbonTabSwipeNavigation.setTabExtraWidth(CGFloat(45))
            carbonTabSwipeNavigation.insert(intoRootViewController: self)
        }
        
    }
    
    @IBAction func backButtonPressed(_ button : UIBarButtonItem) {
        
        (self.tabBarController as? CustomTabBarController)!.selectHome()
    }

    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, viewControllerAt index: UInt) -> UIViewController {
        let downloadController = storyboard?.instantiateViewController(withIdentifier: "DownloadsViewController") as! DownloadsViewController
        downloadController.selectedTab = Int(index)
        print("swape to index",index)
     return downloadController
    }
    
    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, willMoveAt index: UInt) {
        let downloadController = storyboard?.instantiateViewController(withIdentifier: "DownloadsViewController") as! DownloadsViewController
        downloadController.selectedTab = Int(index)
    }
}
