////
////  ViewController.swift
////  altb
////
////  Created by Rajeev on 10/12/22.
////
//
import UIKit
import SwiftyGif

class ViewController: UIViewController {

    let logoAnimationView = LogoAnimationView()
//    @IBOutlet var labelVersion : UILabel!
//
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.addSubview(logoAnimationView)
//        logoAnimationView.pinEdgesToSuperView()
//        logoAnimationView.logoGifImageView.delegate = self
//        
//        
//        logoAnimationView.logoGifImageView.startAnimatingGif()
//        
//        
//        let dispatchGroup = DispatchGroup()
//
//           dispatchGroup.enter()
//           getAppConfigs()
//           dispatchGroup.leave()
//
//           dispatchGroup.enter()
//           getMasterSyncDataData()
//           dispatchGroup.leave()
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
//            
//            SceneDelegate.getSceneDelegate().showDashboard()
//
//                       print("Both methods completed after a 2-second delay")
//                   }
//
//        self.labelVersion.text = "Version \(Bundle.main.appVersionShort)"
//        self.view.bringSubviewToFront(self.labelVersion)
//    }
//    
//    override func viewDidAppear(_ animated: Bool) {
//        super.viewDidAppear(animated)
//    }
//    
//    @objc func networkReceived(_ notification: NSNotification) {
//        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
//        
//        DispatchQueue.main.async {
//            self.getAppConfigs()
//        
//        }
//    }
//    
//    func getMasterSyncDataData() {
//        if Network.reachability?.status == .unreachable
//        {
////            self.loadNetworkMessageViewController()
//        }
//        DispatchQueue.global().async {
//            
//            if let url = URL(string: Constants.server.masterSyncApi_BASE_URL + ServerEndPoints.maaster_Sync) {
//                do {
//                    let data = try Data(contentsOf: url)
//                    do {
//                        let json = JsonConverter.nsdataToJSON(data: data as NSData)
//                        MasterApiData.saveMasterApi(data: json)
//                    }
//                    catch {
//                        print("getMasterApi JSONDecoder error - \(error)")
//                    }
//                } catch  {
//                    print("Error in getMasterApi - \( error)")
//                }
//            }
//        }
//        
//        
//    }
//    func getAppConfigs() {
//        if Network.reachability?.status == .unreachable{
//            
//            NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
//            NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
//
////            self.loadNetworkMessageViewController()
//            
//        }
//
//        DispatchQueue.global().async {
//            
//            self.getLeftMenuItems()
//
//            if let url = URL(string: ServerEndPoints.APP_CONFIGURATION_JSON) {
//                do {
//                    let data = try Data(contentsOf: url)
//                    do {
//                        let config = try JSONDecoder().decode(ModelConfigurations.self, from: data)
//                        print("getAppConfigs JSONDecoder - \(config)")
//                        Globals.appConfig = config
//                    }
//                    catch {
//                        print("getAppConfigs JSONDecoder error - \(error)")
//                    }
//                } catch  {
//                    print("Error in getAppConfigs - \( error)")
//                }
//            }
//            
//            if let url = URL(string: ServerEndPoints.APP_INNER_CONFIGURATION_JSON) {
//                do {
//                    let data = try Data(contentsOf: url)
//                    do {
//                        let config = try JSONDecoder().decode(ModelInnerConfigurations.self, from: data)
//                        print("getAppInnerConfigs JSONDecoder - \(config)")
//                        Globals.appInnerConfig = config
//                    }
//                    catch {
//                        print("getAppInnerConfigs JSONDecoder error - \(error)")
//                    }
//                } catch  {
//                    print("Error in getAppInnerConfigs - \( error)")
//                }
//            }
//            
//            if let url = URL(string: ServerEndPoints.APP_ERROR_MESSAGE_CONFIGURATION_JSON) {
//            do {
//                let data = try Data(contentsOf: url)
//                do {
//                    let config = try JSONDecoder().decode(ModelErrorMessageConfigurations.self, from: data)
//                    print("appErrorMessages JSONDecoder - \(config)")
//                    Globals.appConfigMessages = config
//                   
//                }
//                catch {
//                    print("appErrorMessages JSONDecoder error - \(error)")
//                }
//            } catch  {
//                print("Error in appErrorMessages - \( error)")
//            }
//          }
//            
//            if let url = URL(string: ServerEndPoints.APP_POPUP_CONFIGURATION_JSON) {
//            do {
//                let data = try Data(contentsOf: url)
//                do {
//                    let config = try JSONDecoder().decode(ModelPopupConfigurations.self, from: data)
//                    print("app pop messages JSONDecoder - \(config)")
//                    Globals.appConfigPopups = config
//                   
//                }
//                catch {
//                    print("appErrorMessages JSONDecoder error - \(error)")
//                }
//            } catch  {
//                print("Error in appErrorMessages - \( error)")
//            }
//          }
//        }
//    }
//    
//    func getLeftMenuItems() {
//        HomeRequest().getLeftMenuData { (response, error) in
//            
//            if let res = response as? ModelLeftMenu {
//                
//                Globals.leftMeneCatVod.removeAll()
//
//                Globals.leftMeneCatVod.append(contentsOf: res.cat.vod)
//                print("Left Menu Items. - \( res.cat.vod.map { $0.name })")
//                print("Left Menu IDs. - \( res.cat.vod.map { $0.id })")
//                
////                DispatchQueue.main.asyncAfter(deadline: .now() + 0) {
////                    SceneDelegate.getSceneDelegate().showDashboard()
////                }
//                
//            }
//            else if let e = error {
//                print(e)
//            }
//        }
//    }
//}
//
//extension ViewController: SwiftyGifDelegate {
//    func gifDidStop(sender: UIImageView) {
//        print("gif stoped")
//        logoAnimationView.isHidden = true
//    }
//    
//    func gifURLDidFinish(sender: UIImageView) {
//        print("gifURLDidFinish")
//    }
//
//    func gifURLDidFail(sender: UIImageView) {
//        print("gifURLDidFail")
//    }
//
//    func gifDidStart(sender: UIImageView) {
//        print("gifDidStart")
//    }
//        
//    func gifDidLoop(sender: UIImageView) {
//        SceneDelegate.getSceneDelegate().showDashboard()
//    }
//        
//}
//

















    @IBOutlet var labelVersion : UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
//        logoAnimationView.isHidden = true
//        view.addSubview(logoAnimationView)
//        logoAnimationView.pinEdgesToSuperView()
//        logoAnimationView.logoGifImageView.delegate = self
        
        
//        logoAnimationView.logoGifImageView.startAnimatingGif()
         
        
        
        let imageView = UIImageView(frame: CGRect(x: (self.view.frame.size.width/2) - 100, y: (self.view.frame.size.height/2) - 100, width: 200, height: 200))
        
        imageView.image = UIImage(named: "launcher (1)")
        
        self.view.addSubview(imageView)
        
        let dispatchGroup = DispatchGroup()

           dispatchGroup.enter()
           getAppConfigs()
           dispatchGroup.leave()

           dispatchGroup.enter()
           getMasterSyncDataData()
           dispatchGroup.leave()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.0) {
            
            SceneDelegate.getSceneDelegate().showDashboard()

                       print("Both methods completed after a 2-second delay")
                   }

        self.labelVersion.text = "Version \(Bundle.main.appVersionShort)"
        self.view.bringSubviewToFront(self.labelVersion)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        logoAnimationView.isHidden = true
    }
    
    @objc func networkReceived(_ notification: NSNotification) {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
        
        DispatchQueue.main.async {
            self.getAppConfigs()
        
        }
    }
    
    func getMasterSyncDataData() {
        if Network.reachability?.status == .unreachable
        {
//            self.loadNetworkMessageViewController()
        }
        DispatchQueue.global().async {
            
            if let url = URL(string: Constants.server.masterSyncApi_BASE_URL + ServerEndPoints.maaster_Sync) {     //MARK: Live url
//            if let url = URL(string: "https://json.mastii.in/configuration/master_staging.json") {                   //MARK: Stagging url
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let json = JsonConverter.nsdataToJSON(data: data as NSData)
                        print("masterAPI JSON----",json)
                        MasterApiData.saveMasterApi(data: json)
                    }
                    catch {
                        print("getMasterApi JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in getMasterApi - \( error)")
                }
            }
        }
        
        
    }
    func getAppConfigs() {
        if Network.reachability?.status == .unreachable{
            
            NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
            NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)

//            self.loadNetworkMessageViewController()
            
        }

        DispatchQueue.global().async {
            
           // self.getLeftMenuItems()

            if let url = URL(string: ServerEndPoints.APP_CONFIGURATION_JSON) {
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let config = try JSONDecoder().decode(ModelConfigurations.self, from: data)
                        print("getAppConfigs JSONDecoder - \(config)")
                        Globals.appConfig = config
                        
                        
                        //MARK: This is used for hit apiIp every time when the application is open, #New implementation
                        if config.Others?.api_ip_request == 1{
                            DispatchQueue.global().async { [self] in
                                Subscription().getLocationDetail(){ (model) in
                                    if model != nil {
                                        Globals.locationModel = model
                                    }
                                }
                            }
                        }
                        
                        
                    }
                    catch {
                        print("getAppConfigs JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in getAppConfigs - \( error)")
                }
            }
            
            if let url = URL(string: ServerEndPoints.APP_INNER_CONFIGURATION_JSON) {
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let config = try JSONDecoder().decode(ModelInnerConfigurations.self, from: data)
                        print("getAppInnerConfigs JSONDecoder - \(config)")
                        Globals.appInnerConfig = config
                    }
                    catch {
                        print("getAppInnerConfigs JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in getAppInnerConfigs - \( error)")
                }
            }
            
            if let url = URL(string: ServerEndPoints.APP_ERROR_MESSAGE_CONFIGURATION_JSON) {
            do {
                let data = try Data(contentsOf: url)
                do {
                    let config = try JSONDecoder().decode(ModelErrorMessageConfigurations.self, from: data)
                    print("appErrorMessages JSONDecoder - \(config)")
                    Globals.appConfigMessages = config
                   
                }
                catch {
                    print("appErrorMessages JSONDecoder error - \(error)")
                }
            } catch  {
                print("Error in appErrorMessages - \( error)")
            }
          }
            
            if let url = URL(string: ServerEndPoints.APP_POPUP_CONFIGURATION_JSON) {
            do {
                let data = try Data(contentsOf: url)
                do {
                    let config = try JSONDecoder().decode(ModelPopupConfigurations.self, from: data)
                    print("app pop messages JSONDecoder - \(config)")
                    Globals.appConfigPopups = config
                   
                }
                catch {
                    print("app pop messages JSONDecoder error - \(error)")
                }
            } catch  {
                print("Error in appErrorMessages - \( error)")
            }
          }
        }
    }
    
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
}

extension ViewController: SwiftyGifDelegate {
    func gifDidStop(sender: UIImageView) {
        print("gif stoped")
        logoAnimationView.isHidden = true
    }
    
    func gifURLDidFinish(sender: UIImageView) {
        print("gifURLDidFinish")
    }

    func gifURLDidFail(sender: UIImageView) {
        print("gifURLDidFail")
    }

    func gifDidStart(sender: UIImageView) {
        print("gifDidStart")
    }
        
    func gifDidLoop(sender: UIImageView) {
        SceneDelegate.getSceneDelegate().showDashboard()
    }
        
}



//MARK: Force Update


class ForceUpdateAppVersion {
    /** Check version update */
    static func checkVersionUpdate() {
        guard let iosForceUpdate = Globals.appConfig?.Others?.ios_force_update else {
            print("Globals.appConfig?.Others?.ios_force_update is nil.")
            return
        }
        
        let isForceUpdateAllow = iosForceUpdate.is_allow == 1
        let isShowCancelAllow = iosForceUpdate.close_button?.is_allow == 1
        let appStoreVersion = iosForceUpdate.update_version?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let currentVersion = (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        print("App Version: \(currentVersion), App Store Version: \(appStoreVersion)")

        // Ensure both versions are valid before comparing
        if currentVersion.isEmpty || appStoreVersion.isEmpty {
            print("Invalid version strings. Current: \(currentVersion), App Store: \(appStoreVersion).")
            return
        }

        // Compare versions using the Version struct
        if isForceUpdateAllow{
            if Version(currentVersion) < Version(appStoreVersion) {
                print("Update required. Showing alert.")
                showAlertForAppStore(isShowCancel: isShowCancelAllow, isForceUpdate: isForceUpdateAllow)
            } else {
                print("No update required.")
            }
        }
    }
    
    /* Show update alert */
    static func showAlertForAppStore(isShowCancel: Bool, isForceUpdate: Bool) {
        let alert = UIAlertController(
            title: ConstantsURLToCheckAppUpdateVersion.updateTitle,
            message: ConstantsURLToCheckAppUpdateVersion.updateMessage,
            preferredStyle: .alert
        )

        let updateAction = UIAlertAction(title: Globals.appConfig?.Others?.ios_force_update?.update_button?.text ?? "Update", style: .default) { _ in
            if let url = URL(string: ConstantsURLToCheckAppUpdateVersion.appStoreURL) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }

        alert.addAction(updateAction)
        
        if isShowCancel {
            let cancelAction = UIAlertAction(title: Globals.appConfig?.Others?.ios_force_update?.close_button?.text ?? "Not Now", style: .cancel, handler: nil)
            alert.addAction(cancelAction)
        }

        UIApplication.topViewController()?.present(alert, animated: true, completion: nil)
    }
}

/** Helper Struct for Version Comparison */
struct Version: Comparable {
    private let components: [Int]

    init(_ version: String) {
        self.components = version.split(separator: ".").compactMap { Int($0) }
    }

    static func < (lhs: Version, rhs: Version) -> Bool {
        for i in 0..<max(lhs.components.count, rhs.components.count) {
            let lhsValue = i < lhs.components.count ? lhs.components[i] : 0
            let rhsValue = i < rhs.components.count ? rhs.components[i] : 0
            if lhsValue != rhsValue { return lhsValue < rhsValue }
        }
        return false
    }
}

/** Constants for Update */
class ConstantsURLToCheckAppUpdateVersion {
    static let appStoreURL = "https://apps.apple.com/in/app/mastii/id6502628755"
    static let updateTitle = "App Update"
    static let updateMessage = Globals.appConfig?.Others?.ios_force_update?.update_msg ?? "A new version of Mastii Application is available. Please update to continue."
}
