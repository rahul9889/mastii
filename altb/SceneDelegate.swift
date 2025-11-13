//
//  SceneDelegate.swift
//  altb
//
//  Created by Raju Panwar on 28/09/22.
//

import UIKit
import YouboraLib
import YouboraAVPlayerAdapter
////import GoogleCast

var deviceHasNotch = false /// outside any class

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

	var window: UIWindow?
  //  private var sessionManager: GCKSessionManager!
    private var sharedContainer : UserDefaults?

//    required init?(coder: NSCoder) {
//      super.init(coder: coder)
//      sessionManager = GCKCastContext.sharedInstance().sessionManager
//    }
    
	func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
		// Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
		// If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
		// This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        
        deviceHasNotch = window?.safeAreaInsets.bottom ?? 0 > 0
        
		guard let _ = (scene as? UIWindowScene) else { return }
        if let userActivity = connectionOptions.userActivities.first ?? session.stateRestorationActivity,
               userActivity.activityType == NSUserActivityTypeBrowsingWeb,
               let url = userActivity.webpageURL {
                
                Globals.navigationFromDeepLink = true
                Globals.navigationFromDeepLinkUrl = url.absoluteString
            }

	}
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
            guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
                  let url = userActivity.webpageURL else {
                return
            }
      //  Utils.showAlert(message: url.absoluteString, completion: nil)
            Globals.navigationFromDeepLink = true
            Globals.navigationFromDeepLinkUrl = "\(url)"
        //Utils.showAlert(message: url.absoluteString, completion: nil)
        print("url for privacy ", url)
            showDashboard()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                if let homeVC = UIApplication.topViewController() as? HomeViewController {
                    homeVC.redirectWithDeepLinkUrl()
                } else {
                    print("Top view controller is not HomeViewController")
                }
            }
    }

	func sceneDidDisconnect(_ scene: UIScene) {
		// Called as the scene is being released by the system.
		// This occurs shortly after the scene enters the background, or when its session is discarded.
		// Release any resources associated with this scene that can be re-created the next time the scene connects.
		// The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
//        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
//        GlobalsDummy.ybPlugin?.getInfinity().end()
	}

	func sceneDidBecomeActive(_ scene: UIScene) {
		// Called when the scene has moved from an inactive state to an active state.
		// Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
        self.sharedContainer = UserDefaults(suiteName: Constants.auth.kAppGroupName)
        if let sharedContainer = self.sharedContainer
        {
            let dataArray = sharedContainer.object(forKey: "NotificationArray") as? [[String:Any]]
            if dataArray != nil {
                _ = dataArray?.filter { userinfo in
                    if let customDataArray = userinfo["customData"] as? [[String:Any]] {
                        _ = customDataArray.filter { data in
                            
                            _ = data.filter { customData in
                                if let aString = customData.value as? String {
                                    
                                    let newString = aString.replacingOccurrences(of: "value: ", with: "")
                                    let data = newString.data(using: .utf8)!
                                    do {
                                        if let json = try JSONSerialization.jsonObject(with: data, options : .allowFragments) as? [String:Any]
                                        {
                                           print(json)
                                            if json["type"] as! String == "logout"
                                            {
                                                print("Got Logout notification")
                                                DispatchQueue.main.async {
                                                   // let weUser: WEGUser = WebEngage.sharedInstance().user
                                                   // weUser.logout()
                                                    sharedContainer.removeObject(forKey: "NotificationArray")
                                                    Utils.removedLoggedInInformation()
                                                    SceneDelegate.getSceneDelegate().showDashboard()
                                                }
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
                    return false
                }
            }
        }
    }

	func sceneWillResignActive(_ scene: UIScene) {
//        sessionManager.endSessionAndStopCasting(true)
		// Called when the scene will move from an active state to an inactive state.
		// This may occur due to temporary interruptions (ex. an incoming phone call).
        
//        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
	}

	func sceneWillEnterForeground(_ scene: UIScene) {
		// Called as the scene transitions from the background to the foreground.
		// Use this method to undo the changes made on entering the background.
	}

	func sceneDidEnterBackground(_ scene: UIScene) {
		// Called as the scene transitions from the foreground to the background.
		// Use this method to save data, release shared resources, and store enough scene-specific state information
		// to restore the scene back to its current state.
        NotificationCenter.default.post(name: NSNotification.Name("AppDidEnterBackground"), object: nil)
//        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
        
	}
    class func getSceneDelegate () -> SceneDelegate {
        
        return UIApplication.shared.connectedScenes.first!.delegate as! SceneDelegate
    }
    
    func showDashboard() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            
            if let rootVC = UIStoryboard.init(name: "SideMenu", bundle: nil).instantiateViewController(withIdentifier: "SideMainViewController") as? SideMainViewController
            {
                if #available(iOS 15.0, *)  {
                    let keyWindow = UIApplication.shared.connectedScenes
                            .filter({$0.activationState == .foregroundActive})
                            .compactMap({$0 as? UIWindowScene})
                            .first?.windows
                            .filter({$0.isKeyWindow}).first
                    keyWindow?.rootViewController = rootVC
                    keyWindow?.makeKeyAndVisible()
                }
                else {
                    UIApplication.shared.windows.first?.rootViewController = rootVC
                    UIApplication.shared.windows.first?.makeKeyAndVisible()
                }
                
            }
            else {
                print ("No match")
            }
        }
    }
    
    

}

