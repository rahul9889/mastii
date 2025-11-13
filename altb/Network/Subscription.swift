//
//  Subscription.swift
//  altb
//
//  Created by Shubhasheesh Patel on 16/11/22.
//

import Foundation
import NetworkExtension
import UIKit


class Subscription {
    func getSubscriptionInfo(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (SubscriptionInfoModel?) -> Void) {
        let url = MasterApiData.subs_package_list + "\(Globals.locationModel?.countryCode ?? "IN")"
        print(url)
        let auth = Globals.userAuth
        HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if let error = response?.error{
                if error.lowercased() == "token is expired"{
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        Subscription().getSubscriptionInfo { response in
                            if let res = response{
                                print("Subscription Response: ", res)
                                completion(res)
                            }
                        }
                    })
                }
            }else if (response?.code == 1) {
                guard let res = response?.result else {
                    completion (nil)
                    return
                }
                let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                if Globals.kDebugLoggingEnable {
                    print("decript - \(decript)")
                }
                guard let data = decript.data(using: .utf8) else {return}
                
                do {
                    let res = try JSONDecoder().decode(SubscriptionInfoModel.self, from: data)
                    //print("doParse JSONDecoder - \(res)")
                    completion (res)
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completion ( nil)
                }
            } else {
                
            }
        }
    }
    
    func getLocationDetail(completion : @escaping (LocationModel?) -> Void) {
        
        guard let url = URL(string: "https://apiip.net/api/check?&accessKey=14b12113-ddcd-42b2-a3af-24ee6ebce3cc") else { return  }
//        guard let url = URL(string: MasterApiData.ipApi) else { return }
        
        let task = URLSession.shared.dataTask(with: url) { [self] data, response, error in
            if let data = data {
                do {
                    let res = try JSONDecoder().decode(LocationModel.self, from: data)
                    print("doParse JSONDecoder - \(res)")
                    Globals.locationModel = res
                    completion (res)
                    if isVPNConnected() {           //MARK: this is used for check VPN is active or not
                        print("VPN is active.")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            self.showPopupAndCloseApp(title: "VPN DETECTED", message: "We've detected a VPN connection. To ensure the app works correctly, please turn off your VPN and restart the app.")
                        }
                    } else {
                        print("VPN is not active.")
                    }
                } catch {
                    print("doParse JSONDecoder error - \(error)")
                    completion ( nil)
                }
                
            } else if let error = error {
                print("HTTP Request Failed \(error)")
            }
        }
        task.resume()
    }
    
    func isVPNConnected() -> Bool {
        guard let cfDict = CFNetworkCopySystemProxySettings()?.takeUnretainedValue() else {
            return false
        }
        
        let settings = cfDict as NSDictionary
        if let scopes = settings["__SCOPED__"] as? NSDictionary {
            for key in scopes.allKeys {
                if let keyString = key as? String,
                   keyString.contains("tap") || keyString.contains("tun") || keyString.contains("ppp") || keyString.contains("ipsec") || keyString.contains("utun") {
                    print("VPN connection detected: \(keyString)")
                    return true
                }
            }
        }
        return false
    }
    
    func showPopupAndCloseApp(title: String, message: String) {
        guard let topViewController = getTopViewController() else {
            print("No view controller to present popup")
            return
        }

        let alertController = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        // Add "OK" action to terminate the app
        let okAction = UIAlertAction(title: "OK", style: .default) { _ in
            exit(0) // Terminate the app
            print("App terminated because the VPN is detected")
        }
        alertController.addAction(okAction)

        // Add a "Cancel" action to dismiss the popup
//        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
//        alertController.addAction(cancelAction)

        // Present the popup on the top-most view controller
        topViewController.present(alertController, animated: true, completion: nil)
    }

    func getTopViewController() -> UIViewController? {
        guard let keyWindow = UIApplication.shared.connectedScenes
                .filter({ $0.activationState == .foregroundActive })
                .compactMap({ $0 as? UIWindowScene })
                .first?.windows
                .filter({ $0.isKeyWindow }).first else {
            return nil
        }

        var topController = keyWindow.rootViewController
        while let presentedViewController = topController?.presentedViewController {
            topController = presentedViewController
        }
        return topController
    }
    
}
