//
//  AnalyticsHandler.swift
//  altb
//
//  Created by Rajeev on 10/12/22.
//

import UIKit
import Foundation
import FirebaseAnalytics
import FBSDKCoreKit

//import MoEngageSDK
//import MoEngageInApps

class AnalyticsHandler {

    static func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {

        
//        WebEngage.sharedInstance().application(application, didFinishLaunchingWithOptions: launchOptions)
//
//        WebEngage.sharedInstance().analytics.trackEvent(withName: "app_launched")
//
//        WebEngage.sharedInstance()?.autoTrackUserLocation(with: .forCountry)
//        
//        let weUser: WEGUser = WebEngage.sharedInstance().user
//        weUser.login("9SBOkLVMWvPX") //9SBOkLVMWvPX is the unique user identifier being used here
//        weUser.setEmail("john@doe.com")
//        weUser.setBirthDateString("1986-08-19")
        
        
        
    }
    
//    static func trackMoEngageEvent(eventName: String, attributes: [String: Any]) {
//        var eventProperties = MoEngageProperties()
//
//        for (key, value) in attributes {
//            if let stringValue = value as? String {
//                eventProperties.addAttribute(stringValue, withName: key)
//            } else if let numberValue = value as? NSNumber {
//                eventProperties.addAttribute(numberValue, withName: key)
//            } else if let boolValue = value as? Bool {
//                eventProperties.addAttribute(boolValue, withName: key)
//            } else if let dateValue = value as? Date {
//                eventProperties.addDateAttribute(dateValue, withName: key)
//            } else {
//                // Handle other types if needed
//                print("Unsupported attribute type for key \(key)")
//            }
//        }
//
//        MoEngageSDKAnalytics.sharedInstance.trackEvent(eventName, withProperties: eventProperties)
//    }

}









class AnalyticsManager {
    static let shared = AnalyticsManager()

    private init() {
    }

    func logEvent(eventId: String, parameters: [String: Any]?) {
        Analytics.logEvent(eventId, parameters: parameters)
    }
    
    func logFbEvent(eventId: String, parameters: [String: Any]) {
        let formattedParameters = parameters.reduce(into: [AppEvents.ParameterName: Any]()) { result, entry in
            result[AppEvents.ParameterName(entry.key)] = entry.value
        }

        AppEvents.shared.logEvent(AppEvents.Name(eventId), parameters: formattedParameters)
        
//        AppEvents.logEvent(AppEvents.Name(eventId), parameters: parameters)
    }
    
    
}
