//
//  Utils.swift
//  altb
//
//  Created by Raju Panwar on 29/09/22.
//

import Foundation
import UIKit
//import AppsFlyerLib
import Deviice
import CoreTelephony
import Alamofire


class Utils {
    typealias CompletionHandler = (_ success:Bool) -> Void
    static func navigationTitle(title: String) -> UILabel {
        
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 60, height: 44))
        label.numberOfLines = 0
        label.adjustsFontSizeToFitWidth = true
        label.textAlignment = .left
        label.font = UIFont(name: "GothamHTF-Medium", size: 18)
        label.textColor = UIColor(hex: 0xFFFFFF)
        label.text = title.uppercased()
        return label
    }
    
    static func showAlert(message : String, completion : (() -> Void)?) {
        
        DispatchQueue.main.async {
            let alert = UIAlertController(title: Bundle.main.appName, message: message, preferredStyle: .alert)
            let ok = UIAlertAction(title: "Ok", style: .default) { _ in
                
                if let com = completion {
                    com()
                }
            }
            alert.addAction(ok)
            UIApplication.topViewController()?.present(alert, animated: true, completion: {
                
            })
        }
    }
    
    //MARK: This method is commented because the data is not showing inside the pdf file
//    static func downloadfile(invoice_url : String?, completion: @escaping (_ success: Bool,_ fileLocation: URL?) -> Void) {
//        //  guard let invoiceUrl = invoice_url else {return} //currentPackage?.invoice_url else {return}
//        if var fileURl = invoice_url {
//            
//            let itemUrl = URL(string: fileURl)
//            var fileName = String((itemUrl!.lastPathComponent)) as NSString
//            fileName = "\(fileName)" + ".pdf" as NSString
//            // Create destination URL
//            let documentsDirectoryURL:URL =  (FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first as URL?)!
//            
//            let destinationUrl = documentsDirectoryURL.appendingPathComponent("\(fileName)")
//            
//            // to check if it exists before downloading it
//            if FileManager.default.fileExists(atPath: destinationUrl.path) {
//                debugPrint("The file already exists at path")
//                let documento = NSData(contentsOfFile: destinationUrl.path)
//                
//                DispatchQueue.main.async {
//                    
//                    let activityViewController = UIActivityViewController(activityItems: [documento!], applicationActivities: nil)
//                    if UIDevice.current.userInterfaceIdiom == .pad {
//                        activityViewController.popoverPresentationController?.sourceView = UIApplication.topViewController()?.view
//                        
//                        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: UIApplication.topViewController()?.view.bounds.midX ?? 0, y: UIApplication.topViewController()?.view.bounds.midY ?? 0,width: 0,height: 0)
//                        
//                    }
//                    
//                    // Setting the required color for the bar buttons on share activities
//                    UIBarButtonItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.black], for: .normal)
//                    
//                    // Re-setting the default color for the bar buttons again on activity's completion
//                    activityViewController.completionWithItemsHandler = { (activityType, completed:Bool, returnedItems:[Any]?, error: Error?) in
//                        UIBarButtonItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
//                    }
//                    UIApplication.topViewController()?.present(activityViewController, animated: true, completion: nil)
//                }
//                completion(true, destinationUrl)
//            } else {
//                Utils.downloadReceipt(url: itemUrl!)
//                
//                completion(true, itemUrl)
//                
//            }
//        } else {
//            Utils.showAlert(message: "The file does not exists at the path", completion: nil)
//            completion(false, nil)
//        }
//    }
    //MARK: This method is use because by using the above method tbe file is downloaded but the file have not data to show
    static func downloadfile(invoice_url: String?, completion: @escaping (_ success: Bool, _ fileLocation: URL?) -> Void) {
        guard let fileURL = invoice_url, let itemUrl = URL(string: fileURL) else {
            Utils.showAlert(message: "The file does not exist at the path", completion: nil)
            completion(false, nil)
            return
        }
        
        let fileName = itemUrl.lastPathComponent + ".pdf"
        
        // Create destination URL
        let documentsDirectoryURL: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destinationUrl = documentsDirectoryURL.appendingPathComponent(fileName)
        
        // Check if the file already exists
        if FileManager.default.fileExists(atPath: destinationUrl.path) {
            debugPrint("The file already exists at path")
            
            DispatchQueue.main.async {
                let documento = NSData(contentsOfFile: destinationUrl.path)
                let activityViewController = UIActivityViewController(activityItems: [documento!], applicationActivities: nil)
                
                if UIDevice.current.userInterfaceIdiom == .pad {
                    activityViewController.popoverPresentationController?.sourceView = UIApplication.topViewController()?.view
                    activityViewController.popoverPresentationController?.sourceRect = CGRect(x: UIApplication.topViewController()?.view.bounds.midX ?? 0,
                                                                                              y: UIApplication.topViewController()?.view.bounds.midY ?? 0,
                                                                                              width: 0, height: 0)
                }
                
                UIBarButtonItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.black], for: .normal)
                
                activityViewController.completionWithItemsHandler = { (_, _, _, _) in
                    UIBarButtonItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
                }
                
                UIApplication.topViewController()?.present(activityViewController, animated: true, completion: nil)
            }
            
            completion(true, destinationUrl)
        } else {
            // Download the file using URLSession
            let task = URLSession.shared.downloadTask(with: itemUrl) { (location, response, error) in
                guard let location = location, error == nil else {
                    Utils.showAlert(message: "Failed to download file: \(error?.localizedDescription ?? "")", completion: nil)
                    completion(false, nil)
                    return
                }
                
                do {
                    // Move the file to the destination path
                    try FileManager.default.moveItem(at: location, to: destinationUrl)
                    DispatchQueue.main.async {
                        completion(true, destinationUrl)
                    }
                } catch {
                    Utils.showAlert(message: "Failed to save file: \(error.localizedDescription)", completion: nil)
                    completion(false, nil)
                }
            }
            
            task.resume()
        }
    }
    
    static func downloadReceipt (url : URL ) {
        let fileName = String((url.lastPathComponent)) as NSString
        let documentsUrl:URL =  (FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first as URL?)!
        let destinationFileUrl = documentsUrl.appendingPathComponent("\(fileName)")
        let sessionConfig = URLSessionConfiguration.default
        let session = URLSession(configuration: sessionConfig)
        let request = URLRequest(url:url)
        let task = session.downloadTask(with: request) { (tempLocalUrl, response, error) in
            if let tempLocalUrl = tempLocalUrl, error == nil {
                // Success
                if let statusCode = (response as? HTTPURLResponse)?.statusCode {
                    print("Successfully downloaded. Status code: \(statusCode)")
                }
                do {
                    if FileManager.default.fileExists(atPath: destinationFileUrl.path) {
                        try FileManager.default.removeItem(at: destinationFileUrl)
                    }
                    try FileManager.default.copyItem(at: tempLocalUrl, to: destinationFileUrl)
                    do {
                        //Show UIActivityViewController to save the downloaded file
                        let contents  = try FileManager.default.contentsOfDirectory(at: documentsUrl, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
                        for indexx in 0..<contents.count {
                            if contents[indexx].lastPathComponent == destinationFileUrl.lastPathComponent {
                                DispatchQueue.main.async {
                                    
                                    let activityViewController = UIActivityViewController(activityItems: [contents[indexx]], applicationActivities: nil)
                                    if UIDevice.current.userInterfaceIdiom == .pad {
                                        activityViewController.popoverPresentationController?.sourceView = UIApplication.topViewController()?.view
                                        
                                        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: UIApplication.topViewController()?.view.bounds.midX ?? 0, y: UIApplication.topViewController()?.view.bounds.midY ?? 0,width: 0,height: 0)
                                        
                                    }
                                    
                                    // Setting the required color for the bar buttons on share activities
                                    UIBarButtonItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.black], for: .normal)
                                    
                                    // Re-setting the default color for the bar buttons again on activity's completion
                                    activityViewController.completionWithItemsHandler = { (activityType, completed:Bool, returnedItems:[Any]?, error: Error?) in
                                        UIBarButtonItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
                                    }
                                    UIApplication.topViewController()?.present(activityViewController, animated: true, completion: nil)
                                }
                            }
                        }
                    }
                    catch (let err) {
                        print("error: \(err)")
                    }
                } catch (let writeError) {
                    print("Error creating a file \(destinationFileUrl) : \(writeError)")
                }
            } else {
                print("Error took place while downloading a file. Error description: \(error?.localizedDescription ?? "")")
            }
        }
        task.resume()
    }
    
    //    Utils.showConfirmationAlert(message: "you want to delete ? ") { (yes) in
    //        print("Ok showConfirmationAlert -\(yes)")
    //    }
    static func showConfirmationAlert(message : String, completion : ((Bool) -> Void)?) {
        
        DispatchQueue.main.async {
            let alert = UIAlertController(title: Bundle.main.appName, message: message, preferredStyle: .alert)
            let cancel = UIAlertAction(title: "Cancel", style: .cancel) { _ in
                
                if let com = completion {
                    com(false)
                }
            }
            let yes = UIAlertAction(title: "Yes", style: .destructive) { _ in
                
                if let com = completion {
                    com(true)
                }
            }
            alert.addAction(cancel)
            alert.addAction(yes)
            UIApplication.topViewController()?.present(alert, animated: true, completion: {
                
            })
        }
    }
    
    static func getDeviceOtherDetails() -> String {
        let networkInfo = CTTelephonyNetworkInfo()
        if let carrier = networkInfo.serviceSubscriberCellularProviders?.values.first?.carrierName {
            print("Carrier Name: \(carrier)")
        } else {
            print("Unable to retrieve carrier information.")
        }
        let device = Deviice.current
        let systemVersion = UIDevice.current.systemVersion
        
        let deviceOtherDetail = ["os_version":"\(systemVersion)","app_version":"\(Bundle.main.appVersionShort)","network_type)":"\(device.connectivity)","network_provider":""]
        
        let jsonDataDOD = try! JSONSerialization.data(withJSONObject: deviceOtherDetail, options: [])
        let decodedDOD = String(data: jsonDataDOD, encoding: .utf8) ?? ""
        return decodedDOD
    }
    
    static func getDeviceDetails() -> String {
        let device = Deviice.current
        let systemVersion = UIDevice.current.systemVersion
        let bundleID = Bundle.main.bundleIdentifier;
        let deviceID = UIDevice.current.identifierForVendor?.uuidString
        
        let bounds = UIScreen.main.bounds
        let width = Int(bounds.size.width)
        let height = Int(bounds.size.height)
        let screenResolution = "\(width)X\(height)"
        
        let deviceDetails = ["make_model":"\(device.completeName)",
                             "os":"iOS \(systemVersion)",
                             "manufacturer":"APPLE",
                             "screen_resolution":"\(screenResolution)",
                             "push_device_token":"\(Globals.deviceAPNSToken ?? bundleID ?? "")",
                             "device_type":"ios",
                             "platform":"\(UIDevice.current.systemName)",
                             "device_unique_id":"\(deviceID ?? "")"]
        
        let jsonDataDD = try! JSONSerialization.data(withJSONObject: deviceDetails, options: [])
        let decodedDD = String(data: jsonDataDD, encoding: .utf8) ?? ""
        return decodedDD
    }
    
    static func showActionSheet(message : String, options: [String], completion : ((String) -> Void)?) {
        
        DispatchQueue.main.async {
            let sheet = UIAlertController(title: Bundle.main.appName, message: message, preferredStyle: .actionSheet)
            for option in options {
                let action = UIAlertAction(title: option, style: .default) { _ in
                    
                    if let com = completion {
                        com(option)
                    }
                }
                sheet.addAction(action)
            }
            let action = UIAlertAction(title: "Cancel", style: .cancel) { _ in
                
                if let com = completion {
                    com("Cancel")
                }
            }
            sheet.addAction(action)
            
            UIApplication.topViewController()?.present(sheet, animated: true, completion: {
                
            })
        }
    }
    
    static func showMessagePop (message : String, type: Int) {
        
        DispatchQueue.main.async {
            
            let story = UIStoryboard(name: "Home", bundle: nil)
            if let vc = story.instantiateViewController(withIdentifier: "PopUpViewController") as? PopUpViewController {
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
                vc.message = message
                vc.viewType = type
                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                    
                })
            }
        }
    }
    
    func showVerifyPasswordView (delegate : VerifyPasswordViewControllerDelegate) {
        DispatchQueue.main.async {
            
            let story = UIStoryboard(name: "Home", bundle: nil)
            if let vc = story.instantiateViewController(withIdentifier: "VerifyPasswordViewController") as? VerifyPasswordViewController {
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
                vc.delegate = delegate
                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                    
                })
            }
        }
        
    }
    
    func showSetPasswordView (delegate : SetPasswordViewControllerDelegate) {
        DispatchQueue.main.async {
            
            let story = UIStoryboard(name: "Home", bundle: nil)
            if let vc = story.instantiateViewController(withIdentifier: "SetPasswordViewController") as? SetPasswordViewController {
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
                vc.delegate = delegate
                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                    
                })
            }
        }
        
    }
    
    func showVerifyOTPView (delegate : VerifyOTPViewControllerDelegate, linkMobile : Bool) {
        DispatchQueue.main.async {
            
            let story = UIStoryboard(name: "Home", bundle: nil)
            if let vc = story.instantiateViewController(withIdentifier: "VerifyOTPViewController") as? VerifyOTPViewController {
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
                vc.delegate = delegate
                vc.isLinkMobile = linkMobile
                vc.fromController = "parental"
                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                    
                })
            }
        }
        
    }
    
    func showVerifyOTPViewNew(delegate : VerifyOTPViewControllerDelegate, from: String) {
        DispatchQueue.main.async {
            
            let story = UIStoryboard(name: "Home", bundle: nil)
            if let vc = story.instantiateViewController(withIdentifier: "VerifyOTPViewController") as? VerifyOTPViewController {
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
                vc.delegate = delegate
                vc.isLinkMobile = true
                vc.fromController = from
                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                    
                })
            }
        }
        
    }
    
    static func updateParentalLock (restriction_level:Int, restriction_title:String, is_parental:Int) {
        if let d = UserDefaults.standard.data(forKey: "userData") {
            do {
                if var jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
                    print(jsonObjects)
                    jsonObjects["restriction_level"] = restriction_level
                    jsonObjects["restriction_title"] = restriction_title
                    jsonObjects["is_parental"] = is_parental
                    let data = try JSONSerialization.data(withJSONObject: jsonObjects)
                    UserDefaults.standard.set(data, forKey: "userData")
                }
            }catch {
            }
        }
        
        Globals.loggedInUser?.restriction_level = restriction_level
        Globals.loggedInUser?.restriction_title = restriction_title
        Globals.loggedInUser?.is_parental = is_parental
    }
    
    static func showParentalLockValidatorPopup (delegate : ParentalLockValidatorDelegate, parent:UIViewController) {
        
        DispatchQueue.main.async {
            let story = UIStoryboard(name: "Settings", bundle: nil)
            if let vc = story.instantiateViewController(withIdentifier: "ParentalLockValidatorViewController") as? ParentalLockValidatorViewController {
                vc.delegate = delegate
                vc.parentController = parent
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
                if let topController = UIApplication.topViewController() {
                    print("The view controller you're looking at is: \(topController)")
                    if topController.isKind(of: ParentalLockValidatorViewController.self) == false
                    {
                        UIApplication.topViewController()?.present(vc, animated: true, completion: {
                            print("Hello")
                        })
                    }
                }
            }
        }
    }
    static func showAgeConsultPage(from sourceViewController: UIViewController, controller: AdultContentViewControllerDelegate) {
        // Check if the source view controller is already presenting AdultContentViewController
        if let presentedViewController = sourceViewController.presentedViewController,
            presentedViewController is AdultContentViewController {
            // AdultContentViewController is already presented, do nothing
            print("AdultContentViewController is already presented.")
            return
        }

        // Check if the source view controller is the top-most view controller in the navigation stack
        if let navigationController = sourceViewController.navigationController,
            navigationController.topViewController !== sourceViewController {
            // The source view controller is not the top-most view controller, do nothing
            print("Source view controller is not the top-most view controller.")
            return
        }

        // If both conditions are met, present the AdultContentViewController
        let story = UIStoryboard(name: "Login", bundle: nil)
        if let vc = story.instantiateViewController(withIdentifier: "AdultContentViewController") as? AdultContentViewController {
            vc.modalPresentationStyle = .overCurrentContext
            vc.modalTransitionStyle = .crossDissolve
            vc.delegate = controller
            sourceViewController.present(vc, animated: true, completion: nil)
        }
    }


//    static func showAgeConsultPage (controller : AdultContentViewControllerDelegate) {
//        //AdultContentViewController
//        DispatchQueue.main.async {
//            
//            let story = UIStoryboard(name: "Login", bundle: nil)
//            if let vc = story.instantiateViewController(withIdentifier: "AdultContentViewController") as? AdultContentViewController {
//                vc.modalPresentationStyle = .overCurrentContext
//                vc.modalTransitionStyle = .crossDissolve
//                vc.delegate = controller
//                
//                if let topController = UIApplication.topViewController() {
//                    print("The view controller you're looking at is: \(topController)")
//                    if topController.isKind(of: AdultContentViewController.self) == false
//                    {
//                        DispatchQueue.main.async {
//                            UIApplication.topViewController()?.present(vc, animated: true, completion: {
//                                
//                            })
//                        }
//                    }
//                }
//                
//            }
//            
//        }
//    }


    static func showMessagePopAndMoveOnHome (message : String, type: Int) {
        
        DispatchQueue.main.async {
            
            let story = UIStoryboard(name: "Home", bundle: nil)
            if let vc = story.instantiateViewController(withIdentifier: "PopUpViewController") as? PopUpViewController {
                vc.modalPresentationStyle = .overCurrentContext
                vc.modalTransitionStyle = .crossDissolve
                vc.message = message
                vc.viewType = type
                vc.moveHome = true
                UIApplication.topViewController()?.present(vc, animated: true, completion: {
                    
                })
            }
        }
    }
    
    static func checkUserVaildity () -> Bool{
        if Globals.isloggedIn == false
        {
            let story = UIStoryboard(name: "Login", bundle: nil)
            let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
            let nav = UINavigationController(rootViewController: vc)
            nav.modalPresentationStyle = .fullScreen
            UIApplication.topViewController()?.present(nav, animated: true)
            return false
        }
        
        return true
        
    }
    
    static func checkUserSubscribeVaildity () -> Bool{
        if Globals.isSubscribe == false {
            
            let story = UIStoryboard(name: "Login", bundle: nil)
            let vc = story.instantiateViewController(withIdentifier: "SubscriptionViewController")
            vc.modalPresentationStyle = .fullScreen
            let nav = UINavigationController(rootViewController: vc)
            UIApplication.topViewController()?.present(nav, animated: true)
            return false
            
        }
        
        return true
        
    }
//    static func sendFreshDestSupport(email: String, query: String, subQuery: String, desc: String, file: [String], parameters: [String: Any], completionHandler: @escaping CompletionHandler) {
//        var request = URLRequest(url: URL(string: "https://payment-ms.altt.studio/freshdesk/contactus")!, timeoutInterval: Double.infinity)
//
//        // Set the HTTP method to POST
//        request.httpMethod = "POST"
//
//        // Create a boundary for the multipart/form-data request
//        let boundary = "Boundary-\(UUID().uuidString)"
//
//        // Set the content type for the request with the specified boundary
//        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
//
//        var bodyData = Data()
//
//        // Append form fields as text data
//        for (key, value) in parameters {
//            bodyData.append("--\(boundary)\r\n".data(using: .utf8)!)
//            bodyData.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
//            bodyData.append("\(value)\r\n".data(using: .utf8)!)
//        }
//
//        // Append image file data, if available
//
//        for filePath in file {
//            if let fileURL = URL(string: filePath) {
//                do {
//                    if let image = UIImage(contentsOfFile: fileURL.path), let imageData = image.jpegData(compressionQuality: 1.0) {
//                        bodyData.append("--\(boundary)\r\n".data(using: .utf8)!)
//                        bodyData.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
//                        bodyData.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
//                        bodyData.append(imageData)
//                        bodyData.append("\r\n".data(using: .utf8)!)
//                    }
//                } catch {
//                    print("Error loading and converting image to Data: \(error)")
//                }
//            }
//        }
//
//        bodyData.append("--\(boundary)--\r\n".data(using: .utf8)!)
//
//        request.httpBody = bodyData
//
//        let task = URLSession.shared.dataTask(with: request) { data, response, error in
//            if let error = error {
//                print("sendFreshDestSupport error - \(error)")
//                completionHandler(false)
//            } else {
//                if let data = data, let responseString = String(data: data, encoding: .utf8) {
//                    print("sendFreshDestSupport response - \(responseString)")
//                    completionHandler(true)
//                } else {
//                    print("sendFreshDestSupport response data is empty")
//                    completionHandler(false)
//                }
//            }
//        }
//
//        task.resume()
//    }

    static func sendFreshDestSupport(email: String, query: String, subQuery: String, desc: String, file: [UIImage], parameters: [String: Any], completionHandler: @escaping CompletionHandler) {
        let url = "https://payment-ms.altt.studio/freshdesk/contactus"

        let headers: HTTPHeaders = ["Content-type": "multipart/form-data"]

        let formData: (MultipartFormData) -> Void = { multipartFormData in
            for (key, value) in parameters {
                if let data = "\(value)".data(using: .utf8) {
                    multipartFormData.append(data, withName: key)
                }
            }

            if let customFields = parameters["custom_fields"] as? [String: String] {
                for (customKey, customValue) in customFields {
                    if let customData = customValue.data(using: .utf8) {
                        multipartFormData.append(customData, withName: "custom_fields[\(customKey)]")
                    }
                }
            }

            for (index, img) in file.enumerated() {
                if let imgData = img.jpegData(compressionQuality: 0.5) {
                    multipartFormData.append(imgData, withName: "attached_screen_shot[]", fileName: "image\(index).jpeg", mimeType: "image/jpeg")
                }
            }
        }

        AF.upload(multipartFormData: formData, to: url, method: .post, headers: headers).response { response in
            switch response.result {
            case .success:
                if let data = response.data {
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("sendFreshDestSupport response - \(responseString)")
                        completionHandler(true)
                    } else {
                        print("sendFreshDestSupport response data is empty")
                        completionHandler(false)
                    }
                } else {
                    completionHandler(false)
                }
            case .failure(let error):
                print("sendFreshDestSupport error - \(error)")
                completionHandler(false)
            }
        }
    }

    static func checkUserSubscribeVaildityPush (viewController: UIViewController) -> Bool{
        if Globals.isSubscribe == false {
            if Globals.CurrentPackageCount == 0{
                let story = UIStoryboard(name: "Login", bundle: nil)
                let vc = story.instantiateViewController(withIdentifier: "SubscriptionViewController")
                viewController.navigationController?.pushViewController(vc, animated: false)
                return false
                
            }
            else{
                let storyboard = UIStoryboard(name: "Settings", bundle: nil)
                let screen = storyboard.instantiateViewController(withIdentifier: "TransactionHistoryViewController")
                viewController.navigationController?.pushViewController(screen, animated: false)
                return false
            }
            
        }
        else{
            let storyboard = UIStoryboard(name: "Settings", bundle: nil)
            let screen = storyboard.instantiateViewController(withIdentifier: "TransactionHistoryViewController")
            viewController.navigationController?.pushViewController(screen, animated: false)
            return false
        }
        
        return true
        
    }
    
    
    
    static func isContentAllowedToPlayInSubscription(isPaid: String, id: String) -> Bool {
        
        if ( isPaid == "paid" ) {
            if let subscription = Globals.activeSubscribe {
                if let subItems = subscription.subs_vod_item {
                    print(subItems)
                    if !subItems.contains(id) {
                        return false
                    }
                }
            }
        }
        return true
    }
    
    static func removedLoggedInInformation() {
        UserDefaults.standard.removeObject(forKey: "userData")
        UserDefaults.standard.removeObject(forKey: "ParentalLockPIN")
        UserDefaults.standard.removeObject(forKey: "PreferredRegionalLanguage")
        UserDefaults.standard.removeObject(forKey: "isOnHDQualityVideoDownload")
        UserDefaults.standard.removeObject(forKey: "isOnNotifications")
        UserDefaults.standard.removeObject(forKey: "isAutoPlay")
        UserDefaults.standard.removeObject(forKey: "isDownloads")
        UserDefaults.standard.removeObject(forKey: "isParentalLockEnabled")
        
        
        Globals.loggedInUser = nil
        Globals.isloggedIn = false
        Globals.isSubscribe = false
        Globals.parentalLockPIN = ""
        Globals.isParentalLockEnabled = false
        Globals.preferredRegionalLanguage = ""
        Globals.isOnHDQualityVideoDownload = false
        Globals.isOnNotifications = false
        Globals.isAutoPlay = false
        Globals.isDownloads = false
        //Globals.loggedInUserType = -1
        Globals.loggedInUser?.is_parental = 0
        Globals.CurrentPackageCount = 0
        
        UserDefaults.standard.set(false, forKey: "isAgeGroup18")
        let coreDataHandler = CoreDataHandler()
        coreDataHandler.removeAllDownloadedVideo()
        let sharedContainer = UserDefaults(suiteName: Constants.auth.kAppGroupName)
        sharedContainer?.removeObject(forKey: "NotificationArray")
        
        if #available(iOS 10.0, *) {
            let center = UNUserNotificationCenter.current()
            center.removeAllPendingNotificationRequests() // To remove all pending notifications which are not delivered yet but scheduled.
            center.removeAllDeliveredNotifications() // To remove all delivered notifications
        }
        
        
    }
    
    static func machineName() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        return machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
    }
    
    static func generateCurrentTimeStamp () -> String {
        let timestamp = Date().currentTimeMillis()
        return "\(timestamp)"
    }
    
    static func getHoursMinutesSeconds(seconds: Double) -> String {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .positional
        if seconds < 3600 {
            formatter.allowedUnits = [.minute, .second]
            formatter.zeroFormattingBehavior = .pad
        }
        else {
            formatter.allowedUnits = [.hour, .minute, .second]
        }
        return formatter.string(from: TimeInterval(seconds)) ?? "00:00"
    }
    
    //Details Page/Carousal (Homepage)/Banner (Homepage)
    static func appsFlyerContentLogging(content_parent_title:String, content_type:String, content_id:String, content_source:String, playback_state:String, episode_title:String, content_parent_id:String)->[String:String] {
        let timeStmp = generateCurrentTimeStamp()
        let make = machineName()
        let dict = [ "device_make" : "\(make)",
                     "device_timestamp":"\(timeStmp)",
                     "geo_country":"\(Globals.locationModel?.countryName ?? "")",
                     "geo_city":"\(Globals.locationModel?.city ?? "")",
                     "platform":"iOS",
                     "content_parent_title":"\(content_parent_title)",
                     "content_type":"\(content_type)",
                     "content_id":"\(content_id)",
                     "content_source":"\(content_source)",
                     "playback_state":"\(playback_state)",
                     "episode_title":"\(episode_title)",
                     "content_parent_id":"\(content_parent_id)"
        ]
        return dict
    }
    
    //Details Page – Full Screen
    static func appsFlyerContentFullScreenLogging(content_alt_id:String, content_type:String, content_id:String, content_source:String, playback_state:String, episode_title:String, content_parent_id:String)->[String:String] {
        let timeStmp = generateCurrentTimeStamp()
        let make = machineName()
        let dict = [ "device_make" : make,
                     "device_timestamp":"\(timeStmp)",
                     "geo_country":"\(Globals.locationModel?.countryName ?? "")",
                     "geo_city":"\(Globals.locationModel?.city ?? "")",
                     "platform":"iOS",
                     "content_alt_id":"\(content_alt_id)",
                     "content_type":"\(content_type)",
                     "content_id":content_id,
                     "content_source":content_source,
                     "playback_state":playback_state,
                     "episode_title":episode_title,
                     "content_parent_id":content_parent_id
        ]
        return dict
    }
    
    static func appsFlyerPageLogging(title:String)->[String:String] {
        let timeStmp = generateCurrentTimeStamp()
        let make = machineName()
        let dict = [ "device_make" : "\(make)",
                     "device_timestamp":"\(timeStmp)",
                     "page_title":"\(title)",
                     "geo_country":"\(Globals.locationModel?.countryName ?? "India")",
                     "geo_city":"\(Globals.locationModel?.city ?? "")",
                     "platform":"iOS"
        ]
        return dict
    }
    
    static func appsFlyerLogging(name :String, values:[String:String]) {
//        AppsFlyerLib.shared().logEvent(name: name, values: values as [String : Any])
    }
    
    
    
    
    
    
    
//    static func cleanupSessionClicked(){
//        if nil != Globals.convivaAdAnalytics {
//            
//            Globals.convivaAdAnalytics?.cleanup();
//        }
//        
//        if nil != Globals.convivaVideoAnalytic {
//            Globals.convivaVideoAnalytic.reportPlaybackEnded();
//            Globals.convivaVideoAnalytic.cleanup();
//        }
//    }
}


extension UIApplication {
    class func topViewController(controller: UIViewController? = UIApplication.shared.keyWindow?.rootViewController) -> UIViewController? {
        if let navigationController = controller as? UINavigationController {
            return topViewController(controller: navigationController.visibleViewController)
        }
        if let tabController = controller as? UITabBarController {
            if let selected = tabController.selectedViewController {
                return topViewController(controller: selected)
            }
        }
        if let presented = controller?.presentedViewController {
            return topViewController(controller: presented)
        }
        return controller
    }
}



extension Bundle {
    
    public var appVersionShort: String {
        if let result = infoDictionary?["CFBundleShortVersionString"] as? String {
            return result
        } else {
            return "⚠️"
        }
    }
    public var appVersionLong: String {
        if let result = infoDictionary?["CFBundleVersion"] as? String {
            return result
        } else {
            return "⚠️"
        }
    }
    public var appName: String {
//        if let result = "ALTT" as? String {
        if let result = "MASTII" as? String {
            return result
        } else {
            return "⚠️"
        }
    }
}

extension Date {
    func currentTimeMillis() -> Int64 {
        return Int64(self.timeIntervalSince1970 * 1000)
    }
}
