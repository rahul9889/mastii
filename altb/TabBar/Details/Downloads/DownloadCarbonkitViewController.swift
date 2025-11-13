//
//  DownloadCarbonkitViewController.swift
//  altb
//
//  Created by Gaurav Tiwari on 15/05/23.
//

import UIKit
import CarbonKit
protocol DownloadCarbonkitDelegate:AnyObject {
    func changeTab(to index:Int)
}
class DownloadCarbonkitViewController: UIViewController, CarbonTabSwipeNavigationDelegate {
    weak var delegate:DownloadCarbonkitDelegate?
   // var categoryList: [ModelWatchListCategory]?
    var isformpush : Bool = false
    static var shared: DownloadsViewController?

    // MARK: Override methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
    //    self.navigationItem.titleView = Utils.navigationTitle(title: "Downloads")
        let menuArray = Globals.appConfig?.App.first?.menu
        if let downloadMenu = menuArray?.first(where: { $0 .type == "download" }) {

            print(downloadMenu.name)
            self.navigationItem.titleView = Utils.navigationTitle(title: downloadMenu.name)
        } else {
            print("No download menu found.")
        }
      self.getDownloadList()

        // or carbonTabSwipeNavigation.insertIntoRootViewController(self, andTargetView: yourView)
    }
    func style(){
//        UINavigationBar.appearance().backgroundColor = UIColor.greenColor()
//        carbonTabSwipeNavigation
//        carbonTabSwipeNavigation.setIndicatorColor(.white)
//        carbonTabSwipeNavigation.setTabExtraWidth(0)
    }
    
    @objc func getDownloadList() {

        let items = ["Shows", "Movies"/*, "Comedy"*/]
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
        Globals.noNetworkPopUpBool = false
        DownloadsViewController.shared?.backButton()
    }

    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, viewControllerAt index: UInt) -> UIViewController {
        let downloadController = storyboard?.instantiateViewController(withIdentifier: "DownloadsViewController") as! DownloadsViewController
        downloadController.selectedTab = Int(index)
        downloadController.isfromPush = isformpush
        downloadController.customTabbarController = self.tabBarController
     //   watchListController.changeTab(to: Int(index), category: self.categoryList)
        print("swape to index",index)
     return downloadController
    }
    
    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, willMoveAt index: UInt) {
        let downloadController = storyboard?.instantiateViewController(withIdentifier: "DownloadsViewController") as! DownloadsViewController
        downloadController.isfromPush = isformpush
        downloadController.selectedTab = Int(index)
        downloadController.customTabbarController = self.tabBarController
    }
}
