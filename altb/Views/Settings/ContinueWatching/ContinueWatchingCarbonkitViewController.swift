//
//  ContinueWatchingCarbonkitViewController.swift
//  altb
//
//  Created by Multi TV on 16/05/23.
//

import UIKit
import CarbonKit

protocol ContinueWatchCarbonkitDelegate:AnyObject {
    func changeTab(to index:Int,category: [ModelWatchListCategory]?)
}
class ContinueWatchingCarbonkitViewController: UIViewController, CarbonTabSwipeNavigationDelegate {
    weak var delegate:ContinueWatchCarbonkitDelegate?
    var categoryList: [ModelWatchListCategory]?
    var contentList: [ModelContentRecommended]?
    var continuecategoryList: [ModelLeftMenuResultCatVod]?

    // MARK: Override methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "Continue Watching")

      self.getWatchList()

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
                //vc.modalPresentationStyle = .fullScreen
                vc.viewController = self
                    self.present(vc, animated: true)
                return
            }
           // self.indictaor.startAnimating()
        }
      //  let items = ["Shows","Movies","Comedy","Music Video"];
        
        let menues = Globals.leftMeneCatVod.filter { $0.name.uppercased() != "PREMIUM" }
        let menueList = menues.filter { $0.name != "Home" }
        continuecategoryList = menueList
//        let items = menueList.compactMap {($0.name)}
        if let userId = Globals.loggedInUser?.id {
            HomeRequest().getWatchlistData(reAuthorizeForExpiredToken: true, userId: "\(userId)", type : "watching") { [self] response, message in
                if let res = response as? ModelWatchList {
                    self.categoryList = res.category
                    self.contentList = res.content
                    let items = self.categoryList?.compactMap {($0.title)}
                    
                    if categoryList!.count != 0 {
                        let items = self.categoryList?.compactMap {($0.title)}
                        DispatchQueue.main.async {
                            let carbonTabSwipeNavigation = CarbonTabSwipeNavigation(items: items, delegate: self)
                            carbonTabSwipeNavigation.toolbar.isTranslucent = false
                            carbonTabSwipeNavigation.setIndicatorColor(.red)
                            if items?.count == 2 {
                                carbonTabSwipeNavigation.setTabExtraWidth(110)
                            }else if items?.count == 3 {
                                carbonTabSwipeNavigation.setTabExtraWidth(45)
                            }else{
                                carbonTabSwipeNavigation.setTabExtraWidth(0)
                            }
                            carbonTabSwipeNavigation.setNormalColor(.lightGray, font: UIFont(name: "GothamHTF-Medium", size: 18) ?? UIFont.systemFont(ofSize: 18))
                            
                            carbonTabSwipeNavigation.setSelectedColor(.white, font: UIFont(name: "GothamHTF-Medium", size: 18) ?? UIFont.systemFont(ofSize: 18))
                            carbonTabSwipeNavigation.toolbar.tintColor = .black
                            carbonTabSwipeNavigation.toolbar.backgroundColor = .black
                            carbonTabSwipeNavigation.toolbar.barTintColor = .black
                            carbonTabSwipeNavigation.insert(intoRootViewController: self)
                        }
                    }else{
//                        let items = self.categoryList?.compactMap {($0.title)}
//                        DispatchQueue.main.async {
//                            let carbonTabSwipeNavigation = CarbonTabSwipeNavigation(items: items, delegate: self)
//                            carbonTabSwipeNavigation.toolbar.isTranslucent = false
//                            carbonTabSwipeNavigation.setIndicatorColor(.red)
//                            if items.count == 2 {
//                                carbonTabSwipeNavigation.setTabExtraWidth(110)
//                            }else if items.count == 3 {
//                                carbonTabSwipeNavigation.setTabExtraWidth(45)
//                            }else{
//                                carbonTabSwipeNavigation.setTabExtraWidth(0)
//                            }
//                            carbonTabSwipeNavigation.setNormalColor(.lightGray, font: UIFont(name: "GothamHTF-Medium", size: 18) ?? UIFont.systemFont(ofSize: 18))
//                            
//                            carbonTabSwipeNavigation.setSelectedColor(.white, font: UIFont(name: "GothamHTF-Medium", size: 18) ?? UIFont.systemFont(ofSize: 18))
//                            carbonTabSwipeNavigation.toolbar.tintColor = .black
//                            carbonTabSwipeNavigation.toolbar.backgroundColor = .black
//                            carbonTabSwipeNavigation.toolbar.barTintColor = .black
//                            carbonTabSwipeNavigation.insert(intoRootViewController: self)
//                        }
                    }
                }
            }
        }
    }
    
    @IBAction func backButtonPressed(_ button : UIBarButtonItem) {
        
        (self.tabBarController as? CustomTabBarController)!.selectHome()
    }
    
    //MARK: This is last code
//    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, viewControllerAt index: UInt) -> UIViewController {
//        let vc = storyboard?.instantiateViewController(withIdentifier: "WatchListViewController") as! WatchListViewController
//        vc.isCommingFrom = "continue_watching"
//        vc.selectedTab = Int(index)
//        vc.continuecategoryList = continuecategoryList?[Int(index)]
//        vc.changeTab(to: Int(index), category: self.categoryList, continueCategory: continuecategoryList?[Int(index)])
//        print("swape to index",index)
//     return vc
//    }
    
    //MARK: This is new code because of crash
    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, viewControllerAt index: UInt) -> UIViewController {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "WatchListViewController") as? WatchListViewController else {
            fatalError("WatchListViewController not found")
        }
        vc.isCommingFrom = "continue_watching"
        vc.selectedTab = Int(index)
        if let continuecategoryList = continuecategoryList, continuecategoryList.indices.contains(Int(index)) {
            vc.continuecategoryList = continuecategoryList[Int(index)]
        } else {
            print("Invalid index for continuecategoryList: \(index)")
            vc.continuecategoryList = nil
        }
        if categoryList!.indices.contains(Int(index)) {
            vc.changeTab(to: Int(index), category: categoryList, continueCategory: vc.continuecategoryList)
        } else {
            print("Invalid index for categoryList: \(index)")
        }
        print("swipe to index", index)
        return vc
    }
    
    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, willMoveAt index: UInt) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "WatchListViewController") as! WatchListViewController
        vc.isCommingFrom = "continue_watching"
        vc.selectedTab = Int(index)
    }
}
