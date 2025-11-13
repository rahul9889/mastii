//
//  NotificationService.swift
//  ServiceExtension
//
//  Created by Rajeev on 10/12/22.
//

#if targetEnvironment(simulator)
  // your simulator code
#else
import UserNotifications
import WebEngageBannerPush

//class NotificationService: WEXPushNotificationService { }

class NotificationService: WEXPushNotificationService {
    let service = WEXPushNotificationService()
    private let kAppGroupName = "group.com.multitv.altbalaji.WEGNotificationGroup"
    private var sharedContainer : UserDefaults?

    override func didReceive(_ request: UNNotificationRequest, withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void) {

         if let userInfo = request.content.userInfo as? [String:Any]{
            print("NotificationService associated with request.content.userInfo == \(request.content.userInfo)")

            self.sharedContainer = UserDefaults(suiteName: kAppGroupName)
            self.saveDataToSharedContainer(userInfo: userInfo)

        }

        service.didReceive(request, withContentHandler: contentHandler)
    }

    fileprivate func fetchDataFromSharedContainer() -> [[String:Any]]?
    {
        if let sharedContainer = self.sharedContainer
        {
            let dataArray = sharedContainer.object(forKey: "NotificationArray") as? [[String:Any]]
            return dataArray
        }
        return nil
    }

    fileprivate func saveDataToSharedContainer(userInfo : [String:Any])
    {
        if let sharedContainer = self.sharedContainer
        {
            var dataArray = self.fetchDataFromSharedContainer()
            if dataArray == nil
            {
                dataArray = [[String:Any]]()
                var notificationInfo = userInfo
                let timestamp = Date().currentTimeMillis()
                notificationInfo["createdDateTime"] = "\(timestamp)"
                dataArray!.append(notificationInfo)
                sharedContainer.set(dataArray, forKey: "NotificationArray")
                sharedContainer.synchronize()
            }
            else
            {
                var exist = false
                for record in dataArray! {
                    if let notification_id = record["notification_id"] as? String {
                        let userNotification_id = userInfo["notification_id"] as! String
                        if notification_id == userNotification_id
                        {
                            exist = true
                            break
                        }
                    }
                }

                if exist == false {
                    var notificationInfo = userInfo
                    let timestamp = Date().currentTimeMillis()
                    notificationInfo["createdDateTime"] = "\(timestamp)"
                    dataArray!.append(notificationInfo)
                    sharedContainer.set(dataArray, forKey: "NotificationArray")
                    sharedContainer.synchronize()
                }
            }
        }
    }



    // This will register default CTA's received from WebEngage dashboard
    /// NOTE: This list wont have dismiss type of button You need to manually add them as required
    /// - Parameters:
    ///   - category: custom Catgory name where you want to register CTA
    ///   - userInfo: Notification payload userInfo
    ///   - dismissActiontitle : If you want to have dismiss button then pass title for dismiss
    func registerCTA(category:String,
                     userInfo:[String:Any],
                     dismissActiontitle:String?){
        var actions:[UNNotificationAction] = []
        if let expandableDetails = userInfo["expandableDetails"] as? [String:Any]{
            for i in 1...3{
                if let ctaDetails = expandableDetails["cta\(i)"] as? [String:Any]{
                    if let templateId = ctaDetails["templateId"] as? String,
                       let actionText = ctaDetails["actionText"] as? String{
                        let actionObject = UNNotificationAction(identifier: templateId,
                              title: actionText,
                              options: UNNotificationActionOptions(rawValue: 0))
                        actions.append(actionObject)
                    }
                }
            }
        }

        // add dimiss button if required
        if let dismissTitle = dismissActiontitle{
            let actionObject = UNNotificationAction(identifier: "dismiss" // This identifier can be anything
                                                    , title: dismissTitle,
                                                    options: UNNotificationActionOptions(rawValue: 0))
            actions.append(actionObject)
        }

        // Define the notification type
        let customCategory =
              UNNotificationCategory(identifier:category,
              actions: actions,
              intentIdentifiers: [],
              hiddenPreviewsBodyPlaceholder: "",
              options: .customDismissAction)
        // Register the notification type.
        let notificationCenter = UNUserNotificationCenter.current()
        notificationCenter.setNotificationCategories([customCategory])
    }

}
extension Date {
    func currentTimeMillis() -> TimeInterval {
        let currentTime = Date().timeIntervalSince1970 * 1000;

        return currentTime
    }
}
#endif
