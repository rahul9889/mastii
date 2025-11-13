//
//  PremiumViewController.swift
//  DemoIOS
//
//  Created by Rajeev Sharma on 27/09/22.
//

import UIKit
import GoogleMobileAds
import WLM3U
import SVGKit
import YouboraLib
import YouboraAVPlayerAdapter

class PremiumViewController: UIViewController {
    
    @IBOutlet weak var sideMenuBtn: UIBarButtonItem!
    @IBOutlet weak var collectionView : UICollectionView!
    @IBOutlet weak var activityIndicator : UIActivityIndicatorView!
    let refreshControl = UIRefreshControl()
    
    var homeData : ModelHomeData?
	var firstFeatureCategory: ModelHomeCategory?
    var itemSize = Dictionary<Int, CGSize>()
    
    var isLoading = false
    var OffSetCount = 0
    var MaxCount = 10
    var catId = ""
	var googleAdCellSize: [IndexPath: CGSize] = [:]
//    var status: String?
//    let animations = AnimationType.allCases

    override func viewDidLoad() {
        super.viewDidLoad()
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Premium")
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        //self.navigationItem.titleView = Utils.navigationTitle(title: "Premium")
        self.createTopMenuBar()
        
        sideMenuBtn.target = revealViewController()
        sideMenuBtn.action = #selector(revealViewController()?.revealSideMenu)
		
		let nibCar = UINib(nibName: "CollectionCellHomeCategoryCarousel", bundle: nil)
		collectionView.register(nibCar, forCellWithReuseIdentifier: "CollectionCellHomeCategoryCarousel")
		
        let nib = UINib(nibName: "CollectionCellHomeCategory", bundle: nil)
        collectionView.register(nib, forCellWithReuseIdentifier: "CollectionCellHomeCategory")
        
        let bannerNib = UINib(nibName: "CollectionCellHomeAdBanner", bundle: nil)
        collectionView.register(bannerNib, forCellWithReuseIdentifier: "CollectionCellHomeAdBanner")
        
        let nibRect = UINib(nibName: "CollectionCellHomeHorizontalRect", bundle: nil)
        collectionView.register(nibRect, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRect")
        
        let headerNib = UINib(nibName: "CollectionViewHeaderTitle", bundle: nil)
        collectionView.register(headerNib, forSupplementaryViewOfKind: "UICollectionElementKindSectionHeader", withReuseIdentifier: "CollectionViewHeaderTitle")
        
        // Register Loading Reuseable View
        let loadingReusableNib = UINib(nibName: "LoadingReusableView", bundle: nil)
        collectionView.register(loadingReusableNib, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "loadingresuableviewid")
		
		let googleAdmobNib = UINib(nibName: "CollectionCellGoogleAdBanner", bundle: nil)
		collectionView.register(googleAdmobNib, forCellWithReuseIdentifier: "CollectionCellGoogleAdBanner")

        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 40, right: 0)
        
        
        refreshControl.tintColor = UIColor.orange
        let title = NSMutableAttributedString(string: "Pull to refresh")
        let range = NSRange(location: 0, length: title.string.count)
        title.addAttribute(.font, value: UIFont(name: "GothamHTF-Medium", size: 12) as Any, range: range)
        title.addAttribute(.foregroundColor, value: UIColor.white, range: range)
        refreshControl.attributedTitle = title
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: .valueChanged)
        
        collectionView.addSubview(refreshControl)
        
        Utils.appsFlyerLogging(name: "Premiumpage", values: Utils.appsFlyerPageLogging(title: "premium"))
        
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)

    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        print("HOME viewWillAppear")
        self.navigationController?.navigationBar.isHidden = false
    }
    

    override func viewWillDisappear(_ animated: Bool) {
        
        print("HOME viewWillDisappear")
        super.viewWillDisappear(animated)
		Globals.cellAutoPlaying?.cellRemoved()
    }
    
    @objc func createTopMenuBar () {
        
        if Globals.appConfigPopups != nil {
            if let list = Globals.appConfigPopups?.PopupList.first
            {
                if let headerLogo = list.header_scroll_logo.ios_logo, headerLogo.count > 0 {
                    DispatchQueue.global().async {
                        Download().getImage(path: headerLogo) { data in
                            
                            if let d = data {
                                
                                DispatchQueue.main.async {
                                    if let image = UIImage(data: d) {
                                        let imageView = UIImageView(frame: CGRect(x: 0, y: 10, width: 53, height: 26))
//                                        imageView.image = UIImage(named: "ic_altbalaji")
                                        imageView.image = UIImage(named: "masti_169 (1)")
                                        
                                        //                                            imageView.translatesAutoresizingMaskIntoConstraints = false
                                        let widthConstraint = imageView.widthAnchor.constraint(equalToConstant: 53)
                                        let heightConstraint = imageView.heightAnchor.constraint(equalToConstant: 26)
                                        imageView.addConstraints([widthConstraint, heightConstraint])
                                        
                                        //                                            let button = UIButton(type: .custom)
                                        //                                            button.setImage(image, for: .normal)
                                        //                                            button.frame = CGRect(x: 0, y: 0, width: 53, height: 51)
                                        let barButtonItem = UIBarButtonItem(customView: imageView)
                                        barButtonItem.isEnabled = false
                                        let imgView: UIImageView  // Declare imgView here
                                        if isPad {
                                            imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 200, height: 50))
                                        } else {
                                            imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 140, height: 38))
                                        }

                                        imgView.setImageWithURLAlamofire(URL(string: Globals.appConfig?.App.first?.toolbar_ads.icon ?? ""))
                                        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tappedMe))
                                        imgView.isUserInteractionEnabled = true
                                        imgView.addGestureRecognizer(tapGestureRecognizer)
                                        let item = UIBarButtonItem()
                                        item.customView = imgView
                                        if let menu = self.navigationItem.leftBarButtonItem {
                                            
                                            self.navigationItem.leftBarButtonItems = [menu, barButtonItem, item ]
                                        }
                                    }
                                    else {
                                        if let menu = self.navigationItem.leftBarButtonItem {
                                            
                                            self.navigationItem.leftBarButtonItems = [menu]
                                        }
                                    }
                                }
                            }
                            else {
                                print("NO data")
                                if let menu = self.navigationItem.leftBarButtonItem {
                                    
                                    self.navigationItem.leftBarButtonItems = [menu]
                                }
                            }
                        }
                        
                    }
                    
                }
                else if let menu = self.navigationItem.leftBarButtonItem {
                    
                    self.navigationItem.leftBarButtonItems = [menu]
                }
            }
        }
        else if let menu = self.navigationItem.leftBarButtonItem {
            
            self.navigationItem.leftBarButtonItems = [menu]
        }
        
        
    }
    
    @objc func tappedMe() {
        if let url = Globals.appConfig?.App.first?.toolbar_ads.navigation{
            guard let ad_Url = URL(string:url) else {
                    return
            }
            UIApplication.shared.open(ad_Url, options: [:], completionHandler: nil)
        }
    }

    @objc func networkReceived(_ notification: NSNotification) {
        
        DispatchQueue.main.async {
            self.getHomeData()
        }
    }
    
    @objc func refresh(_ sender: AnyObject) {
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
            
            self.loadNetworkMessageViewController()
        }
        self.homeData = nil
        self.OffSetCount = 0
        self.isLoading = false
        
        self.getHomeData()

    }
    
    @IBAction func openSearchScreen(_ button : UIBarButtonItem) {
        (self.tabBarController as? CustomTabBarController)!.selectedIndex = 1
    }
    
    func changeHomeDataCategory(catId : String) {
        if ( self.catId == catId) {
            return
        }
        self.catId = catId
        self.homeData = nil
        self.OffSetCount = 0
        
        //self.getHomeData()

        if Utils.checkUserVaildity() {
            if Utils.checkUserSubscribeVaildity()
            {
                self.getHomeData()
            }
            else {
                self.catId = ""
                Globals.leftMenuSelectedIndex = IndexPath(row: 0, section: 0)
                (self.tabBarController as? CustomTabBarController)!.selectHome()
            }
        }
        else {
            self.catId = ""

            Globals.leftMenuSelectedIndex = IndexPath(row: 0, section: 0)
            (self.tabBarController as? CustomTabBarController)!.selectHome()
        }
    }
    
    func getHomeData() {
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            //vc.modalPresentationStyle = .fullScreen
            vc.viewController = self
           self.present(vc, animated: true)
            return
        }
        self.activityIndicator.startAnimating()
//        ProgressHUD.animate(status, .activityIndicator)

        DispatchQueue.global().async {
            HomeRequest().getHomeData(reAuthorizeForExpiredToken: true, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)", catId: self.catId) { (response, error) in
            
//            print("HOME getHomeData - \( response)")
            if let res = response as? ModelHomeData {
                
                print("res - \( res.dashboard.home_category.count)")
                
                /***************************************************************/
                let noBanner = res.dashboard.home_category.filter { category in
                    
                    return category.category_type != "google_ad_banner"
                }
                res.dashboard.home_category = noBanner
                
                print("res 2 - \( res.dashboard.home_category.count)")
                /***************************************************************/
                if self.homeData == nil {
                    self.homeData = res
					
					Globals.cellAutoPlaying = nil
					Globals.indexPathAutoPlaying = nil
					let features = res.dashboard.home_category.filter { category in
						return category.category_type == "feature_banner"
					}
					if let feature = features.first {
						self.firstFeatureCategory = feature
					}
                }
                else {
                    self.homeData?.dashboard.home_category.append(contentsOf: res.dashboard.home_category)
                }
                self.isLoading = false

                if res.dashboard.home_category.count == 0 {
                    self.isLoading = true
                }
                
                print("HOME - \( String(describing: self.homeData?.dashboard.home_category.count))")
                
                DispatchQueue.main.async {
                    
                    if self.OffSetCount > 0 {
                        self.OffSetCount = res.display_offset

                        let sections = self.collectionView.numberOfSections
                        let indexSet = IndexSet(integersIn: (sections..<(sections + res.dashboard.home_category.count)))
                        print("indexSet - \(indexSet)")
                        self.collectionView.insertSections(indexSet)
                    }
                    else  {
                        self.OffSetCount = res.display_offset

                        self.collectionView.reloadData()
                    }
                    self.activityIndicator.stopAnimating()
//                    ProgressHUD.dismiss()

                    self.refreshControl.endRefreshing()
                }
            }
            else if let e = error {
                print(e)
                DispatchQueue.main.async {
                
                   self.activityIndicator.stopAnimating()
//                    ProgressHUD.dismiss()

                   self.refreshControl.endRefreshing()
               }
                
//                Utils.showAlert(message: e) {
//
//                }
            }
        }
        }
    }
    
    func loadMoreData() {
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            //vc.modalPresentationStyle = .fullScreen
            vc.viewController = self
           self.present(vc, animated: true)
            return
        }
        if !self.isLoading {
            self.isLoading = true
            let count = self.homeData?.dashboard.home_category.count ?? 0
            if count > 2
            {
                self.OffSetCount = count
            }
            else {
                self.OffSetCount = 0
            }
            self.getHomeData()
        }
    }
	
	// MARK: - GADBannerView delegate methods
    func adViewDidReceiveAd(_ adView: BannerView) {
		print("Receive ad")

	}

	func adView(
        _ adView: BannerView,
	  didFailToReceiveAdWithError error: NSError
	) {
	  print("Failed to receive ad: \(error.localizedDescription)")
  
	}
}


extension PremiumViewController : BannerViewDelegate {
	
    func bannerViewDidReceiveAd(_ bannerView: BannerView) {
	  print("bannerViewDidReceiveAd")
	}

    func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
	  print("bannerView:didFailToReceiveAdWithError: \(error.localizedDescription)")
	}

    func bannerViewDidRecordImpression(_ bannerView: BannerView) {
	  print("bannerViewDidRecordImpression")
	}

    func bannerViewWillPresentScreen(_ bannerView: BannerView) {
	  print("bannerViewWillPresentScreen")
	}

    func bannerViewWillDismissScreen(_ bannerView: BannerView) {
	  print("bannerViewWillDIsmissScreen")
	}

    func bannerViewDidDismissScreen(_ bannerView: BannerView) {
	  print("bannerViewDidDismissScreen")
	}
}

extension PremiumViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {


    func numberOfSections(in collectionView: UICollectionView) -> Int {
        
        if let categoties = homeData?.dashboard.home_category{
            print("Count = \(categoties.count)")
            return categoties.count
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        if let category = homeData?.dashboard.home_category[section] {
            if (( category.category_type.lowercased() == "shows" )
                || ( category.category_type.lowercased() == "list" )) {
                
                return category.cat_cntn.count
            }
        }
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        
        if let categoties = self.homeData?.dashboard.home_category {
			
			let category = categoties[section]
			if ( category.category_type.lowercased() == "default" ) {
				return CGSize(width: collectionView.frame.size.width, height: (isPad ? 80 : 50))
			}
			else {
				return CGSize(width: collectionView.frame.size.width, height: (isPad ? 0 : 0))
			}
		}
        return CGSize(width: collectionView.frame.size.width, height: 5)
    }
    
    func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        
		if let category = homeData?.dashboard.home_category[indexPath.section], let cell = Globals.cellAutoPlaying {
			
			if category.cat_id == firstFeatureCategory?.cat_id {
				cell.pauseAutoPlay()
			}
		}
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        var size = CGSize(width: collectionView.frame.size.width, height: 85)
		defer {
			if let category = homeData?.dashboard.home_category[safe: indexPath.section],
			   category.category_type.lowercased() == "google_ad_banner" {
				googleAdCellSize[indexPath] = size
			}
		}
        if let category = homeData?.dashboard.home_category[indexPath.section]{
            
            
            let sizeTemp = ThumbLayoutHelper().getItemSizeForCategory(multipleLayout: category.multiple_layout, containerWidth: collectionView.frame.size.width)
            itemSize[indexPath.section] = sizeTemp
            
            if (( category.category_type.lowercased() == "shows" )
                || ( category.category_type.lowercased() == "list" )) {
                
                return sizeTemp
            }
            else {
                size.height = CGFloat(sizeTemp.height)
            }
            
            print("sizeForItemAt HOME -\(category.cat_name) - \(size)")
			if (( category.category_type.lowercased() == "custom_ad_banner" ) || ( category.category_type.lowercased() == "google_ad_banner" )) {
				size.height = size.height/4
			}
			else if ( category.category_type.lowercased() == "feature_banner" ) {
                size.height += 26
				size.height = size.height / (isPad ? 1.0 : 1.0)
			}
            return size
            
        }
        print("size - \(size)")
        return size
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        
        if kind == UICollectionView.elementKindSectionHeader {
            if let sectionHeader = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "CollectionViewHeaderTitle", for: indexPath) as? CollectionViewHeaderTitle {
				
				if isPad {
					sectionHeader.titleLable.font = UIFont(name: "GothamHTF-Medium", size: 20)
					sectionHeader.buttonViewAll.titleLabel?.font = UIFont(name: "GothamHTF-Medium", size: 20)
				}
                if let categoties = self.homeData?.dashboard.home_category{
                    
                    let category = categoties[indexPath.section]
                    if ( category.category_type.lowercased() == "default" ) {
                        let name = category.cat_name
                        sectionHeader.titleLable.text = name
                        sectionHeader.buttonViewAll.isHidden = false
                    }
                    else {
                        sectionHeader.titleLable.text = ""
                        sectionHeader.buttonViewAll.isHidden = true
                    }
//                    let name = category.cat_name
//                    sectionHeader.titleLable.text = name
                    
                    sectionHeader.section = indexPath.section
                    sectionHeader.viewController = self
                }
                
             return sectionHeader
            }
        }
     
        return UICollectionReusableView()
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        
        if let category = homeData?.dashboard.home_category[indexPath.section]{
            
            print("cellForItemAt - \(indexPath) \(category.category_type)")
			if ( category.category_type.lowercased() == "google_ad_banner" ) {

				if let reusableAdCell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellGoogleAdBanner", for: indexPath) as? CollectionCellGoogleAdBanner {
					reusableAdCell.contentView.backgroundColor = UIColor.white
					// Remove previous GADBannerView from the content view before adding a new one.
					for subview in reusableAdCell.contentView.subviews {
					  subview.removeFromSuperview()
					}
					
					let size = googleAdCellSize[indexPath] ?? CGSize(width: collectionView.frame.size.width, height: 70)
                    let adView = BannerView(adSize: adSizeFor(cgSize: size))
					adView.adUnitID = Constants.auth.AdMobUnitID
					adView.rootViewController = self
					adView.delegate = self
					reusableAdCell.addSubview(adView)
                    let adRequest = Request()
					adView.load(adRequest)
					return reusableAdCell
				}
			}
			
			else if ( category.category_type.lowercased() == "custom_ad_banner" ) {
				
				if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeAdBanner", for: indexPath) as? CollectionCellHomeAdBanner {
					
					print("cell created")
					cell.imageThumb.setImageWithURLAlamofire(category.thumb, placeholderImageName: "masti-placeholder1 (1)")
					return cell
				}
				
			}
            else if (( category.category_type.lowercased() == "shows" )
            || ( category.category_type.lowercased() == "list" )) {
				
				if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRect", for: indexPath) as? CollectionCellHomeHorizontalRect {
					 
					print("cell created CollectionCellHomeHorizontalRect")
					
					
					let cont = category.cat_cntn[indexPath.item]
					
					let (layout, slider) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: category.multiple_layout)
                    if Network.reachability?.status == .unreachable{
                        print("Hello")
                    }else{
//                        if Globals.isSubscribe != true {
                            if ( cont.access_type == "paid" ) {
                                if let urlString = Globals.appConfig?.App.first?.crown_logo, let url = URL(string: urlString) {
                                    let session = URLSession.shared
                                    let task = session.dataTask(with: url) { data, response, error in
                                        // Check for errors and data
                                        guard let data = data, error == nil else {
                                            // Handle error
                                            return
                                        }
                                        
                                        // Convert data to SVGKImage
                                        if let receivedImage = SVGKImage(data: data), let uiImage = receivedImage.uiImage {
                                            // Update UI on the main thread
                                            DispatchQueue.main.async {
                                                cell.imagePremium.image = uiImage
                                            }
                                        }
                                    }
                                    
                                    // Resume the task
                                    task.resume()
                                }
                                cell.imagePremiumFree.isHidden = true
                                cell.imagePremium.isHidden = false
                                if ( slider == 1 ) {
                                    cell.premiumTop.constant = 50
                                }
                            }
                            else {
                                cell.imagePremium.isHidden = true
                                cell.imagePremiumFree.isHidden = false
                                cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
                            }
//                        }else{
//                            cell.imagePremium.isHidden = true
//                            cell.imagePremiumFree.isHidden = true
//                        }
                    }
					if let layout_thumbs = cont.layout_thumbs {
						if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
							
							if (layout == "circle") {
								DispatchQueue.main.async {
									cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
								}
							}
							cell.downloadShowImage(imagePath: imagePath)
						}
						else {
							print("NO imagepath")
						}

					}
					return cell
				}
			}
			else if (( category.category_type.lowercased() == "feature_banner" ) && (category.cat_id == firstFeatureCategory?.cat_id)) {
				
				if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeCategoryCarousel", for: indexPath) as? CollectionCellHomeCategoryCarousel {
					
					cell.viewController = self
					if let firstFeature = firstFeatureCategory {
						if category.cat_id == firstFeature.cat_id {
							cell.isFirstFeature = true
						}
					}
						
						var sizeTemp : CGSize
						if let size = itemSize[indexPath.section] {
							sizeTemp = size
						}
						else {
							sizeTemp = ThumbLayoutHelper().getItemSizeForCategory(multipleLayout: category.multiple_layout, containerWidth: collectionView.frame.size.width)
						}
						cell.itemSize = sizeTemp
					cell.category = category
//						cell.content = category.cat_cntn
					let (layout, slider) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: category.multiple_layout)
						cell.layout = layout
					cell.slider = slider
//					cell.setPageController()
					if ( indexPath.section == 0) {
						DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
							cell.showGenere(index: 0)
						}
					}
					else {
						cell.hideGenre()
					}
//					cell.collectionView.reloadData()
					cell.moveToPlayingIndex()
					return cell
				}
			}
            else {
				
				if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeCategory", for: indexPath) as? CollectionCellHomeCategory {
					
					cell.viewController = self
					print("cell created")
						
						var sizeTemp : CGSize
						if let size = itemSize[indexPath.section] {
							sizeTemp = size
						}
						else {
							sizeTemp = ThumbLayoutHelper().getItemSizeForCategory(multipleLayout: category.multiple_layout, containerWidth: collectionView.frame.size.width)
						}
						cell.itemSize = sizeTemp
					cell.category = category
//						cell.content = category.cat_cntn
					let (layout, slider) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: category.multiple_layout)
						cell.layout = layout
					cell.slider = slider
					cell.setPageController()
					if ( indexPath.section == 0) {
//						DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//							cell.showGenere(index: 0)
//						}
					}
					else {
						cell.hideGenre()
					}
//						cell.layout = category.multiple_layout.last!.layout
//					if ( category.category_type.lowercased() == "default" ) {
//
//						cell.collectionView.contentInset = UIEdgeInsets(top: 0, left: 24, bottom: 0, right: 24)
//						cell.collectionView.setContentOffset(CGPoint(x: 24, y: 0), animated: false)
//					}
//					else {
//
//						cell.collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
//					}
						cell.collectionView.reloadData()
					return cell
				}
				
			}
        }
        if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeAdBanner", for: indexPath) as? CollectionCellHomeAdBanner {
            return cell
        }

         return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        collectionView.deselectItem(at: indexPath, animated: true)
        if let category = homeData?.dashboard.home_category[indexPath.section]{
            
            if ( category.category_type.lowercased() == "custom_ad_banner" ) {
                
                if let url = URL(string: category.ad_url) {
                    
                    if  UIApplication.shared.canOpenURL(url) {
                        
                        
                        UIApplication.shared.open(url, options: [:], completionHandler: nil)
                    }
                }
            }
            else if (( category.category_type.lowercased() == "shows" )
                     || ( category.category_type.lowercased() == "list" )) {
                  
				let cont = category.cat_cntn[indexPath.item]
				if let published = cont.content_publish, let country = Globals.locationModel {
                    let userCountryCode = country.countryCode?.uppercased() ?? ""
                    let filtered = published.filter { item in
                        return (item.country_code.uppercased() == userCountryCode || item.country_code.uppercased() == "A" || (item.country_code.uppercased() == "ROW" && userCountryCode != "IN"))
                    }
                    if filtered.count > 0 || published.count == 0 {
						contentSelected(contentId: cont.id)
					}
					else {
                        Utils.showMessagePop(message: (Globals.appConfigPopups?.PopupList.first?.countryRestriction.description?.text) ?? "Sorry, this content is not available at your current location.", type: 1)
					}
				}
              }
        }
    }
    
    func viewAllClickedAt(_ index : Int) {
        
        print("viewAllClickedAt - \(index)")
        
        if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ViewAllViewController") as? ViewAllViewController {
            
            if let categoties = homeData?.dashboard.home_category{
                
                contentDetail.category = categoties[index]
            }
            self.navigationController?.pushViewController(contentDetail, animated: true)
        }
    }
    func contentSelected(contentId : String) {
        
        print("contentSelected - \(contentId)")
        if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
            
            contentDetail.contentId = contentId
            
            self.navigationController?.pushViewController(contentDetail, animated: true)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
		
		if let category = homeData?.dashboard.home_category[indexPath.section], let cell = Globals.cellAutoPlaying {
			
			if category.cat_id == firstFeatureCategory?.cat_id {
				cell.resumeAutoPlay()
			}
		}
        if self.homeData != nil {
            if indexPath.section == (self.homeData?.dashboard.home_category.count)! - 1 && self.isLoading == false {
                self.loadMoreData()
            }
        }
    }
    
    func itemRemovedFromContinueWatching( removeContent: ModelHomeCategoryContent) {
            
            if let data = self.homeData {
                
                if let continueIndex = data.dashboard.home_category.firstIndex(where: { category in
                    if ( category.category_type.lowercased() == "continue_watching") {
                        return true
                    }
                    return false
                }) {
                    
                    let continueWatchings = data.dashboard.home_category[continueIndex]
                    
                    if let removedIndex = continueWatchings.cat_cntn.firstIndex(where: { content in
                        if ( content.id == removeContent.id) {
                            return true
                        }
                         return false
                    }) {
                        
                        continueWatchings.cat_cntn.remove(at: removedIndex)
                        
                        data.dashboard.home_category[removedIndex] = continueWatchings
                        
                        self.homeData = data
                        DispatchQueue.main.async {
                            if continueWatchings.cat_cntn.count == 0 {
                                                        data.dashboard.home_category.remove(at: continueIndex)
                                                        self.homeData = data
                                                        self.collectionView.reloadData()
                                                    }
                                                    else {
                                                        self.collectionView.reloadSections(IndexSet(integer: 1))
                                                    }
                            
                        }
                    }
                }
            }
        }
    
}


