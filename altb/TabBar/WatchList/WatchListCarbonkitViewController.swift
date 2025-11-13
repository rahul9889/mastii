//
//  WatchListCarbonkitViewController.swift
//  altb
//
//  Created by Multi TV on 11/05/23.
//

import UIKit
import CarbonKit
//protocol CarbonkitDelegate:AnyObject {
//    func changeTab(to index:Int,category: [ModelWatchListCategory]?)
//}
class WatchListCarbonkitViewController: UIViewController, CarbonTabSwipeNavigationDelegate {
  //  weak var delegate:CarbonkitDelegate?
    var categoryList: [ModelWatchListCategory]?

    // MARK: Override methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "Watchlist")

      self.getWatchList()

        // or carbonTabSwipeNavigation.insertIntoRootViewController(self, andTargetView: yourView)
    }
    func style(){
//        UINavigationBar.appearance().backgroundColor = UIColor.greenColor()
//        carbonTabSwipeNavigation
//        carbonTabSwipeNavigation.setIndicatorColor(.white)
//        carbonTabSwipeNavigation.setTabExtraWidth(0)
    }
    
    @objc func getWatchList() {
        DispatchQueue.main.async {
          //  self.topMenuBG.isHidden = true
            if Network.reachability?.status == .unreachable
            {
//                let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//                alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//                self.present(alert, animated: true, completion: nil)
                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
               // vc.modalPresentationStyle = .fullScreen
                vc.viewController = self
               self.present(vc, animated: true)
                return
            }
           // self.indictaor.startAnimating()
        }
        if let userId = Globals.loggedInUser?.id {
            HomeRequest().getWatchlistData(reAuthorizeForExpiredToken: true, userId: "\(userId)", type : "watchlist") { response, message in

                if let res = response as? ModelWatchList {
                    self.categoryList = res.category
                    let items = self.categoryList?.compactMap {($0.title)}
                    DispatchQueue.main.async {
                        let carbonTabSwipeNavigation = CarbonTabSwipeNavigation(items: items, delegate: self)
                        carbonTabSwipeNavigation.toolbar.isTranslucent = false
                        carbonTabSwipeNavigation.setIndicatorColor(.red)
                        carbonTabSwipeNavigation.setTabExtraWidth(CGFloat(40))

                        carbonTabSwipeNavigation.setNormalColor(.lightGray, font: UIFont(name: "GothamHTF-Medium", size: 18) ?? UIFont.systemFont(ofSize: 18))
                        
                        carbonTabSwipeNavigation.setSelectedColor(.white, font: UIFont(name: "GothamHTF-Medium", size: 18) ?? UIFont.systemFont(ofSize: 18))
                        carbonTabSwipeNavigation.toolbar.tintColor = .black
                        carbonTabSwipeNavigation.toolbar.backgroundColor = .black
                        carbonTabSwipeNavigation.toolbar.barTintColor = .black
                        carbonTabSwipeNavigation.insert(intoRootViewController: self)
                    }
                }
            }
        }
    }
    
    @IBAction func backButtonPressed(_ button : UIBarButtonItem) {
        
        (self.tabBarController as? CustomTabBarController)!.selectHome()
    }

    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, viewControllerAt index: UInt) -> UIViewController {
        let watchListController = storyboard?.instantiateViewController(withIdentifier: "WatchListViewController") as! WatchListViewController
        watchListController.selectedTab = Int(index)
        watchListController.changeTab(to: Int(index), category: self.categoryList, continueCategory: nil)
        print("swape to index",index)
     return watchListController
    }
    
    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, willMoveAt index: UInt) {
        let watchListController = storyboard?.instantiateViewController(withIdentifier: "WatchListViewController") as! WatchListViewController
        watchListController.selectedTab = Int(index)
    }
}
