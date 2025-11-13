//
//  UIViewController+NavigatiobBar.swift
//
//  Created by Neeraj Tiwari on 01/07/23.
//

import Foundation
import UIKit


extension UIViewController {
//    extension UIViewController : NoNetworkMessagePopUpViewControllerDelegate {
//    open func refreshCurrentPage() {
//        print("Neeraj Tiwari")
//    }
//
    func loadNetworkMessageViewController(){
        
        let storyboard = UIStoryboard(name: "Login", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
        vc.viewController = self
//        vc.delegate = self
        self.present(vc, animated: true)
        return

    }
    
    
}

extension UINavigationController {
   
 
}

// Helper function inserted by Swift 4.2 migrator.
fileprivate func convertToUIApplicationOpenExternalURLOptionsKeyDictionary(_ input: [String: Any]) -> [UIApplication.OpenExternalURLOptionsKey: Any] {
	return Dictionary(uniqueKeysWithValues: input.map { key, value in (UIApplication.OpenExternalURLOptionsKey(rawValue: key), value)})
}
