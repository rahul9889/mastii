//
//  ShowsDetailViewController.swift
//  altb
//
//  Created by Raju Panwar on 05/10/22.
//

import Foundation
import UIKit

class ShowsDetailViewController : UIViewController {
	
	@IBOutlet weak var collectionView : UICollectionView!
	var contentDetail : ModelContentDetail?
	
	override func viewDidLoad() {
		super.viewDidLoad()
		navigationController?.navigationBar.tintColor = .white
		self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
		self.navigationItem.titleView = Utils.navigationTitle(title: "")
//		self.navigationController?.navigationBar.isHidden = true
		
		let collectionCell = UINib(nibName: "CollectionCellShowsDetail", bundle: nil)
		collectionView.register(collectionCell, forCellWithReuseIdentifier: "CollectionCellShowsDetail")
		
		let collectionCellStar = UINib(nibName: "CollectionCellStarting", bundle: nil)
		collectionView.register(collectionCellStar, forCellWithReuseIdentifier: "CollectionCellStarting")
		
		let collectionCellSynopsis = UINib(nibName: "CollectionCellContentDetail", bundle: nil)
		collectionView.register(collectionCellSynopsis, forCellWithReuseIdentifier: "CollectionCellContentDetail")
		
		let headerNib = UINib(nibName: "CollectionViewHeaderTitle", bundle: nil)
		collectionView.register(headerNib, forSupplementaryViewOfKind: "UICollectionElementKindSectionHeader", withReuseIdentifier: "CollectionViewHeaderTitle")
	}
    override func viewWillAppear(_ animated: Bool) {
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "show_details_page")
    }
}

extension ShowsDetailViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
	
	func numberOfSections(in collectionView: UICollectionView) -> Int {
		if let _ = contentDetail {
			return 3
		}
		return 0
	}
	
	func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
		if let content = contentDetail {
			switch (section) {
			case 0:
				return 1
			case 1:
				return 1
			case 2:
				return 1
			default:
				return 0
			}
		}
		return 0
	}
	
	func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
		
		if ( indexPath.section == 0) {
			
			if let content = contentDetail {
				
				var constraintSize = CGSize(width: 250, height: CGFloat.greatestFiniteMagnitude)
				let boundingBox = content.des.boundingRect(with: constraintSize, options: NSStringDrawingOptions.usesLineFragmentOrigin, attributes: [.font: UIFont.systemFont(ofSize: 18)], context: nil)
				constraintSize.height = ceil(boundingBox.height) + 380

				print("constraintSize =\(constraintSize)")
				return constraintSize
			}
			else {
				print("NO content detail")
				return CGSize(width: collectionView.frame.size.width, height: 200)
			}
		}
		else if ( indexPath.section == 1) {
			return CGSize(width: collectionView.frame.size.width, height: 100)
		}
		else if ( indexPath.section == 2) {
			return CGSize(width: collectionView.frame.size.width, height: 500)
		}
		else {
			
			let width = (collectionView.frame.size.width / CGFloat(itemsPerRow) ) - 8.0
			let height =  width * 13.5 / 9;
			return CGSize(width: width, height: height)
		}
	}
	
	func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
		return CGSize(width: collectionView.frame.size.width, height: 70)
	}
	
	func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
		
		if kind == UICollectionView.elementKindSectionHeader {
			if let sectionHeader = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "CollectionViewHeaderTitle", for: indexPath) as? CollectionViewHeaderTitle {
				
				sectionHeader.buttonViewAll.isHidden = true
				switch (indexPath.section) {
				case 0:
					sectionHeader.titleLable.text = ""
					
				case 1:
					sectionHeader.titleLable.text = "Starring"
				case 2:
					sectionHeader.titleLable.text = ""
				default:
					sectionHeader.titleLable.text = ""
				}
			 return sectionHeader
			}
		}
		return UICollectionReusableView()
	}
	
	func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
		
		
		if ( indexPath.section == 0) {
			if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellContentDetail", for: indexPath) as? CollectionCellContentDetail {
				
				cell.viewController = self
				if let content = contentDetail {
					cell.lableSynopsis.text = content.des
					print("cell.lableSynopsis.numberOfLines = \(cell.lableSynopsis.numberOfLines)")
				}
				return cell
			}
			else {
				return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 50, height: 250))
			}
		}
		
		else if ( indexPath.section == 1) {
			if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellStarting", for: indexPath) as? CollectionCellStarting {
				
				if let content = contentDetail {
//					cell.stars = content.staring
					cell.viewController = self
				}
				return cell
			}
			else {
				return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
			}
		}
		
		else if ( indexPath.section == 2) {
			if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellShowsDetail", for: indexPath) as? CollectionCellShowsDetail {
				
				cell.viewController = self
//				if let content = contentDetail {
//					cell.stars = content.staring
//					cell.viewController = self
//				}
				return cell
			}
			else {
				return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
			}
		}
		
		return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
	}
}
