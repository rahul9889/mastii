//
//  StarViewController.swift
//  altb
//
//  Created by Raju Panwar on 07/10/22.
//

import Foundation
import UIKit

class StarViewController : UIViewController {
	
	@IBOutlet weak var buttonBack : UIButton!
	@IBOutlet weak var imageProfile: UIImageView!
	@IBOutlet weak var viewTextBg : UIView!
	@IBOutlet weak var textView : UITextView!
	@IBOutlet weak var labelName : UILabel!
	
	var star : ModelContentDetailActor?
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		
		viewTextBg.isHidden = true
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: {
			
			self.viewTextBg.isHidden = false
		let c1 = UIColor(red: 0.0 / 255.0, green: 0.0 / 255.0, blue: 0.0/255.0, alpha: 0)
		let c2 = UIColor(red: 0.0 / 255.0, green: 0.0 / 255.0, blue: 0.0/255.0, alpha: 0.66)
		let c3 = UIColor(red: 0.0 / 255.0, green: 0.0 / 255.0, blue: 0.0/255.0, alpha: 1)
		let l1 = [NSNumber(0.0), NSNumber(0.1), NSNumber(0.4)]
			
			self.configureGradientLayer(view: self.view, colors: [c1.cgColor, c2.cgColor, c3.cgColor], locations: l1)
		
		
			self.imageProfile.layer.cornerRadius = self.imageProfile.frame.size.height / 2.0
			self.imageProfile.layer.borderColor = UIColor.black.cgColor
			self.imageProfile.layer.borderWidth = 2.0
		
			self.viewTextBg.layer.cornerRadius = 24
			
			let c11 = UIColor(red: 67.0 / 255.0, green: 67.0 / 255.0, blue: 67.0/255.0, alpha: 1)
			let c12 = UIColor(red: 45.0 / 255.0, green: 45.0 / 255.0, blue: 45.0/255.0, alpha: 1)
			let l2 : Array<NSNumber> = [NSNumber(0.5)]
			self.configureGradientLayer(view: self.viewTextBg, colors: [c11.cgColor, c12.cgColor], locations: l2)
		
			self.labelName.text = self.star?.name
			self.textView.text = self.star?.description
		
			self.showStarIcon()
		})
	}
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		
	}
	
	func showStarIcon() {
		
		if let s = star {
//			self.imageProfile.setImageWithURLAlamofire(s.image, placeholderImageName: "square")
            self.imageProfile.setImageWithURLAlamofire(s.image, placeholderImageName: "masti-placeholder1 (1)")
        }else{
//            self.imageProfile.image = UIImage(named: "square")
            self.imageProfile.image = UIImage(named: "masti-placeholder1 (1)")
        }
	}
	
	@IBAction func goBack(_ button : UIButton) {
		dismiss(animated: true) {
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "savePlayerState"), object: nil, userInfo:nil)
		}
	}
	
	
	func configureGradientLayer(view : UIView, colors: Array<CGColor>, locations :Array<NSNumber> ){
		
		view.backgroundColor = .clear
			let gradient = CAGradientLayer()
		gradient.colors = colors
		gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
		gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
		gradient.locations = locations
		print("bounds - \(view.bounds)")
		gradient.frame = view.bounds
		print("frame - \(gradient.frame)")
//		gradient.cornerRadius = view.layer.cornerRadius
		view.layer.insertSublayer(gradient, at: 0)
//		view.layer.addSublayer(gradient)
	}
}
