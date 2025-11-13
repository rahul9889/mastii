//
//  UIView+Constraints.swift
//  AnimatedGifLaunchScreen-Example
//
//  Created by Amer Hukic on 13/09/2018.
//  Copyright © 2018 Amer Hukic. All rights reserved.
//

import UIKit

extension UIView {
    
    func pinEdgesToSuperView() {
        guard let superView = superview else { return }
        translatesAutoresizingMaskIntoConstraints = false
        topAnchor.constraint(equalTo: superView.topAnchor).isActive = true
        leftAnchor.constraint(equalTo: superView.leftAnchor).isActive = true
        bottomAnchor.constraint(equalTo: superView.bottomAnchor).isActive = true
        rightAnchor.constraint(equalTo: superView.rightAnchor).isActive = true
    }
    
    @IBInspectable
    var iOSCornerRadius: CGFloat {
        get {
            return layer.cornerRadius
        }
        set {
            if !isPad {
                layer.cornerRadius = newValue
            }
        }
    }
    
    @IBInspectable
    var iPadCornerRadius: CGFloat {
        get {
            return layer.cornerRadius
        }
        set {
            if isPad {
                layer.cornerRadius = newValue
            }
        }
    }
    
    @IBInspectable
    var iOSBorderWidth: CGFloat {
        get {
            return layer.borderWidth
        }
        set {
            if !isPad {
                layer.borderWidth = newValue
            }
        }
    }
    
    @IBInspectable
    var iPadBorderWidth: CGFloat {
        get {
            return layer.borderWidth
        }
        set {
            if isPad {
                layer.borderWidth = newValue
            }
        }
    }
    
    @IBInspectable
    var borderColor: UIColor? {
        get {
            if let color = layer.borderColor {
                return UIColor(cgColor: color)
            }
            return nil
        }
        set {
            if let color = newValue {
                layer.borderColor = color.cgColor
            } else {
                layer.borderColor = nil
            }
        }
    }
}

