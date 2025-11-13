//
//  HomeViewController.swift
//  DemoIOS
//
//  Created by Rajeev Sharma on 27/09/22.
//

import UIKit
import AVFoundation
//import GoogleCast
import GoogleMobileAds
import SVGKit
import AVKit
import YouboraLib
import YouboraAVPlayerAdapter
import Alamofire
import Foundation
import FirebaseAnalytics
import SwiftyGif

class HomeViewController: UIViewController,NoNetworkMessagePopUpViewControllerDelegate, SwiftyGifDelegate {
    
    @IBOutlet weak var sideMenuBtn: UIBarButtonItem!
    @IBOutlet weak var collectionView : UICollectionView!
    @IBOutlet weak var activityIndicator : UIActivityIndicatorView!
    let refreshControl = UIRefreshControl()
   // private var sessionManager: GCKSessionManager!
    var selectedUrl: String = ""
    var selectedTitle: String = ""
    var homeData: ModelHomeData?
    var firstFeatureCategory: ModelHomeCategory?
    var itemSize = Dictionary<Int, CGSize>()
    var isWatchNow = false
    var totalCount = 0
    var isLoading = false
    var OffSetCount = 0
    var MaxCount = 10
    var catId = ""
    var isCastClicked = false
    var googleAdCellSize: [IndexPath: CGSize] = [:]
    var carouselCell: CollectionCellHomeCategoryCarousel?
    var isRefreshingData = false
    // Define a flag to indicate whether pagination data is pending
    //    var isPaginatingData = false
    // Define boolean flags to track request states
    var isLoadMoreInProgress = false
    var isRefreshInProgress = false
    
    var continueWatchingData : ModalContinueWatchingData?
    var homeLanguageData : ModalHomeLanguageData?
    var genreData: ModalGenreData?
    var masterSyncApiData : MasterSyncModel?
    var isContinueWatchingRefresh : Bool = false
    var isPausedFromScroll : Bool = false
    var showLimit = 0
    var isFetchingData = false
    
    var homeApiUrlSession : URLSession?
    
    var isHorizontalScrollingEnabled = false
    
    var obs: NSKeyValueObservation?
    
    var loadMoreDebouncer: Debouncer?
    
    var apiTask : URLSessionDataTask?
    var isShowAdd = false
    var pendingRequestWorkItem: DispatchWorkItem?
    //    var status: String?
    //    let animations = AnimationType.allCases
    var gifImageView: UIImageView!
//    var viewback = UIView()
    var transactionList = [ModelTransactionHistory]()
    var currentPackage: ModelTransactionHistory?
    var noNetworkTimer: Timer?
    var isPopupVisible = false
    
    
    var content_id_deeplink : String?
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        //sessionManager = GCKCastContext.sharedInstance().sessionManager
    }
//    func stopAnimatingActivityIndicator() {
//        
//        self.viewback.isHidden = true
//        
//        self.activityIndicator.stopAnimating()
//        
//    }
//    
//    
//    func startAnimaingIndicator() {
//        
//        self.viewback.isHidden = false
//        
//        self.activityIndicator.startAnimating()
//        
//    }
    override func viewDidLoad() {
        
        super.viewDidLoad()
        fetchTransactionDetails()
        
        if #available(iOS 13.0, *) {
                    let appearance = UINavigationBarAppearance()
                    appearance.configureWithOpaqueBackground()
                    appearance.backgroundColor = UIColor(red: 16, green: 14, blue: 34, alpha: 0) // Set your desired color here
                    
                    // Customize title color if needed
                    appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
                    appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]

                    navigationController?.navigationBar.standardAppearance = appearance
                    navigationController?.navigationBar.scrollEdgeAppearance = appearance

                    // Optionally customize tint color of bar button items
                    navigationController?.navigationBar.tintColor = UIColor.white
                } else {
                    // Fallback for earlier iOS versions
                    self.navigationController?.navigationBar.barTintColor = UIColor.blue // Set your desired color here
                    self.navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
                }
        
        
        
        
        
        let analyticsManager = AnalyticsManager.shared
        analyticsManager.logEvent(eventId: "DASHBOARD_SCREEN", parameters: [
                                "user-Id": Globals.LookUpuserId as NSObject,
                                "Device": "ios" as NSObject
                            ])
        
        
        let customView = UIImageView(frame: CGRect(x: 0, y: 0, width: 60, height: 40))
        customView.image = UIImage(named: "masti_169 (1)")
        customView.widthAnchor.constraint(equalToConstant: 60).isActive = true
        customView.heightAnchor.constraint(equalToConstant: 40).isActive = true
        customView.contentMode = .scaleAspectFit
        let customBarButtonItem = UIBarButtonItem(customView: customView)
       // navigationItem.leftBarButtonItem = customBarButtonItem
        
        
        let dimensions = ["" : ""]
        let values = ["" : NSNumber(0)]
        let topLevelDimensions = ["" : ""]
        
//        GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Homepage", dimensions: dimensions, values: values, topLevelDimensions: topLevelDimensions)
        
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
//        DispatchQueue.main.async {
//            if let catId = Globals.leftMeneCatVod.first?.id {
//                //print("catgory_view_did_load",catId)
//                self.catId = catId
//            }
//        }
//        if let catId = Globals.leftMeneCatVod.first?.id {
//            //print("catgory_view_did_load",catId)
//            self.catId = catId
//        }
//        sideMenuBtn.target = revealViewController()
//        sideMenuBtn.action = #selector(revealViewController()?.revealSideMenu)
        
        //        collectionView.contentInset = UIEdgeInsets(top: 20, left: 0, bottom: 0, right: 0)
        
        let nib = UINib(nibName: "CollectionCellHomeCategory", bundle: nil)
        collectionView.register(nib, forCellWithReuseIdentifier: "CollectionCellHomeCategory")
        
        let nibCar = UINib(nibName: "CollectionCellHomeCategoryCarousel", bundle: nil)
        collectionView.register(nibCar, forCellWithReuseIdentifier: "CollectionCellHomeCategoryCarousel")
        
        let bannerNib = UINib(nibName: "CollectionCellHomeAdBanner", bundle: nil)
        collectionView.register(bannerNib, forCellWithReuseIdentifier: "CollectionCellHomeAdBanner")
        
        let nibRect = UINib(nibName: "CollectionCellHomeHorizontalRect", bundle: nil)
        collectionView.register(nibRect, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRect")
        
        let headerNib = UINib(nibName: "CollectionViewHeaderTitle", bundle: nil)
        collectionView.register(headerNib, forSupplementaryViewOfKind: "UICollectionElementKindSectionHeader", withReuseIdentifier: "CollectionViewHeaderTitle")
        
        // Register Loading Reuseable View
        let loadingReusableNib = UINib(nibName: "LoadingReusableView", bundle: nil)
        collectionView.register(loadingReusableNib, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "loadingresuableviewid")
        
        collectionView.contentInset = UIEdgeInsets(top: (isPad ? 0:0), left: 0, bottom: 40, right: 0)
        collectionView.contentOffset = .zero
        let googleAdmobNib = UINib(nibName: "CollectionCellGoogleAdBanner", bundle: nil)
        collectionView.register(googleAdmobNib, forCellWithReuseIdentifier: "CollectionCellGoogleAdBanner")
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleAppDidEnterBackground), name: NSNotification.Name("AppDidEnterBackground"), object: nil)
        
        
        
        refreshControl.tintColor = UIColor.orange
        let title = NSMutableAttributedString(string: "Pull to refresh")
        let range = NSRange(location: 0, length: title.string.count)
        title.addAttribute(.font, value: UIFont(name: "GothamHTF-Medium", size: 12) as Any, range: range)
        title.addAttribute(.foregroundColor, value: UIColor.white, range: range)
        refreshControl.attributedTitle = title
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: .valueChanged)
        refreshControl.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 50, leading: 0, bottom: 0, trailing: 0)
        collectionView.addSubview(refreshControl)
        
        NotificationCenter.default.addObserver(self, selector: #selector(createTopMenuBar), name: NSNotification.Name(rawValue: "SubscribeInfoNotification"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.refreshCurrentPage), name: NSNotification.Name(rawValue: "RefreshHome"), object: nil)
        
     
        NotificationCenter.default.addObserver(self, selector: #selector(reloadHome(_:)), name: NSNotification.Name(rawValue: "ReloadHomeNotification"), object: nil)
        
        
      //  Utils.appsFlyerLogging(name: "Homepage", values: Utils.appsFlyerPageLogging(title: "home"))
        
        NotificationCenter.default.addObserver(self, selector: #selector(continueWatchingUpdateNotification), name: NSNotification.Name(rawValue: "continueWatchingRefresh"), object: nil)
        
    
        self.listenVolumeButton()
        
        
        HomeRequest().getLeftMenuData { [self] (response, error) in
            DispatchQueue.main.async {
            }
            if let res = response as? ModelLeftMenu {
                
                Globals.leftMeneCatVod.removeAll()

                Globals.leftMeneCatVod.append(contentsOf: res.cat.vod)
                print("Left Menu Items. - \( res.cat.vod.map { $0.name })")
                print("Left Menu IDs. - \( res.cat.vod.map { $0.id })")
            
                self.catId = Globals.leftMeneCatVod.first!.id
                print("HomeViewController - catID  =  \(catId)")
                getHomeData()
                
                DispatchQueue.main.async {
                    self.collectionView.reloadData()
                }
                
                //        AppUpdater.shared.showUpdate(withConfirmation: true)
                
                loadMoreDebouncer = Debouncer(delay: 0) { [weak self] in
                    self?.loadMoreData()
                }

              
                
            }
            else if let e = error {
                print(e)
            }
//            self.activityIndicator.stopAnimating()
        }
        
//        viewback = UIView(frame: UIScreen.main.bounds)
//        viewback.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.0)
//        viewback.frame = CGRect(x: 0, y: -400, width: self.view.frame.size.width, height:  600)
//        self.navigationController?.view.addSubview(viewback)
        startNetworkCheck()
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { success, _ in
            guard success else {
                return
            }
            print("Success in APNS registry")
        }
        
        if Globals.navigationFromDeepLink{
            print(Globals.navigationFromDeepLinkUrl)
            let urlString = "\(Globals.navigationFromDeepLinkUrl)"
            if let url = URL(string: urlString) {
                let id = url.lastPathComponent
                print("ContentId == ",id)
                self.content_id_deeplink = id
               
            }
        }else{
            
        }
        redirectWithDeepLinkUrl()
    }
    
    
    
    func redirectWithDeepLinkUrl() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
                if Globals.navigationFromDeepLink, let deepLinkUrl = Globals.navigationFromDeepLinkUrl {
                    if let url = URL(string: deepLinkUrl), let lastPathComponent = url.pathComponents.last {
                        Globals.navigationFromDeepLink = false
                        
                        if url.pathComponents.contains("feels") {
                            print("Reels")
                            if let _ = Int(lastPathComponent){
                                self.navigateToFeelsScreen(with: lastPathComponent)
                            }
                        }else if let _ = Int(lastPathComponent) {
                            self.navigateToContentScreen(with: lastPathComponent)
                        } else {
                            self.navigateToScreen(for: lastPathComponent)
                        }
                    } else {
                        print("Invalid URL structure")
                    }
                }
            }
        }

        func navigateToContentScreen(with contentID: String) {
            if let contentDetailVC = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                contentDetailVC.contentId = contentID
                self.navigationController?.pushViewController(contentDetailVC, animated: true)
            }
        }
    func navigateToFeelsScreen(with contentID: String) {
        if let contentDetailVC = self.storyboard?.instantiateViewController(withIdentifier: "ReelsViewViewController") as? ReelsViewViewController {
            Globals.reelsFromDeeplink = true
            self.navigationController?.pushViewController(contentDetailVC, animated: true)
        }
    }
        func navigateToScreen(for path: String) {
            switch path {
            case "subscribe":
                navigateToSubscriptionScreen()
            case "about-us":
                navigateToAboutusScreen()
            case "corporate":
                navigateToContactusScreen()
            case "privacy-policy":
                navigateToPrivacyPolicy()
            case "termsofUse":
                navigateToTermsOfUse()
            default:
                break
            }
        }
        func navigateToSubscriptionScreen() {
            
            if Globals.isSubscribe {
                Globals.loadTime = Date().currentTimeMillis()
                Globals.cellAutoPlaying?.stopPayers()
                let _ = Utils.checkUserSubscribeVaildityPush(viewController: self)
            } else {
                let story = UIStoryboard(name: "Login", bundle: nil)
                if let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController") as? SubscriptionViewController{
                    screen.navigationController?.navigationBar.isHidden = false
                    if let navController = self.navigationController {
                        navController.pushViewController(screen, animated: true)
                    }
                }
            }
        }

        func navigateToAboutusScreen() {
                let story = UIStoryboard(name: "SideMenu", bundle: nil)
                if let screen = story.instantiateViewController(withIdentifier: "AboutViewController") as? AboutViewController {
                    screen.navigationController?.navigationBar.isHidden = false
                    if let navController = self.navigationController {
                        navController.pushViewController(screen, animated: true)
                    }
                }
        }
    func navigateToPrivacyPolicy() {
            let story = UIStoryboard(name: "Login", bundle: nil)
        if let screen = story.instantiateViewController(withIdentifier: "PrivacyPolicyViewController") as? PrivacyPolicyViewController {
                screen.navigationController?.navigationBar.isHidden = false
                if let navController = self.navigationController {
                    navController.pushViewController(screen, animated: true)
                }
            }
    }
    
    func navigateToTermsOfUse() {
            let story = UIStoryboard(name: "Login", bundle: nil)
        if let screen = story.instantiateViewController(withIdentifier: "TermsOfUseViewController") as? TermsOfUseViewController {
                screen.navigationController?.navigationBar.isHidden = false
                if let navController = self.navigationController {
                    navController.pushViewController(screen, animated: true)
                }
            }
    }
    
    func navigateToContactusScreen() {
        
        if !Globals.isloggedIn {
            let story = UIStoryboard(name: "Login", bundle: nil)
            let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
            let navigationController = UINavigationController(rootViewController: vc)
            navigationController.modalPresentationStyle = .fullScreen
            UIApplication.topViewController()?.present(navigationController, animated: true)
        }
        else{
            let story = UIStoryboard(name: "SideMenu", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "ContactUssViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
    }

    func startNetworkCheck() {
        noNetworkTimer = Timer.scheduledTimer(timeInterval: 5.0, target: self, selector: #selector(checkNetworkStatus), userInfo: nil, repeats: true)
    }
    
    @objc func checkNetworkStatus() {
        let isNetworkAvailable = checkNetworkAvailability()
        if !isNetworkAvailable && !isPopupVisible {
            openNetworkPopUp()
        }
    }
    func checkNetworkAvailability() -> Bool {
        return true
    }
    
    @objc func fbButtonPressed() {

        if let searchView = UIStoryboard(name: "Login", bundle: nil).instantiateViewController(withIdentifier: "SubscriptionViewController") as? SubscriptionViewController {
            self.navigationController?.pushViewController(searchView, animated: true)
        }
    }
   
    @objc func handleAppDidEnterBackground() {
        self.isPausedFromScroll = false
        Globals.cellAutoPlaying?.pauseAutoPlay()
    }
   
    
    func listenVolumeButton(){
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setActive(true, options: [])
            audioSession.addObserver(self, forKeyPath: "outputVolume",
                                     options: NSKeyValueObservingOptions.new, context: nil)
            //              self.sliderVolume.value = audioSession.outputVolume
            
        } catch {
            //print("Error")
        }
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        
        if keyPath == "outputVolume"{
            let audioSession = AVAudioSession.sharedInstance()
            
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "setPlayerAudioValue"), object: nil, userInfo: ["playerAudioValue": audioSession.outputVolume])
            
            //            //print("NeerajAudio-:",audioSession.outputVolume)
        }
    }
    
    
    @objc func castButtonTapped() {
//        DispatchQueue.main.async {
//            self.activityIndicator.startAnimating()
//        }
//        DispatchQueue.main.async {
//            if self.sessionManager.currentCastSession != nil{
//                let url = URL(string: self.selectedUrl)
//                guard let mediaUrl = url else{
//                    //print("invalid mediaUrl")
//                    return
//                }
//                let metadata = GCKMediaMetadata(metadataType: .generic)
//                metadata.setString(self.selectedTitle, forKey: kGCKMetadataKeyTitle)
//                let mediaInfoBuilder = GCKMediaInformationBuilder(contentURL: mediaUrl)
//                mediaInfoBuilder.contentType = "application/x-mpegURL"
//                mediaInfoBuilder.metadata = metadata
//                let mediaInfo = mediaInfoBuilder.build()
//                let options = GCKMediaLoadOptions()
//                options.autoplay = true
//                if let request = self.sessionManager.currentSession?.remoteMediaClient?.loadMedia(mediaInfo){
//                    request.delegate = self
//                    //                self.isCastClicked = true
//                }
//                GCKCastContext.sharedInstance().presentDefaultExpandedMediaControls()
//            }else{
//                //print("No device is connected yet")
//            }
//            self.activityIndicator.stopAnimating()
//        }
    }
    
    @objc func reloadHome(_ notification: NSNotification) {
        self.homeData = nil
        self.carouselCell = nil
        //        Globals.cellAutoPlaying = nil
        //        Globals.indexPathAutoPlaying = nil
        self.OffSetCount = 0
        self.totalCount = 0
        DispatchQueue.main.async { [self] in
            self.getHomeData()
            self.collectionView.reloadData()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tabBarController?.tabBar.isHidden = false
        self.navigationController?.navigationBar.isHidden = false
        Globals.loadTime = Date().currentTimeMillis()
        Globals.isFromDownload = false
        //Globals.cellAutoPlaying?.resumeAutoPlay()
        if isPhone{
            print("iphone")
            
        }else{
            print("Not iphone")
        }
        collectionView.setContentOffset(CGPoint(x: collectionView.contentOffset.x, y: collectionView.contentOffset.y + 0.3), animated: false)
        //print("HOME viewWillAppear")
        self.navigationController?.navigationBar.isHidden = false
        if Globals.isClearAll == true {
            self.refresh(self)
            Globals.isClearAll = false
        }
        self.createTopMenuBar()
        //print("CollectionCellHomeCategory scrollViewWillBeginDragging")
        // Resume auto-playing if subscribeNowButtonClick was called
        if let autoPlaying = Globals.cellAutoPlaying {
            //            autoPlaying.resumeAutoPlay()
        } else {
            Globals.cellAutoPlaying = nil
        }
        Globals.indexPathAutoPlaying = nil
        if Globals.isSubscribe{
//           print("Subscribe user")
//            let button = UIButton(type: .custom)
//                    button.setImage(UIImage(named: "145x145 2"), for: .normal)
//                    button.frame = CGRect(x: 0, y: 0, width: 10, height: 10)
//
//                    button.imageView?.contentMode = .scaleAspectFit
//                    let barButton = UIBarButtonItem(customView: button)
//                    self.navigationItem.rightBarButtonItem = barButton
            print("Subscribe user")

            // Create the button
            let button = UIButton(type: .custom)
            button.setImage(UIImage(named: "145x145 2"), for: .normal)
            button.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
            button.imageView?.contentMode = .scaleAspectFit

            // Wrap the button in a container view
            let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
            containerView.addSubview(button)
            button.translatesAutoresizingMaskIntoConstraints = false

            // Center the button within the container view
            NSLayoutConstraint.activate([
                button.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
                button.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
                button.widthAnchor.constraint(equalToConstant: 30),
                button.heightAnchor.constraint(equalToConstant: 30)
            ])

            // Create a flexible spacer to add padding
            let spacer = UIBarButtonItem(barButtonSystemItem: .fixedSpace, target: nil, action: nil)
            spacer.width = 30 // Set the spacing to 10 points

            // Create the UIBarButtonItem using the container view
            let barButton = UIBarButtonItem(customView: containerView)

            // Add the spacer and the button to the navigation bar
            self.navigationItem.rightBarButtonItems = [spacer, barButton]


        }
        else{
            
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0){
            ForceUpdateAppVersion.checkVersionUpdate()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        
        //print("HOME viewWillDisappear")
        super.viewWillDisappear(animated)
        //        Globals.cellAutoPlaying?.cellRemoved()
        //        if let cell = Globals.cellAutoPlaying, !cell.videoPlayer.isFullScreen {
        //            Globals.cellAutoPlaying?.pauseAutoPlay()
        //        }
        self.isPausedFromScroll = false
        Globals.cellAutoPlaying?.pauseAutoPlay()
    }
    override func viewDidDisappear(_ animated: Bool) {
    }
    override func viewDidAppear(_ animated: Bool) {
//        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
//            guard let self = self else { return }
//            self.collectionView.collectionViewLayout.invalidateLayout()
//            self.collectionView.reloadData()
//        }
    }
    @objc func createTopMenuBar () {
        
        if Globals.isSubscribe == false {
            if Network.reachability?.status != .unreachable
            {
                DispatchQueue.global(qos: .background).async {
                    
                    HTTPRequests.getSubscribedPackage { response in
                        if let res = response {
                            Globals.activeSubscribe = res
                            Globals.isSubscribe = res.is_subscriber == "1" ? true : false
                           // self.activityIndicator.startAnimating()
                            DispatchQueue.main.async { [self] in
                                
                                if Globals.isSubscribe == true {
                                    self.createTopMenuBar()
                                }
                                else {
                                    self.subscribeButtonAdded()
                                }
                               
                            }
                        }
                        else {
                            DispatchQueue.main.async { [self] in
                                self.subscribeButtonAdded()
                                
                            }
                        }
                    }
                    
                }
            }
        }
        else {
            if Globals.appConfigPopups != nil {
                if let list = Globals.appConfigPopups?.PopupList.first
                {
                    if let headerLogo = list.header_logo.logo, headerLogo.count > 0 {
                       // self.activityIndicator.startAnimating()
                        DispatchQueue.main.async { [self] in
                            Download().getImage(path: headerLogo) { data in
                                if let d = data {
                                    if let image = UIImage(data: d) {
                                       // self.activityIndicator.startAnimating()
                                        DispatchQueue.main.async { [self] in
                                            let imageView = UIImageView(frame: CGRect(x: 0, y: 10, width: 53, height: 26))
                                            imageView.image = image
                                            imageView.contentMode = .scaleAspectFit // Set content mode to maintain aspect ratio
                                            
                                            // Set up image view constraints
                                            let widthConstraint = imageView.widthAnchor.constraint(equalToConstant: 70)
                                            let heightConstraint = imageView.heightAnchor.constraint(equalToConstant: 30)
                                            NSLayoutConstraint.activate([widthConstraint, heightConstraint])
                                            
                                            let barButtonItem = UIBarButtonItem(customView: imageView)
                                            barButtonItem.isEnabled = false
                                            
                                            let imgView: UIImageView
                                            if isPad {
                                                imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 200, height: 50))
                                            } else {
                                                imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 90, height: 30))
                                            }
                                            
                                            // Load image asynchronously
                                            if let url = URL(string: Globals.appConfig?.App.first?.toolbar_ads.icon ?? "") {
                                                imgView.setImageWithURLAlamofire(url)
                                            }
                                            imgView.contentMode = .scaleAspectFit // Set content mode to maintain aspect ratio
                                            
                                            let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tappedMe))
                                            imgView.isUserInteractionEnabled = true
                                            imgView.addGestureRecognizer(tapGestureRecognizer)
                                            let item = UIBarButtonItem(customView: imgView)
                                            
                                            // Create a stack view
                                            let stackView = UIStackView(arrangedSubviews: [barButtonItem.customView!, item.customView!])
                                            stackView.axis = .horizontal
                                            stackView.spacing = 8
                                            
                                            // Update left bar button items
                                            if let menu = self.navigationItem.leftBarButtonItem {
                                                self.navigationItem.leftBarButtonItems = [menu, UIBarButtonItem(customView: stackView)]
                                            }
                                        }
                                    } else {
                                        if let menu = self.navigationItem.leftBarButtonItem {
                                            self.navigationItem.leftBarButtonItems = [menu]
                                        }
                                    }
                                } else {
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
        
    }
    
    
    
//    func subscribeButtonAdded () {
//        let subscribeNowButton = UIButton()
//        subscribeNowButton.titleLabel?.font = UIFont(name: "GothamHTF-Medium", size: 12)
//        subscribeNowButton.setTitleColor(UIColor(hex: 0xFF9600), for: UIControl.State.normal)
//        subscribeNowButton.setTitle("Subscribe Now", for: UIControl.State.normal)
//        subscribeNowButton.frame = CGRect(x: 0, y: 0, width: 100, height: 30)
//        subscribeNowButton.backgroundColor = .clear
//        subscribeNowButton.layer.cornerRadius = 2
//        subscribeNowButton.layer.borderWidth = 1
//        subscribeNowButton.layer.borderColor = UIColor(hex: 0xFF9600).cgColor
//        subscribeNowButton.addTarget(self, action: #selector(subscribeNowButtonClick(_:)), for: .touchUpInside)
//        let item = UIBarButtonItem()
//        item.customView = subscribeNowButton
//        if Globals.appConfig?.App.first?.toolbar_ads.is_allow == 0{
//            if let menu = self.navigationItem.leftBarButtonItem {
//                
////                let iconFilename: String = "ic_altbalaji"
//                let iconFilename: String = "masti_169 (1)"
//                let image = UIImage(named: iconFilename)?.withRenderingMode(.alwaysOriginal)
//                let barButtonItem = UIBarButtonItem(image: image,
//                                                    style: .plain,
//                                                    target: self,
//                                                    action: nil)
//                barButtonItem.isEnabled = false
//                self.navigationItem.leftBarButtonItems = [menu, barButtonItem, item]
//            }
//        }else if Globals.appConfig?.App.first?.toolbar_ads.is_allow == 1{
//            if let menu = self.navigationItem.leftBarButtonItem {
////                let iconFilename: String = "ic_altbalaji"
//                let iconFilename: String = "masti_169 (1)"
//                let image = UIImage(named: iconFilename)?.withRenderingMode(.alwaysOriginal)
//                let barButtonItem = UIBarButtonItem(image: image,
//                                                    style: .plain,
//                                                    target: self,
//                                                    action: nil)
//                barButtonItem.isEnabled = false
//                
//                let imgView: UIImageView  // Declare imgView here
//                if isPad {
//                    imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 0, height: 50))
//                } else {
//                    imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 0, height: 38))
//                }
//                
//                let imageUrlString = Globals.appConfig?.App.first?.toolbar_ads.icon ?? ""
//                if let imageUrl = URL(string: imageUrlString) {
//                    // Use Alamofire to fetch the image
//                    AF.request(imageUrl).responseData { response in
//                        switch response.result {
//                        case .success(let data):
//                            // Resize the image before setting it to the UIImageView
//                            if let image = UIImage(data: data)?.resize(to: imgView.bounds.size) {
//                                imgView.image = image
//                            }
//                        case .failure(let error):
//                            print("Error loading image: \(error.localizedDescription)")
//                        }
//                    }
//                }
//                
//                let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tappedMe))
//                imgView.isUserInteractionEnabled = true
//                imgView.addGestureRecognizer(tapGestureRecognizer)
//                
//                let item = UIBarButtonItem()
//                item.customView = imgView
//                self.navigationItem.leftBarButtonItems = [menu, barButtonItem, item]
//                self.navigationItem.leftBarButtonItems = [menu, barButtonItem]
//            }
//            
//            
//        }
//    }
    func subscribeButtonAdded() {
        let subscribeNowButton = UIButton()
        subscribeNowButton.titleLabel?.font = UIFont(name: "GothamHTF-Medium", size: 12)
        subscribeNowButton.setTitleColor(UIColor(hex: 0xFF9600), for: .normal)
        subscribeNowButton.setTitle("Subscribe Now", for: .normal)
        subscribeNowButton.frame = CGRect(x: 0, y: 0, width: 100, height: 30)
        subscribeNowButton.backgroundColor = .clear
        subscribeNowButton.layer.cornerRadius = 8
        subscribeNowButton.layer.borderWidth = 1
        subscribeNowButton.layer.borderColor = UIColor(hex: 0xFF9600).cgColor
        subscribeNowButton.addTarget(self, action: #selector(subscribeNowButtonClick(_:)), for: .touchUpInside)
        
        let subscribeButtonItem = UIBarButtonItem(customView: subscribeNowButton)
        
        if Globals.appConfig?.App.first?.toolbar_ads.is_allow == 0 {
            // Left side buttons handling remains the same
            
//            if let menu = self.navigationItem.leftBarButtonItem {
//                let iconFilename = "masti_169 (1)"
//                let image = UIImage(named: iconFilename)?.withRenderingMode(.alwaysOriginal)
//                let barButtonItem = UIBarButtonItem(image: image, style: .plain, target: self, action: nil)
//                barButtonItem.isEnabled = false
//                
//                self.navigationItem.leftBarButtonItems = [menu, barButtonItem]
//            }
            // Set subscribeNowButton on the right side
            self.navigationItem.rightBarButtonItem = subscribeButtonItem
            
            
            
            //MARK: New condition as per the above code from create top menu bar
            
            if Globals.appConfigPopups != nil {
                if let list = Globals.appConfigPopups?.PopupList.first
                {
                    if let headerLogo = list.header_logo.logo, headerLogo.count > 0 {
                       // self.activityIndicator.startAnimating()
                        DispatchQueue.main.async { [self] in
                            Download().getImage(path: headerLogo) { data in
                                if let d = data {
                                    if let image = UIImage(data: d) {
                                       // self.activityIndicator.startAnimating()
                                        DispatchQueue.main.async { [self] in
                                            let imageView = UIImageView(frame: CGRect(x: 0, y: 10, width: 90, height: 30))
                                            imageView.image = image
                                            imageView.contentMode = .scaleAspectFit // Set content mode to maintain aspect ratio
                                            // Set up image view constraints
                                            let widthConstraint = imageView.widthAnchor.constraint(equalToConstant: 70)
                                            let heightConstraint = imageView.heightAnchor.constraint(equalToConstant: 30)
                                            NSLayoutConstraint.activate([widthConstraint, heightConstraint])
                                            let barButtonItem = UIBarButtonItem(customView: imageView)
                                            barButtonItem.isEnabled = false
                                            let imgView: UIImageView
                                            if isPad {
                                                imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 200, height: 50))
                                            } else {
                                                imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 90, height: 30))
                                            }
                                            // Load image asynchronously
                                            if let url = URL(string: Globals.appConfig?.App.first?.toolbar_ads.icon ?? "") {
                                                imgView.setImageWithURLAlamofire(url)
                                            }
                                            imgView.contentMode = .scaleAspectFill // Set content mode to maintain aspect ratio
                                            let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tappedMe))
                                            imgView.isUserInteractionEnabled = true
                                            imgView.addGestureRecognizer(tapGestureRecognizer)
                                            let item = UIBarButtonItem(customView: imgView)
                                            // Create a stack view
                                            let stackView = UIStackView(arrangedSubviews: [barButtonItem.customView!, item.customView!])
                                            stackView.axis = .horizontal
                                            stackView.spacing = 8
                                            
                                            // Update left bar button items
                                            if let menu = self.navigationItem.leftBarButtonItem {
                                                self.navigationItem.leftBarButtonItems = [menu, UIBarButtonItem(customView: stackView)]
                                            }
                                            
                                        }
                                    } else {
                                        if let menu = self.navigationItem.leftBarButtonItem {
                                            self.navigationItem.leftBarButtonItems = [menu]
                                        }
                                    }
                                } else {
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
            
        } else if Globals.appConfig?.App.first?.toolbar_ads.is_allow == 1 {
            if let menu = self.navigationItem.leftBarButtonItem {
                let iconFilename = "masti_169 (1)"
                let image = UIImage(named: iconFilename)?.withRenderingMode(.alwaysOriginal)
                let barButtonItem = UIBarButtonItem(image: image, style: .plain, target: self, action: nil)
                barButtonItem.isEnabled = false
                
                let imgView: UIImageView  // Declare imgView here
                if isPad {
                    imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 0, height: 50))
                } else {
                    imgView = UIImageView(frame: CGRect(x: 0, y: 0, width: 0, height: 30))
                }
                
                let imageUrlString = Globals.appConfig?.App.first?.toolbar_ads.icon ?? ""
                if let imageUrl = URL(string: imageUrlString) {
                    AF.request(imageUrl).responseData { response in
                        switch response.result {
                        case .success(let data):
                            if let image = UIImage(data: data)?.resize(to: imgView.bounds.size) {
                                imgView.image = image
                            }
                        case .failure(let error):
                            print("Error loading image: \(error.localizedDescription)")
                        }
                    }
                }
                
                let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.tappedMe))
                imgView.isUserInteractionEnabled = true
                imgView.addGestureRecognizer(tapGestureRecognizer)
                
                let adItem = UIBarButtonItem(customView: imgView)
                self.navigationItem.leftBarButtonItems = [barButtonItem/*, adItem*/]
            }
            
            // Set subscribeNowButton on the right side
            self.navigationItem.rightBarButtonItem = subscribeButtonItem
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
    
    @objc func subscribeNowButtonClick(_ button : UIButton){
        
        
        
        if Globals.isloggedIn == false{
            print("transactionList.count",transactionList.count)
            Globals.loadTime = Date().currentTimeMillis()
            Globals.cellAutoPlaying?.stopPayers()
            let _ = Utils.checkUserSubscribeVaildityPush(viewController: self)
        }
        else{
            if transactionList.count != 0{
                print("transactionList.count",transactionList.count)
                let story = UIStoryboard(name: "Settings", bundle: nil)
                let screen = story.instantiateViewController(withIdentifier: "TransactionHistoryViewController")
                self.navigationController?.pushViewController(screen, animated: true)
            }
            
            else{
                print("transactionList.count",transactionList.count)
                Globals.loadTime = Date().currentTimeMillis()
                Globals.cellAutoPlaying?.stopPayers()
                let _ = Utils.checkUserSubscribeVaildityPush(viewController: self)

            }
        }
        
        
//        Globals.loadTime = Date().currentTimeMillis()
//        Globals.cellAutoPlaying?.stopPayers()
//        let _ = Utils.checkUserSubscribeVaildityPush(viewController: self)
    }
    
    
    func fetchTransactionDetails(){
        DispatchQueue.global(qos: .background).async { [self] in
            if let userId = Globals.loggedInUser?.id {
                HTTPRequests.userTransactionHistory(reAuthorizeForExpiredToken: true, u_id: "\(userId)", completion: { [self] response in
                    if let res = response {
                        self.transactionList = res
                        Globals.CurrentPackageCount = transactionList.count
                        if Globals.isloggedIn == false{
                            if transactionList.count != 0{
                                
                              print("transactionList.count",transactionList.count)
                            }
                            else{
                                print("transactionList.count",transactionList.count)
                            }
                        }
                        else{
                            if transactionList.count != 0{
                                print("transactionList.count",transactionList.count)
                            }
                            
                            else{
                                print("transactionList.count",transactionList.count)
                            }
                        }
                        
                        
                        
                        if let res = response {
                            if res.count > 0 {
                                if let item = res[0] as? ModelTransactionHistory {
                                    
                                    self.currentPackage = item
                                    if self.currentPackage != nil{
                                        print("Current Package",currentPackage)
                                    //    vc.currentPackageCount = transactionList.count
                                    }else{
                                        print("Current Package",currentPackage)
                                    }
                                }
                            }else{
                                print("ResCount is null ",res.count)
                                
                            }
                        }
                    }
                })
            }
            else{
             print("Not logged In")
            }
        }
    }
    
    
    @IBAction func openSearchScreen(_ button : UIBarButtonItem) {
        //        (self.tabBarController as? CustomTabBarController)!.selectedIndex = 1
        
        if let searchView = self.storyboard?.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController {
            self.navigationController?.pushViewController(searchView, animated: true)
        }
    }
    
    func changeHomeDataCategory(catId : String) {
                if ( self.catId == catId) {
                    return
                }
        //print("***change category called***",catId)
        
//        if catId == "4989"{
//            GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Home")
//        }else if catId == "4990"{
//            GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Shows")
//        }else if catId == "4991"{
//            GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Movies")
//        }else if catId == "4992"{
//            GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Comedy")
//        }else if catId == "4993"{
//            GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Music Videos")
//        }
        
        if Globals.leftMeneCatVod.count > 0 {
            
            let vod = Globals.leftMeneCatVod.filter { $0.id == catId }
            
            Utils.appsFlyerLogging(name: "Homepage", values: Utils.appsFlyerPageLogging(title: vod.first?.name ?? ""))
        }
        Globals.cellAutoPlaying?.pauseAutoPlay()
        self.catId = catId
        self.homeData = nil
        self.carouselCell = nil
        self.OffSetCount = 0
        self.totalCount = 0
        
        
        //print("self.catId:-", self.catId)
        
        self.getHomeData()
       
        
        
    }
    
    @objc func networkReceived(_ notification: NSNotification) {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
       
        DispatchQueue.global().async { [self] in
            Subscription().getLocationDetail(){ (model) in
                if model != nil {
                    Globals.locationModel = model
                }
            }
           
        }
        DispatchQueue.main.async { [self] in
            self.createTopMenuBar()
          
        }
        
        
    }
    
    @objc func refreshCurrentPage(){
      
        DispatchQueue.main.async { [self] in
            self.getAppConfigs()
           
        }
    }
    
    func getAppConfigs() {
        
        if Network.reachability?.status == .unreachable{
            NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
            self.openNetworkPopUp()
            //            self.loadNetworkMessageViewController()
            
        }
      
        DispatchQueue.global().async {
            
            self.getLeftMenuItems()
            
            if let url = URL(string: ServerEndPoints.APP_CONFIGURATION_JSON) {
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let config = try JSONDecoder().decode(ModelConfigurations.self, from: data)
                        print("getAppConfigs JSONDecoder - \(config)")
                        Globals.appConfig = config
                        
                    }
                    catch {
                        print("getAppConfigs JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in getAppConfigs - \( error)")
                }
            }
            
            if let url = URL(string: ServerEndPoints.APP_INNER_CONFIGURATION_JSON) {
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let config = try JSONDecoder().decode(ModelInnerConfigurations.self, from: data)
                        print("getAppInnerConfigs JSONDecoder - \(config)")
                        Globals.appInnerConfig = config
                    }
                    catch {
                        print("getAppInnerConfigs JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in getAppInnerConfigs - \( error)")
                }
            }
            
            if let url = URL(string: ServerEndPoints.APP_ERROR_MESSAGE_CONFIGURATION_JSON) {
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let config = try JSONDecoder().decode(ModelErrorMessageConfigurations.self, from: data)
                        print("appErrorMessages JSONDecoder - \(config)")
                        Globals.appConfigMessages = config
                        
                    }
                    catch {
                        print("appErrorMessages JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in appErrorMessages - \( error)")
                }
            }
            
            if let url = URL(string: ServerEndPoints.APP_POPUP_CONFIGURATION_JSON) {
                do {
                    let data = try Data(contentsOf: url)
                    do {
                        let config = try JSONDecoder().decode(ModelPopupConfigurations.self, from: data)
                        print("app pop messages JSONDecoder - \(config)")
                        Globals.appConfigPopups = config
                        self.createTopMenuBar()
                    }
                    catch {
                        print("appErrorMessages JSONDecoder error - \(error)")
                    }
                } catch  {
                    print("Error in appErrorMessages - \( error)")
                }
            }
            
        }
    }
    
    func getLeftMenuItems() {
        if Network.reachability?.status == .unreachable
        {
            NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
            
            self.openNetworkPopUp()
        }
        
        DispatchQueue.global().async { [self] in
           
            HomeRequest().getLeftMenuData { (response, error) in
                
                DispatchQueue.main.async {
                    
                    if let res = response as? ModelLeftMenu {
                        
                        //                    if !Globals.leftMeneCatVod.isEmpty {
                        //                        //print(Globals.leftMeneCatVod)
                        //                        Globals.leftMeneCatVod.removeAll()
                        //                    }
                        // Check if vodItems is not empty
                        if !res.cat.vod.isEmpty {
                            // Clear the previous data
                            Globals.leftMeneCatVod.removeAll()
                        }
                        if res.cat.vod.count > 0 {
                            Globals.leftMeneCatVod.reserveCapacity(res.cat.vod.count)
                            Globals.leftMeneCatVod.append(contentsOf: res.cat.vod)
                        }
                        //                    //print("Left Menu Items. - \( res.cat.vod.map { $0.name })")
                        //                    //print("Left Menu IDs. - \( res.cat.vod.map { $0.id })")
                        
                        res.cat.vod = res.cat.vod.filter { $0.name.uppercased() != "PREMIUM" }
                        DispatchQueue.main.async {
                            if let catId = Globals.leftMeneCatVod.first?.id {
                                //                            self.catId = catId
//                                if self.catId == "4989"{
//                                    GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Home")
//                                }else if self.catId == "4990"{
//                                    GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Shows")
//                                }else if self.catId == "4991"{
//                                    GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Movies")
//                                }else if self.catId == "4992"{
//                                    GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Comedy")
//                                }else if self.catId == "4993"{
//                                    GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Music Videos")
//                                }
                                //                            self.getHomeData()
                            }
                        }
                    }
                    
                    else if let e = error {
                        //print(e)
                    }
                    
                }
            }
           
        }
    }
    
    func openNetworkPopUp(){
        
        DispatchQueue.main.async {
            if !Globals.isFromDownload{
                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                vc.viewController = self
                vc.delegate = self
                self.present(vc, animated: true)
            }
            return
        }
    }
    
    func getShowsData(){
        
        if Network.reachability?.status == .unreachable {
            NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
            self.openNetworkPopUp()
            //           self.loadNetworkMessageViewController()
        }
        if !self.refreshControl.isRefreshing {
          // self.startAnimaingIndicator()
            // ProgressHUD.animate(status, .activityIndicator)
            
        }
        //        if OffSetCount == 5 {
        //            self.OffSetCount = 12
        //        }
        //self.activityIndicator.startAnimating()
//        self.startAnimaingIndicator()
        DispatchQueue.main.async { [self] in
            HTTPRequests.getShowsDetails(maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)", catId: self.catId) { response in
                // Reset flag once data loading is completed
                
                DispatchQueue.main.async { [self] in
                    self.activityIndicator.stopAnimating()
//                    stopAnimatingActivityIndicator()
                    // ProgressHUD.dismiss()
                }
                //self.activityIndicator.startAnimating()
//                self.startAnimaingIndicator()
                DispatchQueue.main.async { [self] in
                    if let res = response as? ModelShowData {
                        //                        for i in 0..<(self.homeData?.dashboard.home_category.count ?? 0)-1{
                        self.isLoading = false
                        
                        if res.content.count == 0 {
                            self.isLoading = true
                        }
                        if self.OffSetCount != res.offset {
                            self.OffSetCount = res.offset
                            self.showLimit = res.totalCount
                            if let category = self.homeData?.dashboard.home_category[1] {
                                if category.category_type.lowercased() == "shows" || category.category_type.lowercased() == "list" {
                                    for content in res.content {
                                        // Check if content.id is not already present in category.cat_cntn
                                        let isContentAlreadyPresent = category.cat_cntn.contains { $0.id == content.id }
                                        if !isContentAlreadyPresent {
                                            category.cat_cntn.append(content)
                                            self.isShowAdd = true
                                        }
                                    }
                                }
                                self.homeData?.dashboard.home_category[1] = category
                            }
                            
                        }
                        //                        }
                        //                        DispatchQueue.main.async {
                        //                            self.collectionView.reloadData()
                        //                        }
                        self.activityIndicator.stopAnimating()
//                        stopAnimatingActivityIndicator()
                        // ProgressHUD.dismiss()
                        self.refreshControl.endRefreshing()
                        DispatchQueue.main.async {
                            self.collectionView.reloadData()
                        }
                    }
                    self.isLoadMoreInProgress = false
                    self.activityIndicator.stopAnimating()
//                    stopAnimatingActivityIndicator()
                }
            }
            self.activityIndicator.stopAnimating()
//            stopAnimatingActivityIndicator()
        }
        
    }
    
    
    
    @objc func continueWatchingUpdateNotification(_ notification: NSNotification) {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
        DispatchQueue.main.async {
            self.getContinueWatchingData()
        }
    }
    
    func getContinueWatchingData() {
        if Network.reachability?.status == .unreachable {
            NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
            self.openNetworkPopUp()
        }
        //self.activityIndicator.startAnimating()
//        self.startAnimaingIndicator()
        DispatchQueue.global().async {
            HomeRequest().getContinueWatchingData(reAuthorizeForExpiredToken: true) { [weak self] (response, error) in
                guard let self = self else { return }
                
                if let res = response as? ModalContinueWatchingData {
                    self.continueWatchingData = res
                    self.addContinueWatchingInMainResponse()
                } else if let e = error {
                    print("Error getting continue watching data: \(e)")
                    self.continueWatchingData = nil
                    DispatchQueue.main.async {
                        self.collectionView.reloadData()
                        self.addlanguageInMainResponse()
                    }
                }
            }
           // self.activityIndicator.stopAnimating()
        }
    }
    
    func addContinueWatchingInMainResponse(){
        //self.activityIndicator.startAnimating()
//        self.startAnimaingIndicator()
        DispatchQueue.main.async { [self] in
            if let index = self.homeData?.dashboard.home_category.firstIndex(where: { cat in
                return (cat.category_type.lowercased() == "continue_watching")
            }) {
                // Check if the index is valid
                if index < self.collectionView.numberOfSections {
                    let indexSet = IndexSet(integer: index)
                    self.collectionView.reloadSections(indexSet)
                } else {
                    print("Invalid section index: \(index)")
                }
            } else {
                print("Section not found")
            }
            self.activityIndicator.stopAnimating()
//            stopAnimatingActivityIndicator()
        }
    }
    
    func getHomeLanguageData() {
        
        if Network.reachability?.status == .unreachable {
            
            NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
            self.openNetworkPopUp()
        }
       // self.activityIndicator.startAnimating()
//        self.startAnimaingIndicator()
        DispatchQueue.global().async { [self] in
            HomeRequest().getHomelanguageData(reAuthorizeForExpiredToken: true) { (response, error) in
                if let res = response as? ModalHomeLanguageData {
                    //print("HomeLanguageData--> \( String(describing: res.content?.count))")
                    self.homeLanguageData = res
                    self.addlanguageInMainResponse()
                }else if let e = error {
                    //print("HomeLanguageDataError - \(e)")
                    self.homeLanguageData = nil
                    DispatchQueue.main.async {
                        self.collectionView.reloadData()
                    }
                    
                }
            }
            self.activityIndicator.stopAnimating()
//            stopAnimatingActivityIndicator()
        }
    }
    
    func addlanguageInMainResponse(){
        
        DispatchQueue.main.async {
            let index = self.homeData?.dashboard.home_category.firstIndex(where: { cat in
                return (cat.category_type.lowercased() == "language")
            })
            if (index != nil){
                let indexSet = IndexSet(integer: index ?? 0 )
                self.collectionView.reloadSections(indexSet)
            }
        }
    }
    
    func getHomeGenreData() {
        
        if Network.reachability?.status == .unreachable {
            
            NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
            self.openNetworkPopUp()
        }
        //self.activityIndicator.startAnimating()
//        self.startAnimaingIndicator()
        DispatchQueue.global().async { [self] in
            HomeRequest().getGenreData(reAuthorizeForExpiredToken: true) { (response, error) in
                if let res = response as? ModalGenreData {
                    //                    //print("HomeLanguageData--> \( String(describing: res.content?.count))")
                    self.genreData = res
                    self.addlanguageInMainResponse()
                }else if let e = error {
                    //print("HomeGenreDataError - \(e)")
                    self.genreData = nil
                    DispatchQueue.main.async {
                        self.collectionView.reloadData()
                    }
                    
                }
            }
            self.activityIndicator.stopAnimating()
//            stopAnimatingActivityIndicator()
        }
    }
    
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Pause auto-play if content offset is greater than 125.0
        if collectionView.contentOffset.y > 125.0 {
            Globals.cellAutoPlaying?.pauseAutoPlay()
            self.isPausedFromScroll = true
        } else {
            let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
            if self.isPausedFromScroll && isAgeGroup18 {
                self.isPausedFromScroll = false
                 Globals.cellAutoPlaying?.resumeAutoPlay()
            }
        }
        
        // Avoid fetching data if already in progress
        guard !isFetchingData && !isLoadMoreInProgress else { return }
        
        // Skip pagination logic when refreshing data
        if isRefreshingData {
            return
        }
        
        
        
        // Calculate the distance scrolled from the top
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let scrollViewHeight = scrollView.bounds.height
        
        // Check if the user has scrolled near the bottom (within a threshold)
        let scrollThreshold: CGFloat = 200
        if offsetY + scrollViewHeight + scrollThreshold >= contentHeight {
            // Call loadMoreData() using the debouncer
            loadMoreDebouncer?.call()
        }
    }
    
    func loadMoreData() {
        // Check network reachability
        guard Network.reachability?.status != .unreachable else {
            loadNetworkMessageViewController()
            return
        }
        
        // Proceed with data loading
        let count = homeData?.dashboard.home_category.count ?? 0
        if count == 0 {
            OffSetCount = 0
            totalCount = 0
        }
//        if catId == "4990" || catId == "4991" || catId == "4993" || catId == "4992" {
//            getShowsData()
//        } else {
        self.getHomeLoadMoreData()
//        }
    }
    

    @objc func refresh(_ sender: AnyObject) {
        // Check if a load more operation is in progress, if so, return
//        startAnimaingIndicator()
        guard !isLoadMoreInProgress else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0) { [self] in
                self.activityIndicator.stopAnimating()
//                self.stopAnimatingActivityIndicator()
                // ProgressHUD.dismiss()
                self.refreshControl.endRefreshing()
//                stopAnimatingActivityIndicator()
            }
            return
        }
        
        // Set refresh flag to true
        isRefreshingData = true
        //        isPaginatingData = true
        
        if Network.reachability?.status == .unreachable {
            self.loadNetworkMessageViewController()
        }
        
        // Reset data before fetching new data
        self.homeData = nil
        self.OffSetCount = 0
        self.totalCount = 0
        self.isLoading = false
        self.isPausedFromScroll = false
        Globals.cellAutoPlaying?.pauseAutoPlay()
       // self.collectionView.reloadData()
        
        pendingRequestWorkItem?.cancel()
        let requestWorkItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            self.getHomeData()
        }
        pendingRequestWorkItem = requestWorkItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.0) {
            self.isRefreshingData = false
            requestWorkItem.perform()
        }
        
    }
    
    func stopAnimatingActivityIndicator() {
        self.activityIndicator.stopAnimating()
        
    }
    
    
    func startAnimaingIndicator() {
        
        self.activityIndicator.startAnimating()
        
    }
    
    
    
    
    func getHomeData() {
        // Check if a request is already in progress, if so, return
        guard !isFetchingData else { return }
        
        // Set the flag to indicate that a request is in progress
        isFetchingData = true
        
        if Network.reachability?.status == .unreachable {
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            vc.modalPresentationStyle = .overFullScreen
            vc.viewController = self
            vc.delegate = self
            self.present(vc, animated: true)
            return
        }
        
        DispatchQueue.main.async { [self] in
            if !self.refreshControl.isRefreshing {
                self.startAnimaingIndicator()
            }
        }
        
        HomeRequest().getHomeData(reAuthorizeForExpiredToken: true, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)", catId: self.catId) { (response, error) in
            self.isFetchingData = false
            
            guard let res = response as? ModelHomeData else {
                if let e = error {
                    print("getHomeData - \(e)")
                    DispatchQueue.main.async {
                        self.stopAnimatingActivityIndicator()
                        self.refreshControl.endRefreshing()
                    }
                }
                return
            }
            
            DispatchQueue.main.async {
                self.processInitialResponseData(res)
                self.collectionView.reloadData()
            }
        }
    }
    
    func getHomeLoadMoreData() {
        // Check if a load more request is already in progress, if so, return
        guard !isLoadMoreInProgress else { return }
        
        // Check if we have already fetched all available data
        if OffSetCount >= self.homeData?.display_count ?? 20 {
            return // No need to load more data
        }
        
        // Set the flag to indicate that a load more request is in progress
        isLoadMoreInProgress = true
        
        if Network.reachability?.status == .unreachable {
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            vc.modalPresentationStyle = .overFullScreen
            vc.viewController = self
            vc.delegate = self
            self.present(vc, animated: true)
            return
        }
        DispatchQueue.main.async { [self] in
            if !self.refreshControl.isRefreshing {
                self.startAnimaingIndicator()
            }
        }
        
        HomeRequest().getHomeData(reAuthorizeForExpiredToken: true, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)", catId: self.catId) { (response, error) in
            self.isLoadMoreInProgress = false
            
            guard let res = response as? ModelHomeData else {
                if let e = error {
                    print("getHomeLoadMoreData - \(e)")
                    DispatchQueue.main.async {
                        self.stopAnimatingActivityIndicator()
                        self.refreshControl.endRefreshing()
                    }
                    return
                }
                return
            }
            
            DispatchQueue.main.async {
                self.processLoadMoreResponseData(res)
            }
        }
    }
    
    private func processInitialResponseData(_ res: ModelHomeData) {
        if self.catId == res.cat_id {
            self.isLoading = res.dashboard.home_category.isEmpty
            
            self.totalCount = res.dashboard.home_category.count
            self.homeData = res
            Globals.cellAutoPlaying = nil
            Globals.indexPathAutoPlaying = nil
            
            //            DispatchQueue.main.async {
            //                if !self.refreshControl.isRefreshing {
            //                    Globals.cellAutoPlaying = nil
            //                    Globals.indexPathAutoPlaying = nil
            //                }
            //            }
            let features = res.dashboard.home_category.filter { category in
                return category.category_type == "feature_banner"
            }
            if let feature = features.first {
                self.firstFeatureCategory = feature
            }
            
            // Update OffSetCount during the initial load
            self.OffSetCount = res.display_offset
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0) {
                self.collectionView.reloadData()
            }
            
            self.stopAnimatingActivityIndicator()
            self.refreshControl.endRefreshing()
            
            if Globals.isloggedIn == true {
                self.handleAdditionalData()
            }
        }
    }
    
    private func processLoadMoreResponseData(_ res: ModelHomeData) {
        if self.catId == res.cat_id {
            // Update OffSetCount after loading more data
            self.OffSetCount = res.display_offset // Update the offset to the new value from response
            
            // Update totalCount after loading more data
            self.totalCount += res.dashboard.home_category.count
            self.homeData?.dashboard.home_category.append(contentsOf: res.dashboard.home_category)
            
            let sections = self.collectionView.numberOfSections
            let indexSet = IndexSet(integersIn: (sections..<(sections + res.dashboard.home_category.count)))
            self.collectionView.insertSections(indexSet)
            
            // Check if we've loaded all available data
            if self.totalCount >= MaxCount {
                // Set a flag or disable the load more functionality
                self.isLoadMoreInProgress = false
                // Optionally, disable further load more UI elements
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0) {
                self.collectionView.reloadData()
            }
            self.stopAnimatingActivityIndicator()
            self.refreshControl.endRefreshing()
            
            if Globals.isloggedIn == true {
                self.handleAdditionalData()
            }
            // Globals.cellAutoPlaying?.stopPayers()
        }
    }
    
    private func handleAdditionalData() {
        let continueWatching = self.homeData?.dashboard.home_category.first(where: { $0.category_type == "continue_watching" })
        if continueWatching?.cat_cntn.isEmpty == true {
            self.getContinueWatchingData()
        }
        
        let language = self.homeData?.dashboard.home_category.first(where: { $0.category_type == "language" })
        if language?.cat_cntn.isEmpty == true {
            self.getHomeLanguageData()
        }
        
        _ = self.homeData?.dashboard.home_category.first(where: { $0.category_type == "genre" })
        // Handle genre data
    }
    
    
    
    
    
    
    
    
    
    // MARK: - GADBannerView delegate methods
    
    func adViewDidReceiveAd(_ adView: BannerView) {
        //print("Receive ad")
        
    }
    
    func adView (
        _ adView: BannerView,
        didFailToReceiveAdWithError error: NSError
    ) {
        //print("Failed to receive ad: \(error.localizedDescription)")
        
    }
    deinit {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
    }
    
}

extension HomeViewController : BannerViewDelegate {
    
    func bannerViewDidReceiveAd(_ bannerView: BannerView) {
        //print("bannerViewDidReceiveAd")
    }
    
    func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
        //print("bannerView:didFailToReceiveAdWithError: \(error.localizedDescription)")
        self.itemRemovedFromAds()
    }
    
    func bannerViewDidRecordImpression(_ bannerView: BannerView) {
        //print("bannerViewDidRecordImpression")
    }
    
    func bannerViewWillPresentScreen(_ bannerView: BannerView) {
        //print("bannerViewWillPresentScreen")
    }
    
    func bannerViewWillDismissScreen(_ bannerView: BannerView) {
        //print("bannerViewWillDIsmissScreen")
    }
    
    func bannerViewDidDismissScreen(_ bannerView: BannerView) {
        //print("bannerViewDidDismissScreen")
    }
}

extension HomeViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    
//    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
//            if decelerate {
//                
//                print("User stopped dragging, but the scroll view will continue moving.")
//            } else {
//                print("User stopped dragging, and the scroll view stopped moving.")
//            }
//        }
//    
//    
//    
    
    
    
    
    
    
    
    //MARK: This is last function
 //    func getCarouselCell(indexPath: IndexPath, category: ModelHomeCategory) -> UICollectionViewCell {
 //
 //        if let carouselCell {
 //            return carouselCell
 //        }
 //
 //        carouselCell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeCategoryCarousel", for: indexPath) as? CollectionCellHomeCategoryCarousel
 //
 //        carouselCell?.viewController = self
 //        if let firstFeature = firstFeatureCategory {
 //            if category.cat_id == firstFeature.cat_id {
 //                carouselCell?.isFirstFeature = true
 //                if category.replay == "1"{
 //                    carouselCell?.replay = true
 //                }
 //            }
 //        }
 //
 //        var sizeTemp : CGSize
 //        if let size = itemSize[indexPath.section] {
 //            sizeTemp = size
 //            print("size---", sizeTemp)
 //        }
 //        else {
 //            sizeTemp = ThumbLayoutHelper().getItemSizeForCategory(multipleLayout: category.multiple_layout, containerWidth: collectionView.frame.size.width)
 //            print("sizeTemp---", sizeTemp)
 //        }
 //        carouselCell?.itemSize = CGSize(width: self.view.frame.size.width, height: 9/16*( self.view.frame.size.width))
 //        print("carouselCell?.itemSize---", carouselCell?.itemSize)
 //        carouselCell?.category = category
 //        let (layout, slider) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: category.multiple_layout)
 //
 //
 //        carouselCell?.layout = layout
 //        carouselCell?.slider = slider
 //        if ( indexPath.section == 0) {
 ////            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0) {[weak self] in
 ////                self?.carouselCell?.showGenere(index: 0)
 ////            }
 //
 //            DispatchQueue.main.async {
 //                self.carouselCell?.showGenere(index: 0)
 //            }
 //
 //        }
 //        else {
 //            carouselCell?.hideGenre()
 //        }
 //        carouselCell?.pager.numberOfPages = category.cat_cntn.count
 //        carouselCell?.updateContent()
 //        carouselCell?.moveToPlayingIndex()
 //        return carouselCell ?? UICollectionViewCell()
 //    }
     
     //MARK: This is new function to solve the crash in ios 18
     func getCarouselCell(indexPath: IndexPath, category: ModelHomeCategory) -> UICollectionViewCell {
         // Dequeue the cell
         let carouselCell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeCategoryCarousel", for: indexPath) as! CollectionCellHomeCategoryCarousel
         
         // Configure the cell properties
         carouselCell.viewController = self
         if let firstFeature = firstFeatureCategory, category.cat_id == firstFeature.cat_id {
             carouselCell.isFirstFeature = true
             if category.replay == "1" {
                 carouselCell.replay = true
             }
         }
         
         // Calculate the item size
         var sizeTemp: CGSize
         if let size = itemSize[indexPath.section] {
             sizeTemp = size
             print("size---", sizeTemp)
         } else {
             sizeTemp = ThumbLayoutHelper().getItemSizeForCategory(multipleLayout: category.multiple_layout, containerWidth: collectionView.frame.size.width)
             print("sizeTemp---", sizeTemp)
         }
         
         // Set item size
         carouselCell.itemSize = CGSize(width: self.view.frame.size.width, height: 9/16 * self.view.frame.size.width)
         print("carouselCell?.itemSize---", carouselCell.itemSize)
         carouselCell.category = category
         
         // Get layout and slider info
         let (layout, slider) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: category.multiple_layout)
         carouselCell.layout = layout
         carouselCell.slider = slider
         
         // Handle genres based on section
         if indexPath.section == 0 {
             DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                 carouselCell.showGenere(index: 0)
             }
         } else {
             carouselCell.hideGenre()
         }
         
         // Update pager and content
         carouselCell.pager.numberOfPages = category.cat_cntn.count
         carouselCell.updateContent()
         carouselCell.moveToPlayingIndex()
         
         return carouselCell
     }



    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        
        if let categoties = homeData?.dashboard.home_category{
            print("categoties",categoties)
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
            }else if (category.category_type.lowercased() == "language") && homeLanguageData?.content?.count == 0{
                return 0
            }else if (category.category_type.lowercased() == "continue_watching") && continueWatchingData?.content?.count == 0{
                return 0
            }
        }
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        
        if let categoties = self.homeData?.dashboard.home_category {
            
            let category = categoties[section]
            if ( category.category_type.lowercased() == "default" || category.category_type.lowercased() == "binge_it_all" ) {
                if category.cat_name != "Home Carousals"{
                    return CGSize(width: collectionView.frame.size.width, height: (isPad ? 80 : 50))
                }
            }else if (category.category_type.lowercased() == "feature_banner") {
                return CGSize(width: collectionView.frame.size.width, height: (isPad ? 0 : 10))
            }
            else if (category.category_type.lowercased() == "genre")  {
                return CGSize(width: collectionView.frame.size.width - 10, height: (isPad ? 70 : 50) + 15)
            }else if (category.category_type.lowercased() == "continue_watching") && continueWatchingData?.content?.count == 0  {
                return CGSize(width: collectionView.frame.size.width, height: (isPad ? 30 : 10))
            }else if (category.category_type.lowercased() == "continue_watching") && continueWatchingData?.content?.count ?? 0 > 0  {
                return CGSize(width: collectionView.frame.size.width, height: (isPad ? 80 : 50))
            }else if (category.category_type.lowercased() == "language") && homeLanguageData?.content?.count ?? 0 == 0  {
                return CGSize(width: collectionView.frame.size.width, height: (isPad ? 0 : 0))
            }else if (category.category_type.lowercased() == "language") && homeLanguageData?.content?.count ?? 0 > 0  {
                return CGSize(width: collectionView.frame.size.width, height: (isPad ? 80 : 50))
            }else {
                return CGSize(width: collectionView.frame.size.width, height: (isPad ? 30 : 10))
            }
        }
        return CGSize(width: collectionView.frame.size.width, height: 0.0)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        
        
        var size = CGSize(width: collectionView.frame.size.width, height: 85)
        Constants.isFromViewAll = false
        
        defer {
            if let category = homeData?.dashboard.home_category[safe: indexPath.section],
               category.category_type.lowercased() == "google_ad_banner" {
                googleAdCellSize[indexPath] = size
            }
        }
        
        if let category = homeData?.dashboard.home_category[indexPath.section] {
            if (category.category_type.lowercased() == "continue_watching") && (continueWatchingData?.content?.count == 0 ||  continueWatchingData == nil) {
                return CGSize(width: 2, height: 1)
            }
            if (category.category_type.lowercased() == "language") && (homeLanguageData?.content?.count == 0 ||  homeLanguageData == nil) {
                return CGSize(width: 2, height: 1)
            }
            
            var sizeTemp = ThumbLayoutHelper().getItemSizeForCategory(multipleLayout: category.multiple_layout, containerWidth: collectionView.frame.size.width)
            itemSize[indexPath.section] = sizeTemp
            
            if ((category.category_type.lowercased() == "shows") || (category.category_type.lowercased() == "list")) {
                
                if isPad {
                    sizeTemp.height +=  0
                } else {
                    sizeTemp.height -=  0
                }
                return sizeTemp
            } else {
                
                size.height = CGFloat(sizeTemp.height)
            }
            
            if ((category.category_type.lowercased() == "custom_ad_banner") || (category.category_type.lowercased() == "google_ad_banner")) {
                size.height = size.height / 4
            }
            else if (category.category_type.lowercased() == "feature_banner") {
                size.height = sizeTemp.height + 20
                
            }
            else if (category.category_type.lowercased() == "genre") {
                // Adjust the size for "genre" on iPad
                if isPad {
                    size.height = 170 // Modify this value as needed
                } else {
                    //                    size.height = 50
                }
            }
            
            carouselCell?.itemSize = size
            return size
        }
        
        return size
    }
    
    
    
    
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        
        if kind == UICollectionView.elementKindSectionHeader {
            if let sectionHeader = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "CollectionViewHeaderTitle", for: indexPath) as? CollectionViewHeaderTitle {
                
                if isPad {
                    sectionHeader.titleLable.font = UIFont(name: "GothamHTF-Medium", size: 20)
                    sectionHeader.buttonViewAll.titleLabel?.font = UIFont(name: "GothamHTF-Medium", size: 20)
                }
                if let categories = self.homeData?.dashboard.home_category {
                    if indexPath.section < categories.count {
                        let category = categories[indexPath.section]
                        if (category.category_type.lowercased() == "default") {
                            let name = category.cat_name
                            sectionHeader.titleLable.text = name
                            sectionHeader.buttonViewAll.isHidden = false
                        }
                        else if (category.category_type.lowercased() == "continue_watching") && continueWatchingData?.content?.count ?? 0 > 0 {
                            let name = category.cat_name
                            sectionHeader.titleLable.text = name
                            sectionHeader.buttonViewAll.isHidden = false
                        }
                        else if (category.category_type.lowercased() == "binge_it_all") {
                            let name = category.cat_name
                            sectionHeader.titleLable.text = name
                            sectionHeader.buttonViewAll.isHidden = false
                        } else if (category.category_type.lowercased() == "language") && homeLanguageData?.content?.count ?? 0 > 0 {
                            let name = category.cat_name
                            sectionHeader.titleLable.text = name
                            sectionHeader.buttonViewAll.isHidden = false
                        }
                        else if (category.category_type.lowercased() == "genre") {
                            let name = category.cat_name
                            sectionHeader.titleLable.text = name
                            sectionHeader.buttonViewAll.isHidden = true
                        }
                        else if (category.category_type.lowercased() == "feature_banner") && category.cat_name != "Home Carousals" {
                            let name = category.cat_name
                            sectionHeader.titleLable.text = name
                            sectionHeader.buttonViewAll.isHidden = true
                        } else {
                            sectionHeader.titleLable.text = ""
                            sectionHeader.buttonViewAll.isHidden = true
                        }
                        sectionHeader.section = indexPath.section
                        sectionHeader.viewController = self
                    } else {
                        // Handle the case where indexPath.section is out of range
                        print("Index out of range")
                    }
                } else {
                    // Handle the case where homeData or dashboard or home_category is nil
                    print("Home data is nil or invalid")
                }
                
                
                return sectionHeader
            }
        }
        
        return UICollectionReusableView()
    }
    
    
    
    func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        print("didEndDisplaying HomeViewController - \(indexPath)")
        //        if let category = homeData?.dashboard.home_category[indexPath.section]{
        //
        //            let (layout, slider) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: category.multiple_layout)
        //            if ( slider == 3 ) {
        //                Globals.cellAutoPlaying?.endPlaying()
        //            }
        //
        //        }
        
        if homeData != nil {
            if indexPath.section < (homeData?.dashboard.home_category.count)! {
                if let category = homeData?.dashboard.home_category[indexPath.section], (category.category_type.lowercased() == "feature_banner") {
                    
                    
                    //                    if category.cat_id == firstFeatureCategory?.cat_id {
                    //                        Globals.cellAutoPlaying?.pauseAutoPlay()
                    //                    }
                }
            }
        }
        if isCarouselVideoPlaying {
            
        }
        else{
            Globals.cellAutoPlaying?.showPlayVideoButton()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        //        print(collectionView.contentOffset)
        //        print(collectionView.contentInset)
        if let category = homeData?.dashboard.home_category[indexPath.section]{
            
            //            print("cellForItemAt - \(indexPath) \(category.category_type)")
            
            if ( category.category_type.lowercased() == "google_ad_banner" ) {
                
                if let reusableAdCell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellGoogleAdBanner", for: indexPath) as? CollectionCellGoogleAdBanner {
                    reusableAdCell.contentView.backgroundColor = UIColor.clear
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
                    
                    //                    print("cell created")
                    cell.imageThumb.setImageWithURLAlamofire(category.thumb, placeholderImageName: "custom_ad_banner")
                    return cell
                }
                
            }
            else if (( category.category_type.lowercased() == "shows" )
                     || ( category.category_type.lowercased() == "list" )) {
                
                
                
                
                if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRect", for: indexPath) as? CollectionCellHomeHorizontalRect {
                    
                    //                    print("cell created CollectionCellHomeHorizontalRect")
                    
                    DispatchQueue.main.async {
                        
                        
                        
                        let cont = category.cat_cntn[indexPath.item]
                        cell.viewController = self
                        
                        let (layout, slider) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: category.multiple_layout)
                        if Network.reachability?.status == .unreachable{
                            //                        print("Hello")
                        }else{
                            //                        if Globals.isSubscribe != true {
                            if cont.access_type == "paid" {
                                if let urlString = Globals.appConfig?.App.first?.crown_logo, let svgURL = URL(string: urlString) {
                                    let session = URLSession.shared
                                    let task = session.dataTask(with: svgURL) { (data, response, error) in
                                        if let error = error {
                                            //                                        print("Error loading SVG: \(error)")
                                            return
                                        }
                                        if let data = data {
                                            DispatchQueue.main.async {
                                                let receivedImage = SVGKImage(data: data)
                                                cell.imagePremium.image = receivedImage?.uiImage
                                                
                                                if category.category_type.lowercased() == "feature_banner" {
                                                    // Handle the case where category type is "feature_banner"
                                                    // You may want to perform some specific action here
                                                }
                                                
                                                cell.imagePremium.isHidden = false
                                                cell.imagePremiumFree.isHidden = true
                                                
                                                if ( slider == 1 ) {
                                                    cell.premiumTop.constant = 50
                                                }
                                            }
                                        } else {
                                            // Handle the case where data couldn't be fetched from the URL.
                                            // You might want to display an error image or log an error message here.
                                        }
                                    }
                                    task.resume()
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
                        
                        if cont.is_group == "0" {
                            //                        print("layout",layout)
                            if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: cont.layout_thumbs ?? [], layout: layout) {
                                
                                if (layout == "circle") {
                                    DispatchQueue.main.async {
                                        cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                    }
                                }
                                cell.downloadShowImage(imagePath: imagePath)
                            }
                            else {
                                //                            print("NO imagepath")
                            }
                        }
                        else {
                            if let groupInfo = cont.groupInfo {
                                if let layout_thumbs = groupInfo.thumbs {
                                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                                        
                                        if (layout == "circle") {
                                            DispatchQueue.main.async {
                                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                            }
                                        }
                                        cell.downloadShowImage(imagePath: imagePath)
                                    }
                                    else {
                                        //                                    print("NO imagepath")
                                    }
                                }
                                else if let layout_thumbs = groupInfo.global_thumb {
                                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                                        
                                        if (layout == "circle") {
                                            DispatchQueue.main.async {
                                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                            }
                                        }
                                        cell.downloadShowImage(imagePath: imagePath)
                                    }
                                    else {
                                        //                                    print("NO imagepath")
                                    }
                                }
                                
                            }
                        }
                        
                        //                    if cont.is_group != "1"{
                        
                        //                    }else if cont.is_group == "1"{
                        //                        if let thumb = cont.groupInfo?.thumbs{
                        //                            if thumb.first?.image_size?.first?.identifier == "ios"{
                        //
                        //                            }
                        //                        }else if let global_thumb = cont.groupInfo?.global_thumb{
                        //
                        //                        }else if let layout_thumbs = cont.layout_thumbs {
                        //
                        //                        }
                        //                    }
                        
                    }
                    return cell
                    
                    
                }
            }
//            else if(( category.category_type.lowercased() == "feature_banner" ) && (category.cat_id == firstFeatureCategory?.cat_id)) {
//                
//                return getCarouselCell(indexPath: indexPath, category: category)
//            }
            else {
                if(( category.category_type.lowercased() == "feature_banner" ) && (category.cat_id == firstFeatureCategory?.cat_id)) {
                    return getCarouselCell(indexPath: indexPath, category: category)
                }
                
                if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeCategory", for: indexPath) as? CollectionCellHomeCategory {
                    
                    cell.viewController = self
                    //                    print("cell created")
                    
                    var sizeTemp : CGSize
                    if let size = itemSize[indexPath.section] {
                        sizeTemp = size
                    }
                    else {
                        sizeTemp = ThumbLayoutHelper().getItemSizeForCategory(multipleLayout: category.multiple_layout, containerWidth: collectionView.frame.size.width)
                    }
                    cell.itemSize = sizeTemp
                    if (category.category_type.lowercased() == "continue_watching") {
                        cell.category = ModelHomeCategory(cat_id: category.cat_id, cat_name: category.cat_name, category_type: category.category_type, auto_play: category.auto_play, thumb: category.thumb, ad_url: category.ad_url, multiple_layout: category.multiple_layout, cat_cntn: continueWatchingData?.content ?? [], bingeit_image: category.bingeit_image)
                        
                        cell.categoryType = category.category_type.lowercased()
                        cell.reload()
                        
                    }else  if (category.category_type.lowercased() == "language") {
                        cell.category = ModelHomeCategory(cat_id: category.cat_id, cat_name: category.cat_name, category_type: category.category_type, auto_play: category.auto_play, thumb: category.thumb, ad_url: category.ad_url, multiple_layout: category.multiple_layout, cat_cntn: homeLanguageData?.content ?? [], bingeit_image: category.bingeit_image)
                        
                        cell.categoryType = category.category_type.lowercased()
                        cell.reload()
                    }else  if (category.category_type.lowercased() == "genre") {
                        cell.category = ModelHomeCategory(cat_id: category.cat_id, cat_name: category.cat_name, category_type: category.category_type, auto_play: category.auto_play, thumb: category.thumb, ad_url: category.ad_url, multiple_layout: category.multiple_layout, cat_cntn: category.cat_cntn , bingeit_image: category.bingeit_image)
                        
                        cell.categoryType = category.category_type.lowercased()
                        cell.reload()
                        
                    }else{
                        cell.category = category
                        cell.categoryType = ""
                    }
                    //                        cell.content = category.cat_cntn
                    let (layout, slider) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: category.multiple_layout)
                    
                    cell.layout = layout
                    cell.slider = slider
                    cell.setPageController()
                    if ( indexPath.section == 0) {
                        
                    }else {
                        cell.hideGenre()
                    }
                    
                    DispatchQueue.main.async {
                        cell.collectionView.reloadData()
                    }
                    
                    return cell
                }
                
            }
        }
        if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeAdBanner", for: indexPath) as? CollectionCellHomeAdBanner {
            return cell
        }
        return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
    }
    
    
    
    //    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
    //
    //        if let category = homeData?.dashboard.home_category[indexPath.section], let cell = Globals.cellAutoPlaying {
    //            //            cell.resumeAutoPlay()
    //            //            if category.cat_id == firstFeatureCategory?.cat_id {
    //            //                cell.resumeAutoPlay()
    //            //            }
    //        }
    //        // Skip additional requests if data fetching is already in progress
    //        guard !isFetchingData else { return }
    //
    //        // Skip pagination logic when refreshing data
    //        if isRefreshingData {
    //            return
    //        }
    //
    //        if self.homeData != nil {
    //            if self.catId == "4990"  {
    //                if  indexPath.item == (self.homeData?.dashboard.home_category[indexPath.section].cat_cntn.count ?? 0) - 2 {
    ////                    if !isPaginatingData {
    ////                        isPaginatingData = true
    //                        self.loadMoreData()
    ////                    }
    //                }
    //            } else {
    //                if indexPath.section == (self.homeData?.dashboard.home_category.count)! - 2 && self.isLoading == false {
    ////                    if !isPaginatingData {
    ////                        isPaginatingData = true
    //                        self.loadMoreData()
    ////                    }
    //                }
    //            }
    //        }
    //
    //    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        collectionView.deselectItem(at: indexPath, animated: true)
        if let category = homeData?.dashboard.home_category[indexPath.section]{
            
            if (category.category_type.lowercased() == "custom_ad_banner" ) {
                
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
                        return (item.country_code.uppercased() == userCountryCode || item.country_code.uppercased() == "A" || (item.country_code.uppercased() == "R" && userCountryCode != "IN"))
                    }
                    if filtered.count > 0 || published.count == 0 {
                        contentSelected(contentId: cont.id, cat_type: category.category_type, cont: cont)
                        
                    }
                    else {
                        Utils.showMessagePop(message: (Globals.appConfigPopups?.PopupList.first?.countryRestriction.description?.text) ?? "Sorry, this content is not available at your current location.", type: 1)
                    }
                }else{
                    contentSelected(contentId: cont.id, cat_type: category.category_type, cont: cont)
                }
            }
        }
    }
    
    func viewAllClickedAt(_ index : Int) {
        
        //        print("viewAllClickedAt - \(index)")
        
        if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ViewAllViewController") as? ViewAllViewController {
            
            if let categoties = homeData?.dashboard.home_category{
                contentDetail.category = categoties[index]
            }
            //            print(contentDetail.category?.category_type)
            if contentDetail.category?.category_type == "continue_watching" {
                let vc = storyboard?.instantiateViewController(withIdentifier: "ContinueWatchingCarbonkitViewController") as! ContinueWatchingCarbonkitViewController
                self.navigationController?.pushViewController(vc, animated: true)
            }else{
                contentDetail.viewController = self
                self.navigationController?.pushViewController(contentDetail, animated: true)
            }
            
        }
    }
    
    func genreSelected(contentId : String,title : String) {
        
        //        print("contentSelected - \(contentId)")
        
        if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ViewAllViewController") as? ViewAllViewController {
            contentDetail.genreId = contentId
            contentDetail.genreName = title
            
            self.navigationController?.pushViewController(contentDetail, animated: true)
        }
    }
    
    func getStreamURL(cat_id: String, completion: @escaping(String?)->()){
        HomeRequest().getStreamData(catId: cat_id) { response in
            //            print(response)
            if let res = response as? ModelStreamResult{
                //                print(res.url)
                completion(res.url)
            }
        }
    }
    
    func contentSelected(contentId : String, cat_type : String, cont: ModelHomeCategoryContent) {
        //        Globals.cellAutoPlaying?.cellRemoved()
        //        print("contentSelected - \(contentId)")
        //        print("cat_type - \(cat_type)")
        
        let dimensions = ["Title": cont.title ?? ""]
        let values = ["": NSNumber(0)]
        let topLevelDimensions = ["": ""]
        
//        GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Content-selection", dimensions: dimensions, values: values, topLevelDimensions: topLevelDimensions)
        if cont.is_ad != "1"{
            if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                contentDetail.contentId = contentId
                contentDetail.viewController = self
                contentDetail.cat_type = cat_type
                contentDetail.content = cont
                self.getStreamURL(cat_id: cont.id) { url in
                    if Globals.isloggedIn{
                        if (cont.access_type == "free" ) {
                            self.selectedUrl = url ?? ""
                        }else{
                            if Globals.isSubscribe{
                                self.selectedUrl = url ?? ""
                            }else{
                                self.selectedUrl = cont.trailer_url ?? ""
                            }
                        }
                    }else{
                        self.selectedUrl = cont.trailer_url ?? ""
                    }
                    if cont.is_group == "1"{
                        self.selectedTitle = cont.groupInfo?.name ?? ""
                    }else{
                        self.selectedTitle = "My Video"
                    }
                    //            if isCastClicked{
                    self.castButtonTapped()
                    //            }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0) {
                    self.navigationController?.pushViewController(contentDetail, animated: true)
                }
            }
        }else{
            self.switchToUrl(url: cont.ad_url ?? "")
        }
    }
    //
    //    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
    //
    //        print("willDisplay HomeViewController - \(indexPath)")
    //        if let category = homeData?.dashboard.home_category[indexPath.section], let cell = Globals.cellAutoPlaying {
    ////            cell.resumeAutoPlay()
    ////            if category.cat_id == firstFeatureCategory?.cat_id {
    ////                cell.resumeAutoPlay()
    ////            }
    //        }
    //
    //        if self.catId == "4990"{
    //            if indexPath.row == (self.homeData?.dashboard.home_category[1].cat_cntn.count)!-1{
    //                if self.homeData?.dashboard.home_category[1].cat_cntn.count ?? 0 < self.showLimit{
    //                    self.isLoading = false
    //                }
    //            }
    //        }
    //
    //        if self.homeData != nil {
    //            print("test index path", indexPath.section)
    //            if indexPath.section == 6 {
    //                print("tr")
    //            }
    //            //
    //            if indexPath.section == (self.homeData?.dashboard.home_category.count)! - 1 && self.isLoading == false{
    //                self.loadMoreData()
    //            }
    //        }
    //    }
    
    func switchToUrl(url: String){
        guard let ad_Url = URL(string:url) else {
            return
        }
        UIApplication.shared.open(ad_Url, options: [:], completionHandler: nil)
    }
    
    func itemRemovedFromContinueWatching( removeContent: ModelHomeCategoryContent) {
        
        if let data = self.homeData {
            
            if let continueIndex = data.dashboard.home_category.firstIndex(where: { category in
                print("category",category.cat_name)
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
                    
                    data.dashboard.home_category[continueIndex] = continueWatchings
                    
                    self.homeData = data
                    DispatchQueue.main.async {
                        
                        if continueWatchings.cat_cntn.count == 0 {
                            data.dashboard.home_category.remove(at: continueIndex)
                            self.homeData = data
                            self.collectionView.reloadData()
                        }
                        else {
                            self.collectionView.reloadData()
                        }
                    }
                }
            }
        }
    }
    
    func itemRemovedFromAds( ) {
        
        if let data = self.homeData {
            
            if let continueIndex = data.dashboard.home_category.firstIndex(where: { category in
                if ( category.category_type.lowercased() == "google_ad_banner" ) {
                    return true
                }
                return false
            }) {
                data.dashboard.home_category.remove(at: continueIndex)
                DispatchQueue.main.async {
                    Globals.cellAutoPlaying = nil
                    Globals.indexPathAutoPlaying = nil
                    
                    self.homeData = data
                    self.collectionView.reloadData()
                }
                
            }
        }
    }
}

//extension HomeViewController: GCKUICastButtonDelegate {
//    //    func castButtonDidTap(_ castButton: GCKUICastButton, toPresentDialogFor castState: GCKCastState) {
//    //        //print("toPresentDialogFor castState")
//    //    }
//    //
//    //    func castButtonDidTap(toPresentLocalNetworkAccessPermissionDialog castButton: GCKUICastButton) {
//    //        //print("toPresentLocalNetworkAccessPermissionDialog")
//    //    }
//}

extension UICollectionView {
    
    func isCellAtIndexPathFullyVisible(_ indexPath: IndexPath) -> Bool {
        
        guard let layoutAttribute = layoutAttributesForItem(at: indexPath) else {
            return false
        }
        
        let cellFrame = layoutAttribute.frame
        
        let frame = CGRect(x: cellFrame.origin.x, y: cellFrame.origin.y + 120, width: cellFrame.size.width, height: cellFrame.size.height)
        
        
        return self.bounds.contains(frame)
    }
    
    func indexPathsForFullyVisibleItems() -> [IndexPath] {
        
        let visibleIndexPaths = indexPathsForVisibleItems
        
        return visibleIndexPaths.filter { indexPath in
            return isCellAtIndexPathFullyVisible(indexPath)
        }
    }
}

extension UICollectionView {
    
    func scrollToNextItem() {
        let scrollOffset = CGFloat(floor(self.contentOffset.x + 1))
        self.scrollToFrame(scrollOffset: scrollOffset)
    }
    
    func scrollToPreviousItem() {
        let scrollOffset = CGFloat(floor(self.contentOffset.x - self.bounds.size.width))
        self.scrollToFrame(scrollOffset: scrollOffset)
    }
    
    func scrollToFrame(scrollOffset : CGFloat) {
        guard scrollOffset <= self.contentSize.width - self.bounds.size.width else { return }
        guard scrollOffset >= 0 else { return }
        self.setContentOffset(CGPoint(x: scrollOffset, y: self.contentOffset.y), animated: true)
    }
}
extension UIImage {
    func resize(to size: CGSize) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        defer { UIGraphicsEndImageContext() }
        draw(in: CGRect(origin: .zero, size: size))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
}
class Debouncer {
    private let delay: TimeInterval
    private var timer: Timer?
    private let callback: () -> Void
    
    init(delay: TimeInterval, callback: @escaping () -> Void) {
        self.delay = delay
        self.callback = callback
    }
    
    func call() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            self?.fire()
        }
    }
    
    private func fire() {
        callback()
    }
    
    func cancel() {
        timer?.invalidate()
    }
}
