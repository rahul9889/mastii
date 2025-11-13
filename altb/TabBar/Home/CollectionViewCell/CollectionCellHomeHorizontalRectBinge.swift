//
//  CollectionCellHomeHorizontalRectBinge.swift
//  altb
//
//  Created by Raju Panwar on 10/12/22.
//

import Foundation
import UIKit

class CollectionCellHomeHorizontalRectBinge : UICollectionViewCell, AdultContentViewControllerDelegate, ParentalLockValidatorDelegate {
    
    func playContentValidate(validate: Bool) {
        if validate == true {
            if let content = self.content {
                
                self.videoPlayer.viewController = self.viewController
                //print(self.bounds)
                self.videoPlayer.bounds = self.bounds
                self.videoPlayer.playVideoWithFileName(content.trailer_url ?? "", ctntId: content.id, replay: self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: categoryFromPreviousObj?.auto_play ?? "1")
                DispatchQueue.main.async {
                    self.videoPlayer.isHidden =   ((content.trailer_url?.isEmpty) != nil)
                }
            }
        }
        else {
            
        }
    }
    
    @IBOutlet weak var viewFroImage: UIView!
    
    @IBOutlet weak var crownLogoRIght: UIImageView!
    @IBOutlet weak var beingWeidth: NSLayoutConstraint!
    @IBOutlet weak var beingeHeight: NSLayoutConstraint!
	@IBOutlet weak var imagePremium : UIImageView!
	@IBOutlet weak var imageThumb : UIImageView!
    @IBOutlet weak var imagePremiumFree: UIImageView!
	@IBOutlet weak var labelFreeEp : UILabel!
	@IBOutlet weak var labelGenre : UILabel!
	@IBOutlet weak var videoPlayer : VideoPlayerCell!
	@IBOutlet weak var labelBinge : UILabel!
	@IBOutlet weak var imageBinge : UIImageView!
	
	var content: ModelHomeCategoryContent?
	var viewController: UIViewController?
    var replay : Bool = false
    var categoryFromPreviousObj: ModelHomeCategory?

	let strokeTextAttributes = [
		NSAttributedString.Key.strokeColor : UIColor.white,
		NSAttributedString.Key.foregroundColor : UIColor.black.withAlphaComponent(0.8),
		NSAttributedString.Key.strokeWidth : 3.0,
		NSAttributedString.Key.font : UIFont(name: "TimesNewRomanPS-BoldMT", size: 80) as Any
	] as [NSAttributedString.Key : Any]
	
	override func awakeFromNib() {
		super.awakeFromNib()
		self.imageThumb.layer.cornerRadius = 5.0
		self.videoPlayer.isHidden = true
        
        if isPad {
            beingWeidth.constant = 80
            beingeHeight.constant = 80
        }else{
            beingWeidth.constant = 60
            beingeHeight.constant = 60

        }
        crownLogoRIght.isHidden = false
        viewFroImage.bringSubviewToFront(crownLogoRIght)
	}
	
	override func prepareForReuse() {
		self.imageThumb.image = UIImage(named: "masti-placeholder2 (1)")
		self.imageThumb.contentMode = .center
		self.labelGenre.text = ""
		imagePremium.isHidden = true
		self.videoPlayer.isHidden = true
		self.imageThumb.layer.cornerRadius = 5.0
		self.labelBinge.text = ""
	}
	
	func setBingeText(index: Int) {
		
		var text = ""
		switch index {
		case 0:
			text = "B"
		case 1:
			text = "I"
		case 2:
			text = "N"
		case 3:
			text = "G"
		case 4:
			text = "E"
		case 5:
			text = "I"
		case 6:
			text = "T"
		case 7:
			text = "A"
		case 8:
			text = "L"
		case 9:
			text = "L"
		default:
			text = ""
		}
        DispatchQueue.main.async { [self] in
            
            let image = UIImage(named: text)
            self.imageBinge.image = image
            
            self.labelBinge.text = ""
    //		self.labelBinge.attributedText = NSMutableAttributedString(string: text, attributes: strokeTextAttributes)
        }
        
	}
	
	func downloadShowImage(imagePath : String) {
        DispatchQueue.main.async { [self] in
            imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
        }
	}
	
    
//    func downloadShowImageForHome(imagePath: String, cellLayout: String) {
//            
//            var placeholderImageName = ""
//
//            switch cellLayout {
//            case "circle":
//                placeholderImageName = "square"
//            case "vertical_9x16":
//                placeholderImageName = "noimage"
//            case "rectangle_16x9":
//                placeholderImageName = "h-placeholder"
//            default:
//                placeholderImageName = "square"
//            }
//            
//            
//            
//            self.imageThumb.kf.setImage(with: URL(string: imagePath), placeholder: UIImage(named: placeholderImageName), options: [.transition(.fade(0.2))]) { result in
//                switch result {
//                case .success(let value):
//                    // Image successfully loaded, update UI on the main thread if needed
//                    DispatchQueue.main.async {
//                        self.imageThumb.image = value.image
//                    }
//                case .failure(let error):
//                    // Handle error, e.g., set a fallback image
//                    print("Error loading image: \(error)")
//                }
//            }
//            
//            
//        }
//    
//    
//    
//    func downloadShowImage(imagePath: String) {
//        
//        self.imageThumb.kf.setImage(with: URL(string: imagePath), placeholder: UIImage(named: "masti-placeholder1 (1)"), options: [.transition(.fade(0.2))]) { result in
//            switch result {
//            case .success(let value):
//                // Image successfully loaded, update UI on the main thread if needed
//                DispatchQueue.main.async {
//                    self.imageThumb.image = value.image
//                }
//            case .failure(let error):
//                // Handle error, e.g., set a fallback image
//                print("Error loading image: \(error)")
//            }
//        }
//    }
    
   
	func cellRemoved() {
		if let timer = Globals.timerAutoPlaying {
		 if timer.isValid {
			 timer.invalidate()
			 Globals.timerAutoPlaying = nil
		 }
		 }
		self.videoPlayer.stopPlayer()
		self.videoPlayer.isHidden = true
	}
	
	func playVideo() {
		
		if let content = self.content {
									   
//					if ( self.screenDisappeared == false) {
            DispatchQueue.main.async {
                let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
                print ("User Age : \(isAgeGroup18) \n Content age group : \(content.age_group)")
                
                let age = content.age_group
                if (age == "18" || age == "-1" || age == "")  && isAgeGroup18 == false && (Globals.isSubscribe == false)
                {
                    Utils.showAgeConsultPage(from: self.viewController!, controller: self)
                }
                else {
                    if Globals.isSubscribe && Globals.isParentalLockEnabled {
                        
                        if Globals.loggedInUser?.restriction_level == -1 {
                            Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                        }
                        else if Globals.loggedInUser?.restriction_level == 999 {
                            self.videoPlayer.viewController = self.viewController
                            //print(self.bounds)
                            self.videoPlayer.bounds = self.bounds
                            self.videoPlayer.playVideoWithFileName(content.trailer_url ?? "", ctntId: content.id, replay: self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: self.categoryFromPreviousObj?.auto_play ?? "1")
                            DispatchQueue.main.async {
                                self.videoPlayer.isHidden = ((content.trailer_url?.isEmpty) != nil)
                            }
                        }
                        else if (Globals.loggedInUser?.restriction_level ?? 0) < 999
                        {
                            if Int(content.age_group ?? "") == 999 {
                                self.videoPlayer.viewController = self.viewController
                                //print(self.bounds)
                                self.videoPlayer.bounds = self.bounds
                                self.videoPlayer.playVideoWithFileName(content.trailer_url ?? "", ctntId: content.id, replay: self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: self.categoryFromPreviousObj?.auto_play ?? "1")
                                DispatchQueue.main.async {
                                    self.videoPlayer.isHidden = ((content.trailer_url?.isEmpty) != nil)
                                }
                            }
                            else if Int(content.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content.age_group ?? "") == -1
                            {
                                Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                                
                            }
                            else{
                                self.videoPlayer.viewController = self.viewController
                                //print(self.bounds)
                                self.videoPlayer.bounds = self.bounds
                                self.videoPlayer.playVideoWithFileName(content.trailer_url ?? "", ctntId: content.id, replay: self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: self.categoryFromPreviousObj?.auto_play ?? "1")
                                DispatchQueue.main.async {
                                    self.videoPlayer.isHidden = ((content.trailer_url?.isEmpty) != nil)
                                }
                            }
                        }
                    }
                    else {
                        self.videoPlayer.viewController = self.viewController
                        //print(self.bounds)
                        self.videoPlayer.bounds = self.bounds
                        self.videoPlayer.playVideoWithFileName(content.trailer_url ?? "", ctntId: content.id, replay: self.replay,cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: self.categoryFromPreviousObj?.auto_play ?? "1")
                        DispatchQueue.main.async {
                            self.videoPlayer.isHidden = ((content.trailer_url?.isEmpty) != nil)
                        }
                    }
                    
                }
            }
	   }
	}
    
    func acceptContent(accept: Bool) {
        if accept == true {
            if let content = self.content {
                self.videoPlayer.viewController = self.viewController
                //print(self.bounds)
                self.videoPlayer.bounds = self.bounds
                self.videoPlayer.playVideoWithFileName(content.trailer_url ?? "", ctntId: content.id, replay: self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: categoryFromPreviousObj?.auto_play ?? "1")
                DispatchQueue.main.async {
                    self.videoPlayer.isHidden = ((content.trailer_url?.isEmpty) != nil)
                }
            }
        }
    }
}
