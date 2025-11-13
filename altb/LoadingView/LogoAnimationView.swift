//
//  LogoAnimationView.swift
//  altb
//
//  Created by Rajeev on 10/12/22.
//

import UIKit
import SwiftyGif

class LogoAnimationView: UIView {
    
    let logoGifImageView: UIImageView = {
        guard let gifImage = try? UIImage(contentsOfFile: "launcher (1)") else {
            return UIImageView()
        }
        return UIImageView(gifImage: gifImage, loopCount: -1)
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        backgroundColor = UIColor(hex: 0x1D1E1F, alpha: 1)
        addSubview(logoGifImageView)
//        logoGifImageView.translatesAutoresizingMaskIntoConstraints = false
//        logoGifImageView.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
//        logoGifImageView.centerYAnchor.constraint(equalTo: centerYAnchor).isActive = true
//        logoGifImageView.widthAnchor.constraint(equalToConstant: 280).isActive = true
//        logoGifImageView.heightAnchor.constraint(equalToConstant: 108).isActive = true
        
        logoGifImageView.translatesAutoresizingMaskIntoConstraints = false
        logoGifImageView.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
        logoGifImageView.centerYAnchor.constraint(equalTo: centerYAnchor).isActive = true
        logoGifImageView.widthAnchor.constraint(equalToConstant: 150).isActive = true
        logoGifImageView.heightAnchor.constraint(equalToConstant: 150).isActive = true
//        logoGifImageView.leadingAnchor.constraint(equalTo: leadingAnchor).isActive = true
//        logoGifImageView.trailingAnchor.constraint(equalTo: trailingAnchor).isActive = true
//        logoGifImageView.topAnchor.constraint(equalTo: topAnchor).isActive = true
//        logoGifImageView.bottomAnchor.constraint(equalTo: bottomAnchor).isActive = true
        
        
        //IAPManager.shared.startWith(arrayOfIds: IAPManager.shared.getProductIDs(), sharedSecret: "7ab2b9f280c248e78b66feb01594adb4")

//       InAppPurchaseManager.sharedManager.start(withHandler: DemoTransactionHandler())
    }
    
    
}

class GoogleRechaptchaAnimationView: UIView {
    
    let logoGifImageView: UIImageView = {
        guard let gifImage = try? UIImage(contentsOfFile: "launcher (1)") else {
            return UIImageView()
        }
        return UIImageView(gifImage: gifImage, loopCount: 1)
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        backgroundColor = UIColor(hex: 0x1D1E1F, alpha: 1)
        addSubview(logoGifImageView)

        logoGifImageView.translatesAutoresizingMaskIntoConstraints = false
        logoGifImageView.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
        logoGifImageView.centerYAnchor.constraint(equalTo: centerYAnchor).isActive = true
        logoGifImageView.widthAnchor.constraint(equalToConstant: 263).isActive = true
        logoGifImageView.heightAnchor.constraint(equalToConstant: 73).isActive = true

    }
    
    
}
