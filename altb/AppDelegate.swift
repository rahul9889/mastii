//
//  AppDelegate.swift
//  altb
//
//  Created by Raju Panwar on 28/09/22.
//

import UIKit
import FBSDKCoreKit
import IQKeyboardManagerSwift
import AVFAudio
import UserNotifications
//import AppsFlyerLib
//import GoogleMobileAds
import FirebaseCore
import CommonCrypto
//import AdSupport
import CoreData
//import YouboraAVPlayerAdapter
//import YouboraLib
import Firebase
import Deviice
import FirebaseMessaging
//import FacebookLogin
//import FacebookCore
import FBSDKCoreKit
import FBSDKLoginKit


@UIApplicationMain

class AppDelegate: UIResponder, UIApplicationDelegate,MessagingDelegate {
   // let kReceiverAppID = kGCKDefaultMediaReceiverApplicationID
    let kDebugLoggingEnabled = true
    var window: UIWindow?
    fileprivate var enableSDKLogging = false
    var masterSyncApiData : MasterSyncModel?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let uuid = UUID().uuidString
        print(uuid)

        
        
//        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { (granted, error) in
//                    if granted {
//                        DispatchQueue.main.async {
//                            UIApplication.shared.registerForRemoteNotifications()
//                        }
//                    } else {
//                        print("Permission for push notifications denied.")
//                    }
//                }
                        
        
        
        
        
        ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)
        AssetPersistenceManager.sharedManager.restoreRemainingDownload()
        AssetPersistenceManager.sharedManager.restorePersistenceManager()
        do {
            try Network.reachability = Reachability(hostname: "www.google.com")
            try Network.reachability?.start()
        }
        catch {
            switch error as? Network.Error {
            case let .failedToCreateWith(hostname)?:
                print("Network error:\nFailed to create reachability object With host named:", hostname)
            case let .failedToInitializeWith(address)?:
                print("Network error:\nFailed to initialize reachability object With address:", address)
            case .failedToSetCallout?:
                print("Network error:\nFailed to set callout")
            case .failedToSetDispatchQueue?:
                print("Network error:\nFailed to set DispatchQueue")
            case .none:
                print(error)
            }
        }
      //  getLeftMenuItems()
        
        FirebaseApp.configure()
        Messaging.messaging().delegate = self
        
        UNUserNotificationCenter.current().delegate = self
     
        
        application.registerForRemoteNotifications()

        
        
        
        // problem in TestFlight upload by this code -------
        
//        UNUserNotificationCenter.current().delegate = self
//        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { success, error in
//            if let error = error {
//                print("Error requesting authorization: \(error)")
//                return
//            }
//            guard success else {
//                print("Authorization not granted")
//                return
//            }
//            print("Success in APNS registry")
//        }
//        application.registerForRemoteNotifications()
       
       
        
        DispatchQueue.global().async {
            Subscription().getLocationDetail(){ (model) in
                if model != nil {
                    Globals.locationModel = model
                }
            }
        }
        IQKeyboardManager.shared.enable = true
        
        if let user = AppHelper.getUserData() {
            
            Globals.loggedInUser = user
            Globals.isloggedIn = true
            Globals.isSubscribe = false
            if user.age_group == "0"
            {
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }
            else {
                UserDefaults.standard.set(true, forKey: "isAgeGroup18")
            }
            
            self.setAppSettingConfig()
            
            if Network.reachability?.status != .unreachable
            {
                DispatchQueue.global(qos: .background).async {
                    
                    HTTPRequests.getSubscribedPackage { response in
                        if let res = response {
                            Globals.activeSubscribe = res
                            Globals.isSubscribe = res.is_subscriber == "1" ? true : false
                            
                            DispatchQueue.main.async {
                                
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "SubscribeInfoNotification"), object: nil, userInfo: nil)
                            }
                            
                            
                        }
                    }
                    self.setAllSetting()
                    
                }
            }
        }
        else {
            if !Globals.isloggedIn || !Globals.isSubscribe{
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }
            
            Globals.isloggedIn = false
            Globals.isSubscribe = false
            Globals.activeSubscribe = nil
        }
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playback)
            //                try audioSession.setCategory(.ambient)
        } catch {
            print("Setting category to AVAudioSessionCategoryPlayback failed.")
        }
        
        
        UITabBar.appearance().selectionIndicatorImage = getImageWithColorPosition(color: UIColor.white, size: CGSize(width:(UIScreen.main.bounds.size.width)/5, height: isPad ? 52 : 49), lineSize: CGSize(width:(UIScreen.main.bounds.size.width)/5, height:2))
     

        return true
    }
    
   
  

        func applicationWillResignActive(_ application: UIApplication) {
            print("App will resign active")
        }

    
        

        func applicationWillEnterForeground(_ application: UIApplication) {
            print("App will enter foreground")
        }
  

   
    
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        DispatchQueue.global(qos: .background).async {
                // Save token or send to server
            }
    }



        
//
//        func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
//            return ApplicationDelegate.shared.application(app, open: url, options: options)
//        }
//   

    
    
    
    
    
    
    
    
    
    
    
    
    
    
    func getLeftMenuItems() {
        HomeRequest().getLeftMenuData { (response, error) in
            
            if let res = response as? ModelLeftMenu {
                
                Globals.leftMeneCatVod.removeAll()

                Globals.leftMeneCatVod.append(contentsOf: res.cat.vod)
                print("Left Menu Items. - \( res.cat.vod.map { $0.name })")
                print("Left Menu IDs. - \( res.cat.vod.map { $0.id })")
                
//                DispatchQueue.main.asyncAfter(deadline: .now() + 0) {
//                    SceneDelegate.getSceneDelegate().showDashboard()
//                }
                
            }
            else if let e = error {
                print(e)
            }
        }
    }
    
    
    @objc func sendLaunch() {
       // AppsFlyerLib.shared().start()
        
        if let userId = Globals.loggedInUser?.id{
           // AppsFlyerLib.shared().customerUserID = "\(userId)"
        }

        // Delay execution by 10 seconds
        let delayInSeconds = 10.0
        DispatchQueue.main.asyncAfter(deadline: .now() + delayInSeconds) {
//            AppsFlyerLib.shared().start(completionHandler: { (dictionary, error) in
//                if let error = error {
//                    print(error)
//                } else {
//                    print(dictionary ?? "")
//                }
//            })
        }

    }

//    func setUpMoenage() {
//        //Add your MoEngage App ID and Data center.
//        let sdkConfig = MoEngageSDKConfig(appId: "VJ8IYV9729O6KG9SOJTYVTMH", dataCenter: .data_center_03)
//        
//        // MoEngage SDK Initialization
//        // Separate initialization methods for Dev and Prod initializations
//        //        #if DEBUG
//        //            MoEngage.sharedInstance.initializeDefaultTestInstance(sdkConfig)
//        //        #else
//        MoEngage.sharedInstance.initializeDefaultLiveInstance(sdkConfig)
//        //        #endif
//        
//        
//        setUpInAppNotification()
//        if let uuid = UIDevice.current.identifierForVendor?.uuidString {
//            print(uuid)
//            MoEngageSDKAnalytics.sharedInstance.setUniqueID(uuid) // UNIQUE_ID is used to uniquely identify a user.
//        }
//        
//        
//        let currentDate = Date()
//        let dateFormatter = DateFormatter()
//        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
//        let formattedDate = dateFormatter.string(from: currentDate)
//
//        let appLaunchAttributes: [String: Any] = [
//            "os": "iOS",
//            "date": formattedDate
//        ]
//
////        AnalyticsHandler.trackMoEngageEvent(eventName: "App_Launch", attributes: appLaunchAttributes)
//        
//    }
    
//    func setUpInAppNotification(){
//        MoEngageSDKInApp.sharedInstance.showInApp()
//        // Get the nudge view using the method:
//        MoEngageSDKInApp.sharedInstance.getNudgeView { nudgeView, campaignInfo, accountInfo in
//            if let nudgeView = nudgeView {
//                // Campaign Info
//                //                        print("Nudge inApp with Campaign ID\(campaignInfo?.campaign_id) and CampaignName\(campaignInfo?.campaign_name)");
//                // Set Frame
//                var frame = nudgeView.frame
//                frame.origin.y = (UIScreen.main.bounds.size.height - frame.height)/2.0
//                frame.origin.x = 0.0
//                nudgeView.frame = frame
//                
//                // Attach the nudge view
//                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
//                   let rootViewController = windowScene.windows.first?.rootViewController {
//                    // Create and configure your nudgeView
//                    let nudgeView = UIView(frame: CGRect(x: 0, y: 0, width: frame.width, height: frame.height))
//                    nudgeView.backgroundColor = UIColor.red
//                    
//                    // Add nudgeView as a subview to the root view controller's view
//                    rootViewController.view.addSubview(nudgeView)
//                }
//                
//                // Track Impression
////                MoEngageSDKInApp.sharedInstance.nudgeCampaignShown(campaignInfo)
//            }
//        }
//        
//    }
    func setAllSetting(){
        
        if let user = AppHelper.getUserData() {
            HTTPRequests.getSettings(userId: "\(user.id)") { response, error in
                if let res = response {
                    if let parental = res["parental"] as? [String: Any] {
                        if let isParental = parental["is_parental"] as? Int {
                            Globals.loggedInUser?.is_parental = isParental
                            
                            if isParental == 1 {
                                Globals.isParentalLockEnabled = true
                                Globals.loggedInUser?.is_parental = 1
                                UserDefaults.standard.set(Globals.isParentalLockEnabled, forKey: "isParentalLockEnabled")
                            }
                            else if isParental == 2 {
                                Globals.isParentalLockEnabled = false
                                Globals.loggedInUser?.is_parental = 2
                                UserDefaults.standard.set(Globals.isParentalLockEnabled, forKey: "isParentalLockEnabled")
                            } else {
                                Globals.isParentalLockEnabled = false
                                Globals.loggedInUser?.is_parental = 0
                                UserDefaults.standard.set(Globals.isParentalLockEnabled, forKey: "isParentalLockEnabled")

                            }
                        }
                        if let restrictionLevel = parental["restriction_level"] as? Int {
                            Globals.loggedInUser?.restriction_level = restrictionLevel
                        }
                        
                        if let restrictionTitle = parental["restriction_title"] as? String {
                            Globals.loggedInUser?.restriction_title = restrictionTitle
                        }
                    } else {
                        // Handle the case where "parental" is not present in the response.
                        // You can set default values or handle the absence of the dictionary appropriately.
                    }
                    
                    if let payload = res["payload"] as? [String : Any]
                    {
                        if payload.count > 0 {
                            if let autoplay_key = payload["autoplay_key"] as? String
                            {
                                let value = (autoplay_key == "1") ? true : false
                                UserDefaults.standard.set(value, forKey: "isAutoPlay")
                                Globals.isAutoPlay = value
                            }
                            else {
                                UserDefaults.standard.set(false, forKey: "isAutoPlay")
                                Globals.isAutoPlay = false
                            }
                            if let downlaod_key = payload["downlaod_key"] as? String
                            {
                                let value = (downlaod_key == "1") ? true : false
                                UserDefaults.standard.set(value, forKey: "isDownloads")
                                Globals.isDownloads = value
                            }
                            else {
                                UserDefaults.standard.set(false, forKey: "isDownloads")
                                Globals.isDownloads = false
                            }
                            if let language_key = payload["language_key"] as? String
                            {
                                
                                if let languageList = Globals.appConfig?.language as? [ModelRegionalLanguageList]
                                {
                                    let result = languageList.first { $0.page_title == language_key }
                                    
                                    if result != nil {
                                        
                                        UserDefaults.standard.set(result?.name, forKey: "PreferredRegionalLanguage")
                                        Globals.preferredRegionalLanguage = result?.name ?? ""
                                    }
                                }
                            }
                            else {
                                UserDefaults.standard.set("None", forKey: "PreferredRegionalLanguage")
                                Globals.preferredRegionalLanguage = "None"
                            }
                            
                            if let notificaton_key = payload["notificaton_key"] as? String
                            {
                                let value = (notificaton_key == "1") ? true : false
                                UserDefaults.standard.set(value, forKey: "isOnNotifications")
                                Globals.isOnNotifications = value
                            }
                            else {
                                UserDefaults.standard.set(false, forKey: "isOnNotifications")
                                Globals.isOnNotifications = false
                            }
                            
                            if let quality_key = payload["quality_key"] as? String
                            {
                                let value = (quality_key == "1") ? true : false
                                
                                UserDefaults.standard.set(value, forKey: "isOnHDQualityVideoDownload")
                                Globals.isOnHDQualityVideoDownload = value
                            }
                            else {
                                UserDefaults.standard.set(false, forKey: "isOnHDQualityVideoDownload")
                                Globals.isOnHDQualityVideoDownload = false
                            }
                        }
                    }
                }
            }
        }
    }
    
    
    func getDocumentsDirectory() -> URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0]
    }
    
    
    // MARK: - GCKLoggerDelegate
    
//    func logMessage(_ message: String,
//                    at level: GCKLoggerLevel,
//                    fromFunction function: String,
//                    location: String) {
//        if (kDebugLoggingEnabled) {
//            print(function + " - " + message)
//        }
//    }
    
    func setupCastLogging() {
        //        let logFilter = GCKLoggerFilter()
        //        let classesToLog = ["GCKDeviceScanner", "GCKDeviceProvider", "GCKDiscoveryManager", "GCKCastChannel",
        //                            "GCKMediaControlChannel", "GCKUICastButton", "GCKUIMediaController", "NSMutableDictionary"]
        //        logFilter.setLoggingLevel(.verbose, forClasses: classesToLog)
        //        GCKLogger.sharedInstance().filter = logFilter
        //        GCKLogger.sharedInstance().delegate = self
    }
    
//    func convivaInitialization() {
//#if DEBUG
//        Globals.convivaAnalytics = CISAnalyticsCreator.create(withCustomerKey: "673e04f72dc817c2aedb7ff945d663eef99d1b5b" , settings: [CIS_SSDK_SETTINGS_GATEWAY_URL: "https://altbalaji-test.testonly.conviva.com", CIS_SSDK_SETTINGS_LOG_LEVEL:
//                                                                                                                                        LogLevel.LOGLEVEL_WARNING.rawValue])!
//#else
//        Globals.convivaAnalytics = CISAnalyticsCreator.create(withCustomerKey:Constants.auth.CONVIVA_PRODUCTION_CUSTOMER_KEY)!
//        
//#endif
//        Globals.convivaVideoAnalytic = Globals.convivaAnalytics?.createVideoAnalytics();
//        Globals.convivaAdAnalytics = Globals.convivaAnalytics?.createAdAnalytics(withVideoAnalytics: Globals.convivaVideoAnalytic!);
//        
//    }
    
//    func appsFlyerIntegration () {
//        //  Set isDebug to true to see AppsFlyer debug logs
//        
//        // Replace 'appsFlyerDevKey', `appleAppID` with your DevKey, Apple App ID
//        AppsFlyerLib.shared().appsFlyerDevKey = Constants.auth.appsFlyerDevKey
//        AppsFlyerLib.shared().appleAppID = Constants.auth.appleAppID
//        AppsFlyerLib.shared().isDebug = true
//
//        AppsFlyerLib.shared().delegate = self
//
//        AppsFlyerLib.shared().waitForATTUserAuthorization(timeoutInterval: 60)
////        AppsFlyerLib.shared().trackAppLaunch()
//
//        //AppsFlyerLib.shared().delegate = self
//        let delayInSeconds = 10.0
//        DispatchQueue.main.asyncAfter(deadline: .now() + delayInSeconds) {
//            
//            if #available(iOS 14, *) {
//                ATTrackingManager.requestTrackingAuthorization { (status) in
//                    switch status {
//                    case .denied:
//                        print("AuthorizationSatus is denied")
//                    case .notDetermined:
//                        print("AuthorizationSatus is notDetermined")
//                    case .restricted:
//                        print("AuthorizationSatus is restricted")
//                    case .authorized:
//                        print("AuthorizationSatus is authorized")
//                    @unknown default:
//                        fatalError("Invalid authorization status")
//                    }
//                }
//            }
//        }
//
//    }
    @objc func didBecomeActiveNotification() {
        // start is usually called here:
        // AppsFlyerLib.shared().start()
    }

    
    
    func getImageWithColorPosition(color: UIColor, size: CGSize, lineSize: CGSize) -> UIImage {
        let rect = CGRect(x:0, y: 0, width: size.width, height: size.height)
        var margin = 0.0
        if isPhone {
            margin = UIScreen.main.nativeBounds.height > 1500 ? 10.0 : 0.0
        }
        let rectLine = CGRect(x:0, y:size.height-lineSize.height - margin,width: lineSize.width,height: lineSize.height)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        UIColor.clear.setFill()
        UIRectFill(rect)
        color.setFill()
        UIRectFill(rectLine)
        let image: UIImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return image
    }
    
    
    private func setAppSettingConfig () {
        // Parental Lock PIN
        if let pin = UserDefaults.standard.value(forKey: "ParentalLockPIN") as? String
        {
            Globals.parentalLockPIN = pin
        }
        
        if let enbled = UserDefaults.standard.value(forKey: "isParentalLockEnabled") as? Bool
        {
            Globals.isParentalLockEnabled = enbled
            
            Globals.loggedInUser?.is_parental = enbled ? 1 : 2
        }
        else {
            Globals.isParentalLockEnabled = false
            
            Globals.loggedInUser?.is_parental = 0
        }
        
        
        // Preferred Regional Language
        if let name = UserDefaults.standard.value(forKey: "PreferredRegionalLanguage") as? String
        {
            Globals.preferredRegionalLanguage = name
        }
        if let value = UserDefaults.standard.value(forKey: "isOnHDQualityVideoDownload") as? Bool
        {
            Globals.isOnHDQualityVideoDownload = value
        }
        if let value = UserDefaults.standard.value(forKey: "isOnNotifications") as? Bool
        {
            Globals.isOnNotifications = value
        }
        if let value = UserDefaults.standard.value(forKey: "isAutoPlay") as? Bool
        {
            Globals.isAutoPlay = value
        }
        if let value = UserDefaults.standard.value(forKey: "isDownloads") as? Bool
        {
            Globals.isDownloads = value
        }
    }
    
    // MARK: UISceneSession Lifecycle
    
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    
    // MARK: - Core Data stack
    
    lazy var applicationDocumentsDirectory: URL = {
        // The directory the application uses to store the Core Data store file. This code uses a directory named "com.app.Zoetis__Feathers" in the application's documents Application Support directory.
        let urls = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return urls[urls.count-1]
    }()
    
    // MARK: - Core Data stack
    
    lazy var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
         */
        let container = NSPersistentContainer(name: "DownloadContent")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    // MARK: - Core Data Saving support
    
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    func application(_ application: UIApplication, open url: URL, sourceApplication: String?, annotation: Any) -> Bool {
        //AppsFlyerLib.shared().handleOpen(url, sourceApplication: sourceApplication, withAnnotation: annotation)
        return true
    }
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        //AppsFlyerLib.shared().handleOpen(url, options: options)
        return true
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        //AppsFlyerLib.shared().continue(userActivity, restorationHandler: nil)
                guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
                  let url = userActivity.webpageURL,
                  let components = URLComponents(url: url,
                                                 resolvingAgainstBaseURL: true) else {
                    return false
                }
            return true
        
        return true
    }

//    func applicationDidBecomeActive(_ application: UIApplication) {
//        AppsFlyerLib.shared().start()
//
//        AppsFlyerLib.shared().start(completionHandler: { (dictionary, error) in
//            if (error != nil){
//                print(error ?? "")
//                return
//            } else {
//                print(dictionary ?? "")
//                
//                return
//            }
//        })
//        if let userId = Globals.loggedInUser?.id{
//            AppsFlyerLib.shared().customerUserID = "\(userId)"
//        }
//
//
//    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        //        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
    }
    
    
    var orientationLock = isPad ? .portrait :  UIInterfaceOrientationMask.portrait
    
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return self.orientationLock
    }
    
    struct AppUtility {
        static func lockOrientation(_ orientation: UIInterfaceOrientationMask) {
            if let delegate = UIApplication.shared.delegate as? AppDelegate {
                delegate.orientationLock = orientation
            }
        }
        
        static func lockOrientation(_ orientation: UIInterfaceOrientationMask, andRotateTo rotateOrientation:UIInterfaceOrientation) {
            self.lockOrientation(orientation)
            UIDevice.current.setValue(rotateOrientation.rawValue, forKey: "orientation")
        }
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    
        // 1. Convert device token to string
        let tokenParts = deviceToken.map { data -> String in
            return String(format: "%02.2hhx", data)
        }
        let token = tokenParts.joined()
        
        // 2. Print device token to use for PNs payloads
        print("Device Token: \(token)")
        Globals.deviceAPNSToken = "\(token)"
        Messaging.messaging().apnsToken = deviceToken

        
//        if let tokenData = token.data(using: .utf8) {
//            MoEngageSDKMessaging.sharedInstance.setPushToken(tokenData)
//        } else {
//            // Handle the case where the string couldn't be converted to Data
//            print("Failed to convert token to Data")
//        }
        
    }
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        //Call only if MoEngageAppDelegateProxyEnabled is NO
   //     MoEngageSDKMessaging.sharedInstance.didFailToRegisterForPush()
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        
        print("didReceiveRemoteNotification userInfo --", userInfo)
        
        guard let arrAPS = userInfo["aps"] as? [String: Any] else { return }
        if application.applicationState == .active {
            print("arrAPS --", arrAPS)
            
            if  Globals.isloggedIn == true {
                
            }
            
        } else {
            
        }
        
    }
    func applicationWillTerminate(_ application: UIApplication) {
        print("________TERMINATED___________")
        // Example usage for App_Exit event:
        let appExitAttributes: [String: Any] = [
            "os": "iOS",
            "os_version": UIDevice.current.systemVersion,
            "app_version": "\(Bundle.main.appVersionShort)"
        ]
       // AnalyticsHandler.trackMoEngageEvent(eventName: "App_Exit", attributes: appExitAttributes)
    }

}

//MARK: - GCKLoggerDelegate

//extension AppDelegate: GCKLoggerDelegate {
// func logMessage(_ message: String,
//                 at _: GCKLoggerLevel,
//                 fromFunction function: String,
//                 location: String) {
//     print("location \(location): fromFunction \(function) - messge \(message)")
//
//   if enableSDKLogging {
//     // Send SDK's log messages directly to the console.
//     print("\(location): \(function) - \(message)")
//   }
// }
//}

// MARK: - GCKSessionManagerListener

//extension AppDelegate: GCKSessionManagerListener {
//    func sessionManager(_: GCKSessionManager, didEnd _: GCKSession, withError error: Error?) {
//        print("GCKSessionManagerListener didEnd \(error)")
//        if error == nil {
//            
//            if let root =  UIWindow.visibleWindow()?.rootViewController {
//                Toast.show(message: "Session ended", controller: root)
//            }
//        }
//        else {
//            let message = "Session ended unexpectedly:\n\(error?.localizedDescription ?? "")"
//            showAlert(withTitle: "Session error", message: message)
//        }
//    }
//    
////    func sessionManager(_: GCKSessionManager, didFailToStart _: GCKSession, withError error: Error) {
////        print("GCKSessionManagerListener didFailToStart \(error)")
////        
////        let message = "Failed to start session:\n\(error.localizedDescription)"
////        showAlert(withTitle: "Session error", message: message)
////    }
//    
////    func sessionManager(_ sessionManager: GCKSessionManager, didFailToStart session: GCKCastSession, withError error: Error) {
////        print("GCKSessionManagerListener didFailToStart session \(error)")
////        
////        print("didFailToStart")
////    }
//    
//    func sessionManager(_ sessionManager: GCKSessionManager, session: GCKSession, didReceiveDeviceStatus statusText: String?) {
//        print("GCKSessionManagerListener GCKSession")
//        
//        print("statusText \(statusText)")
//    }
//    
//    func sessionManager(_ sessionManager: GCKSessionManager, session: GCKSession, didUpdate device: GCKDevice) {
//        print("GCKSessionManagerListener GCKSession")
//        
//        print("sessionManager GCKSession")
//    }
//    func showAlert(withTitle title: String, message: String) {
//        if let root =  UIWindow.visibleWindow()?.rootViewController {
//            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
//            alert.addAction(UIAlertAction(title: "Ok", style: .default))
//            root.present(alert, animated: true, completion: nil)
//        }
//    }
//}

// MARK: - GCKUIImagePicker

//extension AppDelegate: GCKUIImagePicker {
// func getImageWith(_ imageHints: GCKUIImageHints, from metadata: GCKMediaMetadata) -> GCKImage? {
//   let images = metadata.images
//   guard !images().isEmpty else { print("No images available in media metadata."); return nil }
//   if images().count > 1, imageHints.imageType == .background {
//     return images()[1] as? GCKImage
//   } else {
//     return images()[0] as? GCKImage
//   }
// }
//}



extension AppDelegate : UNUserNotificationCenterDelegate {
    //MARK:- UNUSerNotificationDelegates
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        completionHandler([.alert, .badge, .sound])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        
        print("Usrinfo associated with notification == \(userInfo)")
        print("Usrinfo associated with actionIdentifier == \(response.actionIdentifier)")
        
        // Perform the task associated with the action.
        switch response.actionIdentifier {
        case "logout":
            break
        default:
            break
        }
        
        // Always call the completion handler when done.
        completionHandler()
    }
}

extension String {
    var md5: String {
        let data = Data(self.utf8)
        let hash = data.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) -> [UInt8] in
            var hash = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
            CC_MD5(bytes.baseAddress, CC_LONG(data.count), &hash)
            return hash
        }
        return hash.map { String(format: "%02x", $0) }.joined()
    }
}
//extension AppDelegate: AppsFlyerLibDelegate {
//     
//    // Handle Organic/Non-organic installation
//    func onConversionDataSuccess(_ data: [AnyHashable: Any]) {
//        
//        print("onConversionDataSuccess data:")
//        for (key, value) in data {
//            print(key, ":", value)
//        }
//        
//        if let status = data["af_status"] as? String {
//            if (status == "Non-organic") {
//                if let sourceID = data["media_source"],
//                    let campaign = data["campaign"] {
//                    print("This is a Non-Organic install. Media source: \(sourceID)  Campaign: \(campaign)")
//                }
//            } else {
//                print("This is an organic install.")
//            }
//            if let is_first_launch = data["is_first_launch"] as? Bool,
//                is_first_launch {
//                print("First Launch")
//                
//            } else {
//                print("Not First Launch")
//            }
//        }
//    }
//    
//    func onConversionDataFail(_ error: Error) {
//        print("\(error)")
//    }
//     
//    // Handle Deeplink
//    func onAppOpenAttribution(_ attributionData: [AnyHashable: Any]) {
//        //Handle Deep Link Data
//        print("onAppOpenAttribution data:")
//        for (key, value) in attributionData {
//            print(key, ":",value)
//        }
//    }
//    
//    func onAppOpenAttributionFailure(_ error: Error) {
//        print("\(error)")
//    }
//}



extension AppDelegate {
    func getContext() -> NSManagedObjectContext {
        return self.persistentContainer.viewContext
    }
}


