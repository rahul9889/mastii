//
//  CollectionCellHomeCategoryCarousel.swift
//  altb
//
//  Created by Raju Panwar on 04/02/23.
//

import Foundation
import UIKit
import CenteredCollectionView
import SVGKit
class CollectionCellHomeCategoryCarousel : UICollectionViewCell {
	
	@IBOutlet weak var collectionView : UICollectionView!
	@IBOutlet weak var viewBottomShadow : UIView!
	@IBOutlet weak var pager : UIPageControl!
	@IBOutlet weak var labelGenre : UILabel!
	
	
    let cellPercentWidth: CGFloat = isPad ? 1.0 : 1.0
	var centeredCollectionViewFlowLayout: CenteredCollectionViewFlowLayout!
	
	var isFirstFeature = false
	var category: ModelHomeCategory?
	var showGenre = true;
	var itemSize = CGSize()
	var layout = "vertical_9x16"
	var slider = 1
	
	var started = false
	
	var viewController : UIViewController?
    
    var replay = false;

	
	override func awakeFromNib() {
		super.awakeFromNib()
		
		let nib = UINib(nibName: "CollectionCellHomeHorizontalRectPlayer", bundle: nil)
		collectionView.register(nib, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRectPlayer")
		
		collectionView.isPagingEnabled = false
		centeredCollectionViewFlowLayout = (collectionView.collectionViewLayout as! CenteredCollectionViewFlowLayout)
		collectionView.decelerationRate = .fast
		
		centeredCollectionViewFlowLayout.itemSize = CGSize(
			width: UIScreen.main.bounds.width * cellPercentWidth,
            height: UIScreen.main.bounds.height
				)
		
        //print("awakeFromNibitemSize---", itemSize)
		centeredCollectionViewFlowLayout.minimumLineSpacing = 1
		
		collectionView.delegate = self
		collectionView.dataSource = self
		
		let c11 = UIColor.black.withAlphaComponent(0.1)
		let c12 = UIColor.black.withAlphaComponent(1.0)
		
		let l2 : Array<NSNumber> = [NSNumber(0.2)]
		DispatchQueue.main.async {
			self.configureGradientLayer(view: self.viewBottomShadow, colors: [c11.cgColor, c12.cgColor], locations: l2)
			
		}
        centeredCollectionViewFlowLayout.itemSize = CGSize(
            width: UIScreen.main.bounds.width * cellPercentWidth,
            height: UIScreen.main.bounds.height
        )

	}
	
	override func prepareForReuse() {
		viewBottomShadow.isHidden = true
		labelGenre.isHidden = true
		labelGenre.text = ""
		showGenre = true
		pager.currentPage = 0
        started = false
        slider = 1
		isFirstFeature = false
	}
	
	func configureGradientLayer(view : UIView, colors: Array<CGColor>, locations :Array<NSNumber> ){
		
		view.backgroundColor = .clear
		let gradient = CAGradientLayer()
		gradient.colors = colors
		gradient.locations = locations
		//print("bounds - \(view.bounds)")
		gradient.frame = view.bounds
		//print("frame - \(gradient.frame)")
		view.layer.insertSublayer(gradient, at: 0)
	}
	
	@IBAction func pagerChanged(pager : UIPageControl) {
		
		//print("pagerChanged - \(pager.currentPage)")
		let indexPath = IndexPath(item: pager.currentPage, section: 0)
//		collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
		
	}
	
	
	func showGenere(index : Int) {
		
		if ( showGenre) {
			if let category = category {
                if index < category.cat_cntn.count {
                    let cont = category.cat_cntn[index]
                    if let genre = cont.genre
                    {//●
                        let separator = " • "
                        let genreString = genre.map{$0.genre_name}.joined(separator: separator)
                        self.labelGenre.attributedText = changeTextColor(fullString: genreString, subString: separator)
                    }
                    else {
                        self.labelGenre.text = ""
                    }
                    self.labelGenre.isHidden = true//false
                    self.viewBottomShadow.isHidden = false
                }
			}
		}
	}
    
    func changeTextColor(fullString: String, subString: String) -> NSMutableAttributedString {
        
        let attrStr = NSMutableAttributedString(string: fullString)
        let inputLength = attrStr.string.count
        let searchLength = subString.count
        var range = NSRange(location: 0, length: attrStr.length)

        while (range.location != NSNotFound) {
            range = (attrStr.string as NSString).range(of: subString, options: [], range: range)
            if (range.location != NSNotFound) {
                attrStr.addAttribute(NSAttributedString.Key.foregroundColor, value:  UIColor(hex: 0xFB0000), range: NSRange(location: range.location, length: searchLength))
                range = NSRange(location: range.location + range.length, length: inputLength - (range.location + range.length))
            }
        }
        return attrStr
    }
	
	func hideGenre() {
		self.showGenre = false
		self.labelGenre.isHidden = true
		self.viewBottomShadow.isHidden = true
	}
    
    func updateContent() {
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.collectionView.reloadData()
                self.collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .left, animated: false)
                self.showGenere(index: 0)
                self.pager.numberOfPages = self.category?.cat_cntn.count ?? 0
                self.pager.currentPage = 0
            }
        }
    
	func setPageController() {
		
		DispatchQueue.main.async {
			
			if ( self.slider == 1 ) {
				self.pager.isHidden = false
//				self.collectionView.isPagingEnabled = true
				self.pager.numberOfPages = self.category?.cat_cntn.count ?? 0
				self.pager.currentPage = 0
			}
			else {
				self.pager.isHidden = true
//				self.collectionView.isPagingEnabled = false
				self.pager.numberOfPages = 0
			}
		}
	}
}

extension CollectionCellHomeCategoryCarousel : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
	
	func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
		return category?.cat_cntn.count ?? 0
	}
	
	func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {

        // Calculate the width based on the screen width
        let width = UIScreen.main.bounds.size.width
        var multiplier = 1.0
        if isPad{
            multiplier = 1.0
        }
        else{
            multiplier = 1.0
        }
        let height = (width * 9 / 16) * multiplier
        
        // Return the size of the item
        return CGSize(width: width, height: height)
	}
	
	func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
		
		//print("willDisplay CollectionCellHomeCategoryCarousel - \(indexPath)")
		if ( isFirstFeature && started == false ) {
			started = true
//			DispatchQueue.main.asyncAfter(deadline: .now() + 0.0) {
//				self.makeReadyToPlay(index: 0)
//			}
            DispatchQueue.main.async {
                self.makeReadyToPlay(index: 0)
            }
		}
	}
	
	func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
		//print("didEndDisplaying CollectionCellHomeCategoryCarousel - \(indexPath)")
	}
	
	func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

		if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRectPlayer", for: indexPath) as? CollectionCellHomeHorizontalRectPlayer {
            //print(self.bounds)
//            cell.bounds = self.bounds
			//print("cell created CollectionCellHomeHorizontalRectPlayer")
            
            cell.replay = self.replay
//            cell.videoPlayer.frame.size.height = cell.frame.height
//            cell.frame.size.height = cell.frame.width * 16 / 9
            if let cont = category?.cat_cntn[indexPath.item] {
                cell.viewController = self.viewController
                cell.content = cont
                
                if let ageRating = cont.agegroup_player_title{
                    cell.ageRatingsLbl.text = " " + ageRating + " "
                }else{
                    cell.ageRatingsLbl.text = ""
                }
                
                cell.categoryFromPreviousObj = category
                cell.series_title = cont.series_title ?? ""
                cell.season_title = cont.season_title ?? ""
                cell.title = cont.title ?? ""
                cell.categoryName = category?.cat_name ?? ""
                cell.setTitleAge()
                
                //            cell.labelGenre.text = cont.genre.map{$0.genre_name}.joined(separator: "•")
                
				cell.imagePremium.isHidden = true
                if cont.is_group == "0" {
                    if let layout_thumbs = cont.layout_thumbs {
                        if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                            
                            if (layout == "circle") {
                                DispatchQueue.main.async {
                                    cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                }
                            }
                            DispatchQueue.main.async {
                                
                                cell.downloadShowImage(imagePath: imagePath)
                            }
                        }
                        else {
                            //print("NO imagepath")
                        }
                    }
                }else {
                    if let groupInfo = cont.groupInfo {
                        if ( category?.category_type.lowercased() == "feature_banner" ) {
                            cell.playDuration.isHidden = true
                            if let layout_thumbs = groupInfo.global_thumb {
                                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                                    
                                    if (layout == "circle") {
                                        DispatchQueue.main.async {
                                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                        }
                                    }
                                    DispatchQueue.main.async {
                                        
                                        cell.downloadShowImage(imagePath: imagePath)
                                    }
                                }
                                else {
                                    //print("NO imagepath")
                                }
                            }
//                            else
//                            if let thumbs = groupInfo.season_banner {
//
//                                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: thumbs, layout: layout) {
//
//                                    if (layout == "circle") {
//                                        DispatchQueue.main.async {
//                                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
//                                        }
//                                    }
//                                    cell.downloadShowImage(imagePath: imagePath)
//                                }
//                                else {
//                                    //print("NO imagepath")
//                                }
//
////                                if groupInfo.season_banner?[0].image_size != nil && groupInfo.season_banner?[0].image_size?.count ?? 0 > 0 {
////                                    cell.downloadShowImage(imagePath: groupInfo.season_banner?[0].image_size?[0].url ?? "")
////
////                                }
//
//                            }
                        }else {
                            
                            if let layout_thumbs = groupInfo.thumbs {
                                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                                    
                                    if (layout == "circle") {
                                        DispatchQueue.main.async {
                                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                        }
                                    }
                                    DispatchQueue.main.async {
                                        
                                        cell.downloadShowImage(imagePath: imagePath)
                                    }
                                }
                                else {
                                    //print("NO imagepath")
                                }
                            }
                            else if let layout_thumbs = groupInfo.global_thumb {
                                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                                    
                                    if (layout == "circle") {
                                        DispatchQueue.main.async {
                                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                        }
                                    }
                                    DispatchQueue.main.async {
                                        
                                        cell.downloadShowImage(imagePath: imagePath)
                                    }
                                }
                                else {
                                    //print("NO imagepath")
                                }
                            }
                        }
                    }
                }
                
            }
			return cell
		}
		//print("cell created CollectionCellHomeCategory default")
		return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 100, height: 500))
	}
	
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "carousel")
        collectionView.deselectItem(at: indexPath, animated: true)
        if let controller = viewController as? HomeViewController {
            
            if let cont = category?.cat_cntn[indexPath.item] {
                if category?.category_type.uppercased() == "GENRE" {
                     controller.genreSelected(contentId: cont.id, title: cont.title ?? "")
                 }
                 
                  else  if let published = cont.content_publish, let country = Globals.locationModel {
                         let userCountryCode = country.countryCode?.uppercased() ?? ""
                         let filtered = published.filter { item in
                             return (item.country_code.uppercased() == userCountryCode || item.country_code.uppercased() == "A" || (item.country_code.uppercased() == "ROW" && userCountryCode != "IN"))
                         }
                         if filtered.count > 0 || published.count == 0 {
                             if category?.category_type == "continue_watching" {
                                 controller.contentSelected(contentId: cont.id, cat_type: self.category?.category_type ?? "", cont: cont)
                             }else{
                                 controller.contentSelected(contentId: cont.id, cat_type: category?.category_type ?? "", cont: cont)
                             }
                         }
                         else {
                             Utils.showMessagePop(message: (Globals.appConfigPopups?.PopupList.first?.countryRestriction.description?.text) ?? "Sorry, this content is not available at your current location.", type: 1)
                         }
                     }
                 else{
                     controller.contentSelected(contentId: cont.id, cat_type: category?.category_type ?? "", cont: cont)
                 }
            }
            
//            self.collectionView.visibleCells.forEach { cell in
//                if let c = cell as? CollectionCellHomeHorizontalRectPlayer {
//                    c.cellRemoved()
//                }
//            }
//            Globals.cellAutoPlaying = nil
//			Globals.indexPathAutoPlaying = nil
        }
        else if let controller = viewController as?  PremiumViewController
        {
            if let cont = category?.cat_cntn[indexPath.item] {
				if let published = cont.content_publish, let country = Globals.locationModel {
                    let userCountryCode = country.countryCode?.uppercased() ?? ""
                    let filtered = published.filter { item in
                        return (item.country_code.uppercased() == userCountryCode || item.country_code.uppercased() == "A" || (item.country_code.uppercased() == "ROW" && userCountryCode != "IN"))
                    }
                    if filtered.count > 0 || published.count == 0 {
						controller.contentSelected(contentId: cont.id)
					}
					else {
                        Utils.showMessagePop(message: (Globals.appConfigPopups?.PopupList.first?.countryRestriction.description?.text) ?? "Sorry, this content is not available at your current location.", type: 1)
                    }
				}
                else{
                    controller.contentSelected(contentId: cont.id)
                }
            }
            
//            self.collectionView.visibleCells.forEach { cell in
//                if let c = cell as? CollectionCellHomeHorizontalRectPlayer {
//                    c.cellRemoved()
//                }
//            }
//            Globals.cellAutoPlaying = nil
//		Globals.indexPathAutoPlaying = nil
        }
	}
    
    func switchToUrl(url: String){
        guard let ad_Url = URL(string:url) else {
                return
        }
        UIApplication.shared.open(ad_Url, options: [:], completionHandler: nil)
    }
	
	func getThumbnailPath(layoutThumbs : [ModelHomeContentLayoutThumbs]) -> String? {
		
		let filtered = layoutThumbs.filter { thumb in
			return thumb.layout == layout
		}
		if ( filtered.count > 0 ) {
            let layoutThumb = filtered.first
			
            return layoutThumb?.image_size?.first?.url
		}
		return nil
	}
	
	func scrollViewDidScroll(_ scrollView: UIScrollView) {
		let witdh = scrollView.frame.width - (scrollView.contentInset.left*2)
		let index = scrollView.contentOffset.x / witdh
		let roundedIndex = round(index)
		self.pager.currentPage = Int(roundedIndex)
        if !Globals.isloggedIn{
            if Int(category?.cat_cntn[self.pager.currentPage].age_group ?? "") ?? 0 >= 18 || category?.cat_cntn[self.pager.currentPage].access_type?.lowercased() == "paid" || category?.cat_cntn[self.pager.currentPage].access_type?.lowercased() == "free"{
                UserDefaults.standard.set(false, forKey: "isAgeGroup18")
            }else{
                UserDefaults.standard.set(true, forKey: "isAgeGroup18")
            }
        }
		if (showGenre) {
			showGenere(index: pager.currentPage)
		}
	}

	func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {

		//print("CollectionCellHomeCategory scrollViewWillBeginDragging")
		self.collectionView.visibleCells.forEach { cell in
			if let c = cell as? CollectionCellHomeHorizontalRectPlayer {
				c.cellRemoved()
			}
		}
		Globals.cellAutoPlaying = nil
		Globals.indexPathAutoPlaying = nil
	}

//    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
//            if decelerate {
//                print("User stopped dragging, but the scroll view will continue moving.")
//            } else {
//                print("User stopped dragging, and the scroll view stopped moving.")
//            }
//        }
    
       func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
           if let collectionView = scrollView as? UICollectionView {
               print("This is the collection view instance: \(collectionView)")
               
               
               let visibleCells = collectionView.visibleCells
               for cell in visibleCells {
                   if let customCell = cell as? CollectionCellHomeHorizontalRectPlayer {
                       customCell.playButton.isHidden = false
                       customCell.ageRatingsLbl.isHidden = true
                      // customCell.mastiiLogoRight.isHidden = false
                   }
               }
           }
       }
    
    
    

	func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {

		//print("CollectionCellHomeCategory scrollViewDidEndDecelerating")
		let witdh = scrollView.frame.width - (scrollView.contentInset.left*2)
		let index = scrollView.contentOffset.x / witdh
		let roundedIndex = round(index)
//        if category?.cat_cntn[Int(roundedIndex)].is_ad != "1"{
            makeReadyToPlay(index: Int(roundedIndex))
//        }else{
//            Globals.cellAutoPlaying?.showPlayVideoButton()
//        }
	}

	func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {

			//print("CollectionCellHomeCategory scrollViewDidEndScrollingAnimation")
	}
	
	func makeReadyToPlay(index: Int) {
		
		if ( slider == 1 ) {
				
			if let cell = collectionView.cellForItem(at: IndexPath(item: index, section: 0)) as? CollectionCellHomeHorizontalRectPlayer {
				if ( cell == Globals.cellAutoPlaying ) {
					return
				}
                started = false
				Globals.cellAutoPlaying?.cellRemoved()
				Globals.cellAutoPlaying = cell
				
				if let timer = Globals.timerAutoPlaying {
				 if timer.isValid {
					 timer.invalidate()
					 Globals.timerAutoPlaying = nil
				 }
				 }
                cell.playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)

				Globals.indexPathAutoPlaying = IndexPath(item: index, section: 0)
                Globals.timerAutoPlaying = Timer.scheduledTimer(timeInterval: 0.2, target: self, selector: #selector(cellKeepUnmoved), userInfo: nil, repeats: false)

                
//                if let cont = category?.cat_cntn[IndexPath(item: index, section: 0).item] {
                    
//                    Utils.appsFlyerLogging(name: "Carousal (Homepage)", values: Utils.appsFlyerContentLogging(content_parent_title: category?., content_type: "", content_id: "", content_source: "", playback_state: "", episode_title: "", content_parent_id: ""))

//                }
			}
            else {
                started = false
            }
		}
        else {
            started = false
        }
	}
    @objc func cellKeepUnmoved() {
        //MARK: This condition is for show and hide play button on banner (change as per need)
        if self.category?.auto_play == "0" /*&& Globals.isloggedIn == true */{
            Globals.cellAutoPlaying?.showPlayVideoButton()
            return
        }
        print("Globals.isAutoPlay -- \(Globals.isAutoPlay)")
        print("isCarouselVideoPlaying -- \(isCarouselVideoPlaying)")
        
//        //print("homePlayerIsPlaying:-", isCarouselVideoPlaying as Any)
        
//        if isCarouselVideoPlaying == false {
          //  Globals.cellAutoPlaying?.playVideo()  //MARK: Comment Autoplay
//            Globals.cellAutoPlaying?.videoPlayer.posterImageView?.isHidden = true
//        }else{
//            Globals.cellAutoPlaying?.videoPlayer.posterImageView?.isHidden = true
//        }
        
        
        
        
        
        
        if self.category?.auto_play == "0"/*&& Globals.isloggedIn == false*/{
           Globals.cellAutoPlaying?.showPlayVideoButton()
            return
        }else{
            if let pipController = pipController{
                if !pipController.isPictureInPictureActive{
                    Globals.cellAutoPlaying?.playVideo()
                    
                }
                
            }
            else{
                Globals.cellAutoPlaying?.playVideo()
            }
           
        }
        
    }
	
	func moveToPlayingIndex() {
		
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
			//		)
			//		DispatchQueue.main.async {
			
			if let indexPath = Globals.indexPathAutoPlaying {
//				self.collectionView.scrollToItem(at: indexPath, at: .left, animated: false)
				
				self.centeredCollectionViewFlowLayout.scrollToPage(index: indexPath.item, animated: true)
				self.pager.currentPage = indexPath.item
			}
		})
	}
}
