//
//  Extensions.swift
//  VoiceOverlay
//
//  Created by Guy Daher on 25/06/2018.
//  Copyright © 2018 Algolia. All rights reserved.
//

import Foundation
import UIKit

extension UIViewController {
  public func dismissMe(animated: Bool, completion: (()->())? = nil) {
    DispatchQueue.main.async {
      var count = 0
      if let c = self.navigationController?.viewControllers.count {
        count = c
      }
      if count > 1 {
        self.navigationController?.popViewController(animated: animated)
        if let handler = completion {
          handler()
        }
      } else {
        self.dismiss(animated: animated, completion: completion)
      }
    }
  }
}

extension UIView {
    func nearestViewController() -> UIViewController? {
        var responder: UIResponder? = self

        while let currentResponder = responder {
            if let viewController = currentResponder as? UIViewController {
                return viewController
            }

            responder = currentResponder.next
        }

        return nil
    }
}

extension UIView
{
    //Get Parent View Controller from any view
    func parentViewController() -> UIViewController {
        var responder: UIResponder? = self
        while !(responder is UIViewController) {
            responder = responder?.next
            if nil == responder {
                break
            }
        }
        return (responder as? UIViewController)!
    }
}
