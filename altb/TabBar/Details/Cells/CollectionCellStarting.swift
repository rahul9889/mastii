//
//  CollectionCellStarting.swift
//  altb
//
//  Created by Raju Panwar on 05/10/22.
//

import Foundation
import UIKit

class CollectionCellStarting : UICollectionViewCell {
	
	@IBOutlet weak var collectionView : UICollectionView!
	var viewController : UIViewController?
	
	var stars : Array<ModelContentDetailActor>?
	
	override func awakeFromNib() {
		super.awakeFromNib()
	
		let nib = UINib(nibName: "CollectionCellStartingIcon", bundle: nil)
		collectionView.register(nib, forCellWithReuseIdentifier: "CollectionCellStartingIcon")
	}
}

extension CollectionCellStarting : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
	
	func numberOfSections(in collectionView: UICollectionView) -> Int {
		return 1
	}
	
	func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
		return (stars != nil) ? stars!.count : 0
	}
	
	func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
		
		let size = CGSize(width: isPad ? 185 : 122, height: isPad ? 220 : 160)
		return size
	}
	
	func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
		
		if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellStartingIcon", for: indexPath) as? CollectionCellStartingIcon {
			 
			print("cell created CollectionCellStartingIcon")
			if let stars = stars {
				let star = stars[indexPath.item]
				cell.labelName.text = star.name
				
				if ( star.image.count > 0 ) {
//                    cell.imageStarIcon.setImageWithURLAlamofire(star.image, placeholderImageName: "square")
                    cell.imageStarIcon.setImageWithURLAlamofire(star.image, placeholderImageName: "masti-placeholder1 (1)")
                }else{
//                    cell.imageStarIcon.image = UIImage(named: "square")
                    cell.imageStarIcon.image = UIImage(named: "masti-placeholder1 (1)")
                    
                }
			}
			return cell
		}
		
		return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
	}
	
	func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
		collectionView.deselectItem(at: indexPath, animated: true)
		
		if let controller = viewController {
//            let videoPlayer = VideoPlayer()
//            videoPlayer.stopPlayer()
			let story = UIStoryboard(name: "Home", bundle: nil)
			if let star = story.instantiateViewController(withIdentifier: "StarViewController") as? StarViewController {
				if let stars = stars {
					star.star = stars[indexPath.item]
				}
				controller.navigationController?.present(star, animated: true, completion: {
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pauseVideoPlayerNotification"), object: nil, userInfo: nil)
				})
			}
		}
	}
}
