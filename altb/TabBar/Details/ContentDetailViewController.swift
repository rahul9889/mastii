//
//  ContentDetailViewController.swift
//  altb
//
//  Created by Raju Panwar on 05/10/22.
//

import Foundation
import UIKit
//import GoogleCast
import GCDWebServer
import SVGKit
import AVKit
import mobileffmpeg

var pipController: AVPictureInPictureController?
class ContentDetailViewController : UIViewController,AdultContentViewControllerDelegate, ParentalLockValidatorDelegate,VideoPlayerDelegate {
    func hideButton(isHide: Bool) {
        backButton.isHidden = isHide
        playButton.isHidden = !isHide
        if self.cat_type == "continue_watching" {
            playButton.isHidden = true
            
            if Globals.isSubscribe && Globals.isParentalLockEnabled {
                
                if Globals.loggedInUser?.restriction_level == -1 {                  // All content restrict = -1
                    playButton.isHidden = isHide                }
                else if Globals.loggedInUser?.restriction_level == 999 {            // No restrictions = 999
                    
                }
                else if (Globals.loggedInUser?.restriction_level ?? 0) < 999            //999 se small ->
                {
                    if Int(content?.age_group ?? "") == 999 || Int(self.contentDetail?.content.age_group ?? "") == 999{                           // content age group == 999 -> No retriction
                        
                    }
                    else if Int(content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content?.age_group ?? "") == -1 || Int(self.contentDetail?.content.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.contentDetail?.content.age_group ?? "") == -1                      //
                    {
                        playButton.isHidden = isHide
                    }
                    else{
                        
                    }
                }
            }
            
            //            if isHide {
            //                playButton.isHidden = isHide
            //            }
            //            else {
            //                playButton.isHidden = isHide
            //            }
        }
    }
    func backButtonCalled(isHide:Bool) {
        self.isBackFromFullScreen = isHide
        if self.cat_type == "continue_watching" {
            if isHide {
                playButton.isHidden = isHide
            }
            else {
                playButton.isHidden = !isHide
            }
        }
    }
    func playContentValidate(validate: Bool) {
        
        if validate == true {
            self.playButton.isHidden = true
            if let bottomPlayerOptions = self.videoView.bottomPlayerOptions {
                bottomPlayerOptions.isHidden = false
            } else {
                // Handle the case where videoView or forwardButton is nil
            }
            if let forwardButton = self.videoView?.forwardButton {
                forwardButton.isHidden = false
            } else {
                // Handle the case where videoView or forwardButton is nil
            }
            if let backwardButton = self.videoView?.backwardButton {
                backwardButton.isHidden = false
            } else {
                // Handle the case where videoView or forwardButton is nil
            }
            if let backwardButton = self.videoView?.sliderSeekbar {
                backwardButton.isHidden = false
            } else {
                // Handle the case where videoView or forwardButton is nil
            }
            if let backwardButton = self.videoView?.timerStack {
                backwardButton.isHidden = false
            } else {
                // Handle the case where videoView or forwardButton is nil
            }
            
            if let userId = Globals.loggedInUser?.id {
                print("Playing video online for user ld...")
                
                HomeRequest().ifAllowed(userId: "\(userId)", contentId: self.contentDetail?.content.id ?? "") { status, error in
                    
                    DispatchQueue.main.async {
                        if ( status == true ) {
                            //                            if !Utils.isContentAllowedToPlayInSubscription(isPaid: self.contentDetail!.content.access_type, id: self.contentDetail!.content.id) {
                            //
                            //                                return
                            //                            }
                            //                            else {
                            if self.selectedUrl == "" {
                                self.startVideo(url: (self.contentDetail?.content.hls_url ?? self.contentDetail?.content.trailer_url) ?? "", id: self.contentDetail?.content.id ?? "", isTrailer: self.isTrailer)
                            }
                            else {
                                self.startVideo(url: self.selectedUrl, id: self.contentDetail?.content.id ?? "", isTrailer: self.isTrailer)
                            }
                            //                            }
                        }
                        else if let e = error {
                            Utils.showMessagePop(message: e, type: 1)
                        }
                    }
                }
            }
        }
        else {
            //            self.playButton.isHidden = false
            if let forwardButton = self.videoView?.forwardButton {
                forwardButton.isHidden = true
            } else {
                // Handle the case where videoView or forwardButton is nil
            }
            if let backwardButton = self.videoView?.backwardButton {
                backwardButton.isHidden = true
            } else {
                // Handle the case where videoView or forwardButton is nil
            }
            if let backwardButton = self.videoView?.sliderSeekbar {
                backwardButton.isHidden = true
            } else {
                // Handle the case where videoView or forwardButton is nil
            }
            if let backwardButton = self.videoView?.timerStack {
                backwardButton.isHidden = true
            } else {
                // Handle the case where videoView or forwardButton is nil
            }
            
            DispatchQueue.main.async {
                if self.cat_type != "continue_watching" && self.selected_episode == nil{
                    if self.videoView.playButton != nil {
                        self.videoView.playButton.isHidden = true
                        self.playButton.isHidden = true
                        self.videoView.bufferringIndicator.stopAnimating()
                    }
                }
                else {
                    if self.videoView.playButton != nil {
                        self.videoView.playButton.isHidden = true
                        self.playButton.isHidden = false
                        self.videoView.bufferringIndicator.isHidden = true
                        if self.cat_type == "continue_watching" {
                            self.videoView.playButton.isHidden = true
                            self.playButton.isHidden = false
                            self.videoView.isSeekBarSet = false
                            if let bottomPlayerOptions = self.videoView.bottomPlayerOptions {
                                bottomPlayerOptions.isHidden = true
                            } else {
                                // Handle the case where videoView or forwardButton is nil
                            }
                            
                        }
                        else{
                            self.videoView.isSeekBarSet = true
                        }
                    }
                }
            }
            self.view.bringSubviewToFront(self.playButton)
        }
    }
    
    func useUrlForPlay() -> Bool {
        let index = Globals.leftMeneCatVod.firstIndex { item in
            return item.name.uppercased() == "MUSIC VIDEOS"
        }
        
        if Globals.leftMenuSelectedIndex.row == index
        {
            return true
        }
        else {
            let index = Globals.leftMeneCatVod.firstIndex { item in
                return item.name.uppercased() == "NEWS"
            }
            if Globals.leftMenuSelectedIndex.row == index
            {
                return true
            }
            else {
                return false
            }
        }
    }
    
    func acceptContent(accept: Bool) {
        if accept == true {
            self.playButton.isHidden = true
            
            if self.useUrlForPlay() == true {
                if let url = self.contentDetail?.content.hls_url {
                    self.isTrailer = false
                    var newUrl = ""
                    self.getStreamURL(cat_id: self.contentDetail?.content.id ?? "") { url in
                        newUrl = url ?? ""
                        self.startVideo(url: newUrl, id: self.contentDetail?.content.id ?? "", isTrailer: self.isTrailer)
                    }
                }
            }
            else {
                if let url = self.contentDetail?.content.trailer_url {
                    self.isTrailer = true
                    //                    var newUrl = ""
                    //                    self.getStreamURL(cat_id: self.contentDetail!.content.id) { url in
                    //                        newUrl = url ?? ""
                    self.startVideo(url: url, id: self.contentDetail?.content.id ?? "", isTrailer: self.isTrailer)
                    //                    }
                }
            }
        }
        else {
            self.playButton.isHidden = false
            DispatchQueue.main.async {
                if self.videoView.playButton != nil {
                    self.videoView.playButton.isHidden = true
                }
            }
            self.view.bringSubviewToFront(self.playButton)
        }
    }
    
    
    @IBOutlet weak var videoView : VideoPlayer!
    @IBOutlet weak var imageViewThumb : UIImageView!
    @IBOutlet weak var collectionView : UICollectionView!
    @IBOutlet weak var activityIndicator : UIActivityIndicatorView!
    @IBOutlet weak var videoTop : NSLayoutConstraint!
    @IBOutlet weak var videoBottom : NSLayoutConstraint!
   // var sessionManager: GCKSessionManager!
    @IBOutlet weak var backLeading: NSLayoutConstraint!
    @IBOutlet weak var backTop: NSLayoutConstraint!
    @IBOutlet weak var backButton : UIButton!
    @IBOutlet weak var playButton : UIButton!
    var isFrom:String = ""
    var isfromViewAll : Bool = false
    var isFromDownload : Bool = false
    var contentDetail : ModelContent?
    var recommended : ModelRecommended?
    var similars : ModelRecommended?
    var contentId : String = ""
    var cat_type : String = ""
    var content: ModelHomeCategoryContent?
    var isLastEpisode = false
    var screenDisappeared = false
    var isLoadingShow = false
    var isFirstLaunch = true
    let playerServer = GCDWebServer()
    var selectedUrl = ""
    var OffSetCount = 0
    var MaxCount = 50
    var isPlayBtnPress = false
    private var moreSelected = false
    var layout = "vertical_9x16"
    var selectedIndex = -1
    var selected_episode: ModelSeasonEpisode?
    var viewController: UIViewController?
    var newContentDetail : NewContentDetailModal?
    var isTrailer : Bool = false
    var isBackFromFullScreen : Bool = false
    var shareObject : UIActivityViewController?
    var  mainViewObject : UIViewController?
    var bottomSelectedTotalEpisodes = 0
    //    var status: String?
    //    let animations = AnimationType.allCases
    let playerController = AVPlayerViewController()
    var player : AVPlayer!
    var isAd : Bool = false
    var transactionList = [ModelTransactionHistory]()
    var isFromWatchList : Bool = false
    var isSelectionEnabled = true
    
//    var contentIDs: [String] = []//MARK: This is used for get contentid of every content on the contentdetail view controller
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        //self.sessionManager = GCKCastContext.sharedInstance().sessionManager
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleAppDidEnterBackground), name: NSNotification.Name("AppDidEnterBackground"), object: nil)
        
        print(" Globals.CurrentPackageCount -- currentPackageCount",Globals.CurrentPackageCount)
        if self.cat_type != "continue_watching" {
//            if Globals.isSubscribe && Globals.isParentalLockEnabled {
//                
//                if Globals.loggedInUser?.restriction_level == -1 {                  // All content restrict = -1
//                    self.backButton.isUserInteractionEnabled = true
//                    Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
//                }
//                else if Globals.loggedInUser?.restriction_level == 999 {            // No restrictions = 999
//                    self.playVod()
//                }
//                else if (Globals.loggedInUser?.restriction_level ?? 0) < 999            //999 se small ->
//                {
//                    if Int(content?.age_group ?? "") == 999 || Int(self.contentDetail?.content.age_group ?? "") == 999{                           // content age group == 999 -> No retriction
//                        self.playVod()
//                    }
//                    else if Int(content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content?.age_group ?? "") == -1 || Int(self.contentDetail?.content.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.contentDetail?.content.age_group ?? "") == -1
//
//                    {
//                        self.backButton.isUserInteractionEnabled = true
//                        Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
//
//                    }
//                    else{
//                        self.playVod()
//                    }
//                }
//            }
        }
        navigationController?.navigationBar.isHidden = true
        // let vc = VideoPlayer()
        pipController?.delegate = self
        
        //        self.collectionView.contentInset = UIEdgeInsets(top: 15, left: 0, bottom: 0, right: 0)
        
        let collectionCell = UINib(nibName: "CollectionCellHomeHorizontalRect", bundle: nil)
        collectionView.register(collectionCell, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRect")
        
        let collectionCellStar = UINib(nibName: "CollectionCellStarting", bundle: nil)
        collectionView.register(collectionCellStar, forCellWithReuseIdentifier: "CollectionCellStarting")
        
        let collectionCellSynopsis = UINib(nibName: "CollectionCellContentDetail", bundle: nil)
        collectionView.register(collectionCellSynopsis, forCellWithReuseIdentifier: "CollectionCellContentDetail")
        
        let nibShows = UINib(nibName: "CollectionCellShowsDetail", bundle: nil)
        collectionView.register(nibShows, forCellWithReuseIdentifier: "CollectionCellShowsDetail")
        
        let headerNib = UINib(nibName: "CollectionViewHeaderTitle", bundle: nil)
        collectionView.register(headerNib, forSupplementaryViewOfKind: "UICollectionElementKindSectionHeader", withReuseIdentifier: "CollectionViewHeaderTitle")
        
        NotificationCenter.default.addObserver(self, selector: #selector(playerStateNotification(_:)), name: NSNotification.Name(rawValue: "playerStateNotification"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(backButtonHideUnhideNotification(_:)), name: NSNotification.Name(rawValue: "userTouchOnFullScreen"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(BackFromFullScreenNotification(_:)), name: NSNotification.Name(rawValue: "isFromFullScreen"), object: nil)
        
        
        DispatchQueue.main.async { [self] in
            self.view.bringSubviewToFront(self.videoView)
            self.videoView.viewController = self
            self.videoView.videoTop = self.videoTop
            self.videoView.videoBottom = self.videoBottom
            self.videoView.delegate = self
        }
        if contentDetail != nil {
            
            if (!hasSeason()) {
                self.getContentSimilar()
                self.showImageThumb()
            }
            DispatchQueue.main.async {
                self.collectionView.reloadData()
                self.activityIndicator.stopAnimating()
                //                ProgressHUD.dismiss()
                
                
                
                //                   DispatchQueue.main.async {
                //                       self.playVideoOffline()
                //                   }
            }
        }
        else {
            
            //            if let userId = Globals.loggedInUser?.id {
            if let userId = Globals.loggedInUser?.id,
               let devices = Globals.activeSubscribe?.packages_list.first?.device_restriction,
               let type = Globals.activeSubscribe?.packages_list.first?.restriction_type {
                
                DispatchQueue.global().async {
                    if !self.isFromDownload{
                        HomeRequest().ifAllowedDevice(userId: "\(userId)", type: type, devices: devices) { (status, error) in
                            
                            if ( status == true ) {
                                DispatchQueue.main.async {
                                    
                                    self.getContentDetail()
                                    
                                    //                                self.playButton.isHidden = false
                                    //                                self.view.bringSubviewToFront(self.playButton)
                                    
                                }
                            }
                            else {
                                DispatchQueue.main.async {
                                    if let msg = error {
                                        if msg == "Device limit exceeded" {
                                            guard let userID = Globals.loggedInUser?.id else {
                                                return
                                            }
                                            LoginRequest().hitLogout(userID: String(userID), logout_type: "all") { (status) in
                                                
                                                if status {
                                                    
                                                }
                                                else {
                                                    print("Not able to logout")
                                                }
                                                
                                                DispatchQueue.main.async {
                                                    Utils.removedLoggedInInformation()
                                                    SceneDelegate.getSceneDelegate().showDashboard()
                                                }
                                            }
                                        }
                                        else {
                                            Utils.showMessagePop(message: (error != nil) ? error! : "Internal server error", type: 1)
                                        }
                                    }
                                    else {
                                        Utils.showMessagePop(message: "Internal server error", type: 1)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            else {
                DispatchQueue.global().async {
                    self.getContentDetail()
                }
            }
        }
        DispatchQueue.main.async {
            self.adjustVideoView()
            self.view.bringSubviewToFront(self.backButton)
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(seasonChanged(_:)), name: NSNotification.Name(rawValue: "seasonChanged"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(pipChangeHandlerNotification(_:)), name: NSNotification.Name(rawValue: "pipChangeHandlerNotification"), object: nil)
        
        isFrom = ""
    }
    
    @objc func seasonChanged(_ notification: NSNotification){
        if let seasonId = notification.userInfo?["value"] as? String{
            self.getEpisodesforSeason(id: seasonId)
        }
        if let index = notification.userInfo?["index"] as? Int{
            self.selectedIndex = index
        }
    }
    
    @objc func pipChangeHandlerNotification(_ notification: NSNotification) {
        if let isPIPMode = notification.userInfo?["value"] as? Bool {
            if isPIPMode == true {
                self.imageViewThumb.isHidden = true
            }
            else {
                self.imageViewThumb.isHidden = true
            }
        }
    }
    
    @objc func playerStateNotification(_ notification: NSNotification) {
        if let isPlayerFullMode = notification.userInfo?["isPlayerFullMode"] as? Bool {
            if isPlayerFullMode == true {
                self.backButton.isHidden = false
                self.backTop.constant = 10
                if deviceHasNotch {
                    self.backLeading.constant = (isPad ? -8 : 40)
                }else{
                    self.backLeading.constant = (isPad ? -8 : -8)
                }
                //   self.videoTop.constant = 0
                
            }
            else {
                self.backButton.isHidden = false
                //      self.videoTop.constant = 0
                self.backTop.constant = 10
                self.backLeading.constant = -5
            }
            // self.navigationController?.navigationBar.isHidden = true
        }
    }
    
    @objc func backButtonHideUnhideNotification(_ notification: NSNotification) {
        if let isHide = notification.userInfo?["userTouchOnScreen"] as? Bool {
            if isHide == true {
                self.backButton.isHidden = true
            }else{
                self.backButton.isHidden = false
            }
            
        }
    }
    
    @objc func BackFromFullScreenNotification(_ notification: NSNotification) {
        self.videoView.isHidden = false
        if let isBackFromFullScreen = notification.userInfo?["isFullScreenVisible"] as? Bool {
            self.isBackFromFullScreen = isBackFromFullScreen
            if !self.isBackFromFullScreen {
                AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
                
                if isPad {
                    let height = UIScreen.main.bounds.width
                    let width = UIScreen.main.bounds.height
                    let h = height - (isPad ? 0 : 55) - width * 9 / 16
                    self.videoBottom.constant = h
                }
                
                DispatchQueue.main.async {
                    // Assuming you want to keep the existing frame properties
                    //                    var frame = self.collectionView.frame
                    //                    frame.origin.x = 0
                    //                    self.collectionView.frame = frame
                    
                    // Resetting constraints (assuming you are using Auto Layout)
                    //                    self.collectionView.removeConstraints(self.collectionView.constraints)
                    
                    // Apply new constraints or update existing ones
                    // Replace the following constraints with your actual constraints
                    //                    self.collectionView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor).isActive = true
                    //                    self.collectionView.topAnchor.constraint(equalTo: self.videoView.topAnchor).isActive = true
                    //                    self.collectionView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor).isActive = true
                    //                    self.collectionView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor).isActive = true
                    
                    // Reload and layout the collection view
                    //                    self.collectionView.reloadData()
                    //                    self.collectionView.layoutIfNeeded()
                    //                    self.collectionView.needsUpdateConstraints()
                    
                    if self.contentDetail != nil {
                        
                        self.collectionView.setContentOffset(CGPoint(x:0,y:0), animated: true)
                        self.collectionView.setContentOffset(.zero, animated: false)
                        self.collectionView?.scrollToItem(at: IndexPath(row: 0, section: 0),
                                                          at: .top,
                                                          animated: true)
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [self] in
                            self.collectionView.reloadData()
                            self.collectionView.layoutIfNeeded()
                        }
                    }
                }
            }
        }
        //        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "isFromFullScreen"), object: nil)
        
    }
    
    @IBAction func playButtonPressed(_ button : UIButton) {
        DispatchQueue.main.async {
            
            // Example usage for Content_Played event:
            let contentPlayedAttributes: [String: Any] = [
                "carousel": "section - \(self.contentDetail?.content.categories ?? "")",
                "category": self.contentDetail?.content.categories ?? "",
                "language": self.contentDetail?.content.meta?.language ?? "",
                "content_url": self.contentDetail?.content.hls_url ?? "",
                "title": self.contentDetail?.content.title ?? "",
                "duration": self.contentDetail?.content.duration ?? "",
                "artist_name": self.contentDetail?.content.groupInfo?.name ?? "", // Replace with actual artist name if applicable
                "os": "iOS"
            ]
         //   AnalyticsHandler.trackMoEngageEvent(eventName: "Content_Played", attributes: contentPlayedAttributes)
            
            
            self.isPlayBtnPress = true
            if self.contentDetail != nil {
                if Globals.isSubscribe{
                    if self.contentDetail?.content.access_type == "paid"{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "")
                    }else{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "")
                    }
                }else{
                    if self.contentDetail?.content.access_type == "paid"{
                        self.isTrailer = true
                        self.makePlayerReady(url: self.contentDetail?.content.trailer_url ?? "" )
                    }else{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "")
                    }
                }
            }
        }
    }
    
    
    @IBAction func backButtonPressed(_ button : UIButton) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.videoView.stopPlayer()
        }
//        if let pipController = videoView.pipController, pipController.isPictureInPictureActive {
//            pipController.stopPictureInPicture()
//        }
//        print("FromWhereToBack:-", isBackFromFullScreen)
//               DispatchQueue.main.async {
//                   if self.videoView.playerSettingsView != nil {
//                       if self.videoView.playerSettingsView.isHidden == false {
//                           self.videoView.btnHideSettingView(self)
//                       }
//
//                   }
//                   if self.videoView.seasionSelectorView != nil {
//                       if self.videoView.seasionSelectorView.isHidden == false {
//                           self.videoView.btnHideSeasionView(self)
//                       }
//                   }
//               }
//               DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//                   self.collectionView.reloadData()
//               }
//               //        Utils.cleanupSessionClicked()
//               self.videoView.plugin.fireStop()
//               if isBackFromFullScreen == true {
//                   DispatchQueue.main.async {
//                       if self.isFromDownload{
//                       self.navigationController?.popViewController(animated: true)
//                       self.isBackFromFullScreen = false
//                       }
//                       else{
//                           self.videoView.dismissFullScreen()
//                           self.isBackFromFullScreen = false
//                       }
//                   }
//               }else{
//
//                   DispatchQueue.main.asyncAfter(deadline: .now() + 0) {
//
//                       AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
//                       self.viewController?.setNeedsStatusBarAppearanceUpdate()
//                       if #available(iOS 16.0, *) {
//                           self.viewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
//                       } else {
//                           UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
//                           UIViewController.attemptRotationToDeviceOrientation()
//                       }
//                       NotificationCenter.default.post(name: NSNotification.Name(rawValue: "playerStateNotification"), object: nil, userInfo: ["isPlayerFullMode": false])
//
//                       DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//
//                           self.navigationController?.navigationBar.isHidden = false
//                           self.navigationController?.popViewController(animated: true)
//
//                       }
//                   }
//               }
//        if let pipController = pipController, pipController.isPictureInPictureActive {
//                    pipController.stopPictureInPicture()
//                }
        
        
        if let pipController = videoView.pipController, pipController.isPictureInPictureActive {
            pipController.stopPictureInPicture()
        }
                
                        
                print("FromWhereToBack:-", isBackFromFullScreen)
                DispatchQueue.main.async {
                    if self.videoView.playerSettingsView != nil {
                        if self.videoView.playerSettingsView.isHidden == false {
                            self.videoView.btnHideSettingView(self)
                        }
                        
                    }
                    if self.videoView.seasionSelectorView != nil {
                        if self.videoView.seasionSelectorView.isHidden == false {
                            self.videoView.btnHideSeasionView(self)
                        }
                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.collectionView.reloadData()
                }
                //        Utils.cleanupSessionClicked()
               // self.videoView.plugin.fireStop()
                if isBackFromFullScreen == true {
                    DispatchQueue.main.async {
                        self.videoView.dismissFullScreen()
                        self.isBackFromFullScreen = false
                    }
                }else{
                    if isfromViewAll{
                        self.navigationController?.navigationBar.isHidden = false
                        self.navigationController?.popViewController(animated: true)
                    }else if isFromWatchList{
                        self.navigationController?.popViewController(animated: true)
                        isFromWatchList = false
                    }
                    else{
                        self.navigationController?.navigationBar.isHidden = false
                        self.navigationController?.popToRootViewController(animated: true)
                    }
                   
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    self.videoView.stopPlayer()
                }
    }
    
    func adjustVideoView() {
        let width = UIScreen.main.bounds.width
        let height = UIScreen.main.bounds.height
        let h = height - (isPad ? 0 : 55) - width * 9 / 16;
        self.videoBottom.constant = h
    }
    
    //    func isContentAllowedToPlayInSubscription() -> Bool {
    //        if let content = self.contentDetail {
    //
    //            if ( content.content.access_type == "paid" ) {
    //
    //                if let subscription = Globals.activeSubscribe {
    //                    if let subItems = subscription.subs_vod_item {
    //                        if !subItems.contains(content.content.id ) {
    //
    //                            Utils.showMessagePop(message: "Subscribe first!", type: 1)
    //                            return false
    //                        }
    //                    }
    //                }
    //            }
    //        }
    //        return true
    //    }
    
    func playVideoOffline(url: String, contentId: String, content: ModelContentDetail, episode: ModelSeasonEpisode) {
        
        //        print("Playing video offline...")
        //        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [self] in
        //
        //                        if ( self.screenDisappeared == false) {
        //
//                    self.videoView.isFullScreen = false
        //            self.videoView.commonInit()
        //            self.videoView.isFromContinueWatching = true
        //            self.videoView.fullScreenVideo(button: UIButton())
        //            self.videoView.contentInfo = content
        //            self.videoView.episode = episode
        //            self.videoView.playVideoWithFileName(url , ctntId: contentId, offline: true)
        //            self.videoView.setInfo(content: content, episode: episode, isLast: true)
        //
        //                    }
        //        }
//        self.videoView.isFullScreen = true
//        self.videoView.fullScreenVideo(button: UIButton())
//        self.videoView.playVideoWithFileName(url, ctntId: "")
//        self.videoView.player?.play()
        let playerUrlAsset = url
        print(url)
        let urlAsset = URL(string: playerUrlAsset)
        
        let asssst = AVAsset(url: urlAsset!)
        print("ContentDetailViewController      -    \(asssst)")
        let strongSelf = AVPlayerItem(asset: asssst)
        // strongSelf.player.replaceCurrentItem(with: strongSelf.playerItem)
        
        
       player = AVPlayer(playerItem: strongSelf)
//        let playerController = AVPlayerViewController()
        playerController.player = player
        self.addChild(playerController)
    
        
//        self.videoView.playVideoWithFileName(url , ctntId: contentId, offline: true)
//        self.videoView.setInfo(content: content, episode: episode, isLast: true)
        self.view.addSubview(playerController.view)
        playerController.view.frame = self.view.frame
        playerController.exitsFullScreenWhenPlaybackEnds = true
        player.play()
        AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.landscape, andRotateTo: UIInterfaceOrientation.landscapeRight)
        
    }
    func stopAndDeallocatePlayer() {
        playerController.player?.pause()
        playerController.player?.replaceCurrentItem(with: nil)
        playerController.player = nil
    }
    
    func convertTsFileMP4(localAddress: String){
        DispatchQueue.main.async {
            let command = "-i '\(localAddress)' '\(localAddress)'"
            
            let result = MobileFFmpeg.execute(command)
            if result == RETURN_CODE_SUCCESS {
                print("Conversion Done Successfully")
                // Transcode completion
            }
        }
    }
    
//    override func viewWillAppear(_ animated: Bool) {
//        screenDisappeared = false
//        navigationController?.navigationBar.isHidden = true
//        if self.cat_type == "continue_watching" {
//            self.collectionView.isHidden = true
//            self.videoView.isHidden = true
//            self.backButton.isHidden = true
//        }else {
//            self.backButton.isHidden = false
//            self.videoView.isHidden = false
//            self.collectionView.isHidden = false
//        }
//        
//        super.viewWillAppear(animated)
//
//        print("screenWidth:-", UIScreen.main.bounds.size.width)
//        print("screenHeight:-", UIScreen.main.bounds.size.height)
//        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
//        
//    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        screenDisappeared = false
        if ((pipController?.isPictureInPictureActive) != nil)
        {
            pipController?.stopPictureInPicture()
        }
        navigationController?.navigationBar.isHidden = true
        if self.cat_type == "continue_watching" {
            self.collectionView.isHidden = true
            self.videoView.isHidden = true
            self.backButton.isHidden = true
        }else {
            self.backButton.isHidden = false
            self.videoView.isHidden = false
            self.collectionView.isHidden = false
        }
        
       
//        print("Array Of Id's", contentIDs)   //MARK: This is used for get contentid of every content on the contentdetail view controller
        print("screenWidth:-", UIScreen.main.bounds.size.width)
        print("screenHeight:-", UIScreen.main.bounds.size.height)
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleAppDidEnterBackground), name: NSNotification.Name("AppDidEnterBackground"), object: nil)
        
        
        navigationController?.navigationBar.isHidden = false
        if !Globals.isloggedIn{
            UserDefaults.standard.set(false, forKey: "isAgeGroup18")
        }
        Globals.cellAutoPlaying?.pauseAutoPlay()
        AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
        screenDisappeared = true
        
        self.videoView.stopPlayer()
      //  self.videoView.plugin.fireStop()
        playerController.player?.pause()
        playerController.player?.replaceCurrentItem(with: nil)
        if (self.playerServer.isRunning) {
            self.playerServer.stop()
        }
    }
    override func viewDidAppear(_ animated: Bool) {
        self.view.bringSubviewToFront(self.backButton)
    }
    //    override func viewDidDisappear(_ animated: Bool) {
    //
    //         let audioSession = AVAudioSession.sharedInstance()
    //            audioSession.removeObserver(self, forKeyPath: "outputVolume", context: nil)
    //
    //    }
    
    @objc func handleAppDidEnterBackground() {
        videoView.pauseVideo()
    }
    func getContentWatchAndFavouriteDetail() {
        if Network.reachability?.status == .unreachable{
            loadNetworkMessageViewController()
        }
        //        DispatchQueue.main.async {
        //            self.activityIndicator.startAnimating()
        //        }
        self.callInContinueWatching()
        
        if Globals.isSubscribe && Globals.isParentalLockEnabled {
            
            if Globals.loggedInUser?.restriction_level == -1 {
                DispatchQueue.main.async {// All content restrict = -1
                    self.backButton.isUserInteractionEnabled = true
                    Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                }
            }
            else if Globals.loggedInUser?.restriction_level == 999 {            // No restrictions = 999
                //                DispatchQueue.main.async {
                //                    self.activityIndicator.startAnimating()
                //                }
                self.callInContinueWatching()
            }
            else if (Globals.loggedInUser?.restriction_level ?? 0) < 999            //999 se small ->
            {
                if Int(content?.age_group ?? "") == 999 || Int(self.contentDetail?.content.age_group ?? "") == 999{                           // content age group == 999 -> No retriction
                    //                    DispatchQueue.main.async {
                    //                        self.activityIndicator.startAnimating()
                    //                    }
                    self.callInContinueWatching()
                }
                else if Int(content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content?.age_group ?? "") == -1  || Int(self.contentDetail?.content.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.contentDetail?.content.age_group ?? "") == -1                      //
                {
                    DispatchQueue.main.async {// All content restrict = -1
                        self.backButton.isUserInteractionEnabled = true
                        Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                    }
                    
                }
                else{
                    //                    DispatchQueue.main.async {
                    //                        self.activityIndicator.startAnimating()
                    //                    }
                    self.callInContinueWatching()
                }
            }
        }
    }
    func callInContinueWatching() {
        HomeRequest().getContentWatchAndFavouriteDetail(content_id: self.contentId) { (response, error) in
            if let res = response as? NewContentDetailModal {
                DispatchQueue.main.async {
                    self.activityIndicator.stopAnimating()
                    //                    ProgressHUD.dismiss()
                    
                }
                self.newContentDetail = res
                self.videoView.videoNewContentDetail = self.newContentDetail
                
                if self.cat_type == "continue_watching"{
                    self.videoView.isFrom = "continue_watching"
                    DispatchQueue.main.async {
                        self.backButton.isUserInteractionEnabled = true
                        
                    }
                    
                    if self.contentDetail != nil {
                        self.isTrailer = false
                        //                            if let contentWatch = self.newContentDetail?.content_watched, contentWatch.count > 0, let duration = contentWatch[0].duration, duration > 0 {
                        //                                    let time = CMTimeMake(value: Int64(duration), timescale: 1)
                        //                                self.videoView.player?.seek(to: time)
                        //                            }
                        DispatchQueue.main.async {
                            self.playButton.isHidden = true
                            self.videoView.isFullScreen = false
                            self.videoView.commonInit()
                            self.videoView.spriteImageUrl = self.contentDetail?.content.sprite_url?.web ?? ""
                            self.videoView.isFromContinueWatching = true
                            self.videoView.fullScreenVideo(button: UIButton())
                            self.collectionView.isHidden = false
                            self.videoView.isHidden = false
                            self.backButton.isHidden = false
                            
                            
                            
                            if Globals.isSubscribe && Globals.isParentalLockEnabled {
                                
                                if Globals.loggedInUser?.restriction_level == -1 {
                                    
                                }
                                else if Globals.loggedInUser?.restriction_level == 999 {            // No restrictions = 999
                                    
                                    self.internalFunctionForContinueWatch()
                                    
                                }
                                else if (Globals.loggedInUser?.restriction_level ?? 0) < 999            //999 se small ->
                                {
                                    if Int(self.content?.age_group ?? "") == 999 || Int(self.contentDetail?.content.age_group ?? "") == 999 {                           // content age group == 999 -> No retriction
                                        self.internalFunctionForContinueWatch()
                                    }
                                    else if Int(self.content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.content?.age_group ?? "") == -1 || Int(self.contentDetail?.content.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.contentDetail?.content.age_group ?? "") == -1                        //
                                    {
                                        
                                    }
                                    else{
                                        self.internalFunctionForContinueWatch()
                                    }
                                }
                            }
                            else {
                                self.internalFunctionForContinueWatch()
                            }
                            
                            
                            if Globals.isSubscribe && Globals.isParentalLockEnabled {
                                
                            }
                            else {
                                
                            }
                        }
                    }
                }
                DispatchQueue.main.async {
                    self.collectionView.reloadData()
                }
            }
        }
    }
    fileprivate func internalFunctionForContinueWatch() {
        // No restrictions = 999
        
        self.videoView.playVideoWithFileName(self.contentDetail?.content.hls_url ?? "" , ctntId: self.contentId, offline: false)
        self.videoView.setInfo(content: self.contentDetail?.content ?? ModelContentDetail(), episode: self.selected_episode, isLast: true)
        
        if self.videoView.isFromContinueWatching == true {
            self.videoView.playPauseVideo(button: UIButton(), withRate: 1.0) // Play the video
        }
        else {
            self.videoView.playPauseVideo(button: UIButton(), withRate: 0) // Play the video
        }
    }
    
    func getContentDetail() {
        if Network.reachability?.status == .unreachable
        {
            if !isFromDownload{
                DispatchQueue.main.async {
                    let storyboard = UIStoryboard(name: "Login", bundle: nil)
                    let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                    //vc.modalPresentationStyle = .fullScreen
                    vc.viewController = self
                    self.present(vc, animated: true)
                }
            }
            return
        }
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
            //            ProgressHUD.animate(self.status, .activityIndicator)
            
        }
        
        DispatchQueue.global().async {
            
            HomeRequest().getContentDetail(content_id: self.contentId) { (response, error) in
                if let res = response as? ModelContent {
                    DispatchQueue.main.async {
                        self.activityIndicator.startAnimating()
                        //                        ProgressHUD.animate(self.status, .activityIndicator)
                        
                        self.videoView.stopPlayer()
                        if (self.playerServer.isRunning) {
                            
                            self.playerServer.stop()
                            //self.videoView.plugin.fireStop()
                        }
                    }
                    self.contentDetail = res
                    if !Globals.isloggedIn{
                        if Int(self.contentDetail?.content.age_group ?? "") ?? 0 >= 18 || self.contentDetail?.content.access_type.lowercased() == "paid" || self.contentDetail?.content.access_type.lowercased() == "free" {
                            UserDefaults.standard.set(false, forKey: "isAgeGroup18")
                        }else{
                            UserDefaults.standard.set(true, forKey: "isAgeGroup18")
                        }
                    }
                    if self.content == nil {
                        self.content = ModelHomeCategoryContent()
                        self.content?.age_group = res.content.age_group
                    }
                    self.videoView.sessionDetail = res.content.groupInfo
                    if res.content.id == "" || res.content.id == "0" {
                        self.getEpisodesforSeason(id: res.content.groupInfo?.child?.first?.id ?? "")
                    }
                    else {
                        self.getEpisodesforSeason(id: res.content.season_id)
                    }
                    if  Globals.isloggedIn == true {
                        self.getContentWatchAndFavouriteDetail()
                    }
                    
                    if (!self.hasSeason()) {
                        self.getContentSimilar()
                    }
                    DispatchQueue.main.async {
                        self.showImageThumb()
                        self.activityIndicator.stopAnimating()
                        //                        ProgressHUD.dismiss()
                        
                        let downloadPath = DownloadController().isContentDownloaded(content: res.content)
                        if ( !downloadPath.isEmpty ) {
                            self.contentDetail?.content.download_path = downloadPath
                            //                        self.playVideoOffline()
                        }
                        else {
                            if Globals.isAutoPlay == false && Globals.isloggedIn == true {
                                self.playButton.isHidden = false
//                                DispatchQueue.main.async {
//                                    if self.videoView.playButton != nil {
//                                        self.playButton.isHidden = true
//                                        //                                        self.playButton.isHidden = true
//                                    }
//                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                    if Globals.isSubscribe{
                                        if self.contentDetail?.content.access_type == "paid"{
                                            self.isTrailer = false
                                            self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                                        }else{
                                            self.isTrailer = false
                                            self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "")
                                        }
                                    }else{
                                        if self.contentDetail?.content.access_type == "paid"{
                                            self.isTrailer = true
                                            self.makePlayerReady(url: self.contentDetail?.content.trailer_url ?? "" )
                                        }else{
                                            self.isTrailer = false
                                            self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                                        }
                                    }
                                }
                                self.view.bringSubviewToFront(self.playButton)
                            }
                            else {
                                if Globals.isAutoPlay == false {
                                    self.playButton.isHidden = false
                                    DispatchQueue.main.async {
                                        if self.videoView.playButton != nil {
                                            self.playButton.isHidden = true
                                            //                                        self.playButton.isHidden = true
                                        }
                                    }
                                    self.view.bringSubviewToFront(self.playButton)
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    if Globals.isSubscribe{
                                        if self.contentDetail?.content.access_type == "paid"{
                                            self.isTrailer = false
                                            self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                                        }else{
                                            self.isTrailer = false
                                            self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "")
                                        }
                                    }else{
                                        if self.contentDetail?.content.access_type == "paid"{
                                            self.isTrailer = true
                                            self.makePlayerReady(url: self.contentDetail?.content.trailer_url ?? "" )
                                        }else{
                                            self.isTrailer = false
                                            self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                                        }
                                    }
                                }
                            }
                        }
                        var deviceType = UIDevice.current.model
                        if deviceType == "iPhone"{
                            deviceType = "iPHONE"
                        }
                        if deviceType == "iPad"{
                            deviceType = "iPAD"
                        }
                        
                        let contentViewedAttributes: [String: Any] = [
                            "content_title": self.contentDetail?.content.title ?? "",
                            "os": "iOS",
                            "genre": self.contentDetail?.content.meta?.genre ?? "",
                            "device_name": deviceType,
                            "content_id": self.contentDetail?.content.id ?? "",
                            "episode_title": self.contentDetail?.content.series_title ?? "",
                            "content_type": self.contentDetail?.content.access_type ?? "",
                            "click_event": "play", // Example click event
                            "content_duration": self.contentDetail?.content.duration ?? "",
                            "content_streamid": self.contentDetail?.content.season_id ?? "",
                            "content_url": self.contentDetail?.content.hls_url ?? ""
                        ]
                  //      AnalyticsHandler.trackMoEngageEvent(eventName: "Content_Viewed", attributes: contentViewedAttributes)
                        
                        self.collectionView.reloadData()
                        
                    }
                }
                else{
                    DispatchQueue.main.async {
                        Toast.showToast(message: "Page is not Loading Properly", controller: self)
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [self] in
                        
                        self.navigationController?.popViewController(animated: false)
                        
                    }
                }
            }
        }
    }
    func findViewController() -> UIViewController? {
        var responder: UIResponder? = self
        while let currentResponder = responder {
            if let viewController = currentResponder as? UIViewController {
                return viewController
            }
            responder = currentResponder.next
        }
        return nil
    }
    
    func getEpisodesforSeason(id : String) {
        
        if Network.reachability?.status == .unreachable{
            //            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
            //            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
            //            self.viewController?.present(alert, animated: true, completion: nil)
            if !isFromDownload{
                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as? NoNetworkMessagePopUpViewController
                //vc.modalPresentationStyle = .fullScreen
                vc?.viewController = self
                self.viewController?.present(vc ?? UIViewController(), animated: true)
            }
            return
        }
        
        DispatchQueue.global().async {
            HomeRequest().getEpisodesForSeason(seasonId: id, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)") { response, error in
                
                if let res = response as? ModelSeasonEpisodes {
                    if res.content.count > 0 {
                        // Sort episodes by episode_number
                        let sortedEpisodes = res.content.sorted { (episode1, episode2) -> Bool in
                            guard let num1 = Int(episode1.episode_number.dropFirst()),
                                  let num2 = Int(episode2.episode_number.dropFirst()) else {
                                return false
                            }
                            return num1 < num2
                        }
                        
                        // Select the first episode after sorting
                        self.selected_episode = sortedEpisodes.first
                        
                        if let selectedEpisode = self.selected_episode {
                            print(selectedEpisode.episode_number)
                        }
                        
                        DispatchQueue.main.async {
                            self.collectionView.reloadData()
                        }
                    }
                }
            }
        }
    }
    
    func getContentSimilar() {
        
        if let ids = self.contentDetail?.content.id {
            
            if Network.reachability?.status == .unreachable
            {
                let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
                alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
                self.present(alert, animated: true, completion: nil)
                if !isFromDownload{
                    let storyboard = UIStoryboard(name: "Login", bundle: nil)
                    let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as? NoNetworkMessagePopUpViewController
                    //vc.modalPresentationStyle = .fullScreen
                    vc?.viewController = self
                    self.present(vc ?? UIViewController(), animated: true)
                }
                return
            }
            
            DispatchQueue.global().async {
                HomeRequest().getContentSimilar(content_ids: ["\(self.contentDetail?.content.genre.first?.id ?? "")",ids]) { (response, error) in
                    
                    if let res = response as? ModelRecommended {
                        
                        self.similars = res
                        
                        DispatchQueue.main.async {
                            
                            self.collectionView.reloadData()
                        }
                    }
                    //                    self.getContentRecommended()
                }
            }
        }
    }
    
    func getContentRecommended() {
        if Network.reachability?.status == .unreachable
        {
            //            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
            //            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
            //            self.present(alert, animated: true, completion: nil)
            if !isFromDownload{
                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as? NoNetworkMessagePopUpViewController
                //vc.modalPresentationStyle = .fullScreen
                vc?.viewController = self
                self.present(vc ?? UIViewController(), animated: true)
            }
            return
        }
        
        DispatchQueue.global().async {
            
            HomeRequest().getContentRecommended(userId: nil) { (response, error) in
                
                if let res = response as? ModelRecommended {
                    self.recommended = res
                    DispatchQueue.main.async {
                        self.collectionView.reloadData()
                    }
                }
            }
        }
    }
    
    func showImageThumb() {
        
        if let contentDetail = contentDetail {
            if isFirstLaunch{
                if contentDetail.content.is_group == "1"{
                    if let thumbs = contentDetail.content.layout_thumbs {
//                    if let thumbs = contentDetail.content.groupInfo?.child?.first?.banner {
                        
                        
//                        let thumb = thumbs.filter { res in
//                            return res.platform.lowercased() == "global" ? true : false
//                        }
                        let url = thumbs.first?.image_size?.first?.url
                        imageViewThumb.setImageWithURLAlamofire(url, placeholderImageName: "masti-placeholder")
                        //                        isFirstLaunch = false
                    }
                } else {
                    if let thumbs = contentDetail.content.layout_thumbs/*?.first?.image_size?.first?.url*/{
//                    if let thumbs = contentDetail.content.thumbs?.first {
//                        let url = thumbs.thumb.small
                        let url = thumbs.first?.image_size?.first?.url
                        imageViewThumb.setImageWithURLAlamofire(url, placeholderImageName: "masti-placeholder1 (1)")
                    }
                }
            }else{
                if let thumbs = contentDetail.content.thumbs?.first {
                    let url = thumbs.thumb.small
                    imageViewThumb.setImageWithURLAlamofire(url, placeholderImageName: "masti-placeholder")
                }
            }
        }
    }
    
    func makePlayerReady(url : String) {
        
        print("Playing video online...")
        
        DispatchQueue.main.async {
            self.playButton.isHidden = false
            DispatchQueue.main.async {
                if self.videoView.playButton != nil {
                    self.videoView.playButton.isHidden = false
                    //                    self.playButton.isHidden = true
                }
            }
            self.view.bringSubviewToFront(self.playButton)
        }
        self.selectedUrl = url
        self.castButtonTapped()
        if Globals.isSubscribe && Globals.isParentalLockEnabled {
            if Globals.loggedInUser?.restriction_level == -1 {
                self.backButton.isUserInteractionEnabled = true
                Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                
            }
            else if Globals.loggedInUser?.restriction_level == 999 {
                self.playVod()
            }
            else if (Globals.loggedInUser?.restriction_level ?? 0) < 999
            {
                if Int(content?.age_group ?? "") == 999 || Int(self.contentDetail?.content.age_group ?? "") == 999{
                    self.playVod()
                }
                else if Int(content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content?.age_group ?? "") == -1 || Int(self.contentDetail?.content.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.contentDetail?.content.age_group ?? "") == -1
                {
                    self.backButton.isUserInteractionEnabled = true
                    Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                    
                }
                else{
                    self.playVod()
                }
            }
        }
        else {
            if url != ""{
                self.playVod()
            }else if url == "" && isPlayBtnPress{
                self.isPlayBtnPress = false
                let _ = Utils.checkUserSubscribeVaildityPush(viewController: self)
            }else{
                self.playVod()
            }
        }
    }
    
    @objc func castButtonTapped() {
//        DispatchQueue.main.async {
//            if self.sessionManager.currentCastSession != nil{
//                let url = URL(string: self.selectedUrl)
//                guard let mediaUrl = url else{
//                    print("invalid mediaUrl")
//                    return
//                }
//                let metadata = GCKMediaMetadata(metadataType: .generic)
//                metadata.setString(self.selected_episode?.title ?? "", forKey: kGCKMetadataKeyTitle)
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
//                print("No device is connected yet")
//            }
//        }
    }
    
    func playVod() {
        if ((pipController?.isPictureInPictureActive) != nil)
        {
            pipController?.stopPictureInPicture()
//            pipController = nil
        }
        if let userId = Globals.loggedInUser?.id {
            print("Playing video online for user ld...")
            
            HomeRequest().ifAllowed(userId: "\(userId)", contentId: self.contentDetail?.content.id ?? "") { status, error in
                
                DispatchQueue.main.async {
                    if ( status == true ) {
                        self.playButton.isHidden = true
                        if self.selectedUrl ==
                            self.contentDetail?.content.trailer_url{
                            self.isTrailer = true
                        }else{
                            self.isTrailer = false
                        }
                        self.startVideo(url: self.selectedUrl, id: self.contentDetail?.content.id ?? "", isTrailer: self.isTrailer)
                    }
                    else if let e = error {
                        Utils.showMessagePop(message: e, type: 1)
                    }
                }
                
            }
        }
        else {
            if self.useUrlForPlay() == true {
                if let url = self.contentDetail?.content.hls_url {
                    
                    let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
                    print ("User Age : \(isAgeGroup18) \n Content age group : \(self.contentDetail?.content.age_group)")
                    
                    let age = self.contentDetail?.content.age_group
                    if (age == "18" || age == "-1" || age == "")  && isAgeGroup18 == false && (Globals.isSubscribe == false)
                    {
                        Utils.showAgeConsultPage(from: self, controller: self)
                    }
                    else {
                        DispatchQueue.main.async {
                            self.playButton.isHidden = true
                            self.isTrailer = false
                            var newUrl = ""
                            self.getStreamURL(cat_id: self.contentDetail?.content.id ?? "") { url in
                                newUrl = url ?? ""
                                self.startVideo(url: newUrl, id: self.contentDetail?.content.id ?? "", isTrailer: self.isTrailer)
                            }
                        }
                    }
                }
            } else {
                if self.contentDetail?.content.access_type.lowercased() == "paid"{
                    if let url = self.contentDetail?.content.trailer_url {
                        
                        let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
                        print ("User Age : \(isAgeGroup18) \n Content age group : \(self.contentDetail?.content.age_group)")
                        
                        let age = self.contentDetail?.content.age_group
                        if (age == "18" || age == "-1" || age == "")  && isAgeGroup18 == false && (Globals.isSubscribe == false)
                        {
                            DispatchQueue.main.async {
                                //                                self.shareObject?.dismiss(animated: false){
                                Utils.showAgeConsultPage(from: self, controller: self)
                                
                                //                                }
                            }
                        }
                        else {
                            DispatchQueue.main.async {
                                self.playButton.isHidden = true
                                self.isTrailer = true
                                //                                var newUrl = ""
                                //                                self.getStreamURL(cat_id: self.contentDetail!.content.id) { url in
                                //                                    newUrl = url ?? ""
                                self.startVideo(url: url, id: self.contentDetail?.content.id ?? "", isTrailer: self.isTrailer)
                                //                                }
                            }
                        }
                    }
                }else{
                    if let url = self.contentDetail?.content.hls_url {
                        
                        let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
                        print ("User Age : \(isAgeGroup18) \n Content age group : \(self.contentDetail?.content.age_group)")
                        
                        let age = self.contentDetail?.content.age_group
                        if (age == "18" || age == "-1" || age == "")  && isAgeGroup18 == false && (Globals.isSubscribe == false)
                        {
                            Utils.showAgeConsultPage(from: self, controller: self)
                        }
                        else {
                            DispatchQueue.main.async {
                                self.playButton.isHidden = true
                                self.isTrailer = false
                                var newUrl = ""
                                self.getStreamURL(cat_id: self.contentDetail?.content.id ?? "") { url in
                                    newUrl = url ?? ""
                                    self.startVideo(url: newUrl, id: self.contentDetail?.content.id ?? "", isTrailer: self.isTrailer)
                                }
                            }
                        }
                    }
                }
            }
            
        }
    }
    
    func startVideo(url: String, id: String, isTrailer : Bool) {
        if ( url.isEmpty ) {
            print("URL is empty / blank.")
            self.backButton.isHidden = false
            self.playButton.isHidden = false
            DispatchQueue.main.async {
                if self.videoView.playButton != nil {
                    if self.videoView.playButton != nil {
                        self.videoView.playButton.isHidden = true
                        self.videoView.subscribeView.isHidden = true
                        
                    }
                }
            }
            self.view.bringSubviewToFront(self.videoView)
            self.view.bringSubviewToFront(self.playButton)
            self.view.bringSubviewToFront(self.backButton)
            return
        }
        self.isTrailer = isTrailer
        DispatchQueue.main.async {
            
            if ( self.screenDisappeared == false) {
                self.playButton.isHidden = true
                if let videoView = self.videoView, let subscribeView = videoView.subscribeView {
                    self.videoView.vwPlayer.alpha = 1.0
                    self.videoView.middlePlayerOption.isHidden = false
                    subscribeView.isHidden = true
                } else {
                    // Handle the case where either self.videoView or videoView.subscribeView is nil.
                    // You might want to log an error or perform other appropriate error handling.
                }
                self.view.bringSubviewToFront(self.videoView)
                self.view.bringSubviewToFront(self.backButton)
                
                self.videoView.playVideoWithFileNameNew(url, ctntId: self.contentDetail?.content.id ?? "", contentDetails: self.contentDetail!, isTrailer: self.isTrailer, spriteUrl: self.selected_episode?.sprite_url?.web ?? "")
                self.videoView.setInfo(content: self.contentDetail?.content ?? ModelContentDetail(), episode: self.selected_episode, isLast: self.isLastEpisode)
                if self.videoView.isFromContinueWatching == true {
                    self.videoView.playPauseVideo(button: UIButton(), withRate: 1.0) // Play the video
                }
                Utils.appsFlyerLogging(name: "Details Page", values: Utils.appsFlyerContentLogging(content_parent_title: self.contentDetail?.content.title ?? "", content_type: self.contentDetail?.content.categories ?? "", content_id: self.contentDetail?.content.id ?? "", content_source: "", playback_state: "Start", episode_title: "", content_parent_id: "\(self.contentDetail?.content.category_ids?.first ?? "")"))
                
            }
        }
    }
}

extension ContentDetailViewController : CollectionCellContentDetailDelegate {
    func videoDownloaded(path: String) {
        self.contentDetail?.content.download_path = path
        DispatchQueue.main.async {
            if ( !self.videoView.isPlaying() ) {
                //                self.playVideoOffline()
            }
        }
    }
    func ShareOptionClicked(object: UIActivityViewController) {
        print("shareObject:-", object)
        self.shareObject = object
        //        self.mainViewObject = mainViewObject
        
        
    }
    func pauseVideoOnNavigate(){
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0){
            self.videoView.player?.pause()
            self.videoView.playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
        }
    }
    func hasSeason() -> Bool {
        if let detail = contentDetail {
            if (Int(detail.content.is_group) == 1) {
                if let seasons = detail.content.groupInfo?.child {
                    
                    if !seasons.isEmpty {
                        return true
                    }
                }
            }
        }
        return false
    }
    
    func getStreamURL(cat_id: String, completion: @escaping (String?)->()) {
        HomeRequest().getStreamData(catId: cat_id) { objResponses in
            guard let objResponse = objResponses else { return }
            if let res = objResponse as? ModelStreamResult {
                completion(res.url)
            }
        }
    }
    func didTapSubscribeButton(for content: ModelContentDetail?) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.videoView.stopPlayer()
        }
        Utils.checkUserSubscribeVaildityPush(viewController: self)
    }
          
}

extension ContentDetailViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, CollectionCellShowsDetailDelegate  {
    func navigateToTransactionHistory() {
        
        if Globals.CurrentPackageCount == 0{
            let story = UIStoryboard(name: "Login", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }else{
            let storyboard = UIStoryboard(name: "Settings", bundle: nil)
            let screen = storyboard.instantiateViewController(withIdentifier: "TransactionHistoryViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
    }
    func navigateToSubscriptionPage() {
        if Globals.CurrentPackageCount == 0{
            let story = UIStoryboard(name: "Login", bundle: nil)
            let screen = story.instantiateViewController(withIdentifier: "SubscriptionViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }else{
            let storyboard = UIStoryboard(name: "Settings", bundle: nil)
            let screen = storyboard.instantiateViewController(withIdentifier: "TransactionHistoryViewController")
            self.navigationController?.pushViewController(screen, animated: true)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0){
            self.videoView.player?.pause()
            self.videoView.playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
        }
    }
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        if hasSeason() {
            return 3
        }
        else if let _ = contentDetail {
            return 4
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if let _ = contentDetail {
            switch (section) {
            case 0:
                return 1
            case 1:
                if (hasSeason()) {
                    return 1
                }
                return self.similars?.content.count ?? 0
            case 2:
                return 1

            case 3:
                return self.recommended?.content.count ?? 0
            default:
                return 0
            }
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        if ( indexPath.section == 0) {
            
            if let contentDetail = contentDetail {
                
                if ( moreSelected ){
                    var constraintSize = CGSize(width: collectionView.frame.size.width, height: CGFloat.greatestFiniteMagnitude)
                    var spacingCount = 1
                    var director = ""
                    if let metaDir = contentDetail.content.meta?.director, metaDir.isEmpty == false {
                        director =  "\n" + "Director: "  + metaDir
                        spacingCount += 1
                    }
                    
                    var advisory = ""
                    if contentDetail.content.content_advisory.isEmpty == false {
                        advisory = "\n" + "Content Advisory: "  + advisory
                        spacingCount += 1
                    }
                    
                    var context = ""
                    if contentDetail.content.context.isEmpty == false {
                        context = "\n" + "Content Advisory: " +   context
                        spacingCount += 1
                    }
                    
                    var theme = ""
                    if contentDetail.content.theme.isEmpty == false {
                        theme =  "\n" + "Theme: " + theme
                        spacingCount += 1
                    }
                    
                    var impact = ""
                    if contentDetail.content.impact.isEmpty == false {
                        impact =  "\n" + "Tone and Impact: " + impact
                        spacingCount += 1
                    }
                    
                    var audience = ""
                    if contentDetail.content.target_audience.isEmpty == false {
                        audience =  "\n" + "Target Audience: " + audience
                        spacingCount += 1
                    }
                    
                    
                    var plot = "Synopsis: " + contentDetail.content.des
                    if contentDetail.content.is_group == "1"{
                        if  Globals.isSubscribe == true {
                            plot = "\n" + "Synopsis: " + contentDetail.content.des
                        }else{
                            plot = "\n" + "Synopsis: " + contentDetail.content.season_des
                        }
                    }
                    
                    
                    
                    let text = "\(plot)\n\(director)\n\(advisory)\n\(context)\n\(theme)\n\(impact)\n\(audience)"
                        
                        // Define constraint size
                        let constraintWidth = collectionView.frame.size.width - 16 // Adjust for padding if any
//                        let constraintSize = CGSize(width: constraintWidth, height: .greatestFiniteMagnitude)
                        
                        // Calculate bounding box
                        let boundingBox = text.boundingRect(with: constraintSize,
                                                            options: .usesLineFragmentOrigin,
                                                            attributes: [.font: UIFont(name: "GothamHTF-Medium", size: 14) as Any],
                                                            context: nil)
                        
                        // Calculate final height
                        let calculatedHeight = ceil(boundingBox.height)
                        let additionalHeight: CGFloat = 240 + (CGFloat(spacingCount) * 8.0) // Adjust as needed
                        
                        // Return final size
                        let finalHeight = calculatedHeight + additionalHeight
                        print("constraintSize = \(CGSize(width: collectionView.frame.size.width, height: finalHeight))")
                        return CGSize(width: collectionView.frame.size.width, height: finalHeight)
                    } else {
                        // Fixed height when "More" is not selected
                        return Globals.isSubscribe
                            ? CGSize(width: collectionView.frame.size.width, height: 230)
                            : CGSize(width: collectionView.frame.size.width, height: 280)
                    }
                } else {
                    print("NO content detail")
                    return CGSize(width: collectionView.frame.size.width, height: 200)
                }
            }
        else if ( indexPath.section == 2) {
            if let detail = contentDetail {
                if let meta = detail.content.meta {
                    if (meta.all_cast != nil) {
                        return CGSize(width: collectionView.frame.size.width, height: isPad ? 210 : 160)
                    }
                }
            }
            //            return .zero
            return CGSize(width: collectionView.frame.size.width, height: 2)
        }
        else if ( indexPath.section == 1) {
            if hasSeason() {
                if let detail = contentDetail {
                    if let groupInfo = detail.content.groupInfo,
                       let child = groupInfo.child {
                        
                        if let season = child.first(where: { $0.id == detail.content.season_id }) {
                            
                            var totalEpisodes = season.total_episode
                            if totalEpisodes > 10 {
                                totalEpisodes = 10
                            }
                            if bottomSelectedTotalEpisodes == 0 {
                                let height = CGFloat(totalEpisodes + 1) * 185
                                return CGSize(width: collectionView.frame.size.width, height: height)
                            }
                            else if totalEpisodes <= 2 || bottomSelectedTotalEpisodes == 1 || bottomSelectedTotalEpisodes <= 2{
                                totalEpisodes = bottomSelectedTotalEpisodes
                                let height = CGFloat(totalEpisodes) * 220
                                return CGSize(width: collectionView.frame.size.width, height: height)
                            }
                            else {
                                totalEpisodes = bottomSelectedTotalEpisodes
                                var height = CGFloat(totalEpisodes ) * 185
                              if  self.isAd == true
                                {
                                    
                                height = height + 155

                                    
                                }
                                return CGSize(width: collectionView.frame.size.width, height: height)
                            }
                        }
                    } else if Int(detail.content.is_group) == 1 {
                        if let seasons = detail.content.groupInfo?.child?.first?.total_episode {
                            
                            var totalEpisodes = seasons
                            if totalEpisodes > 10 {
                                totalEpisodes = 10
                            }
                            
                            let height = CGFloat(totalEpisodes + 1) * 185
                            return CGSize(width: collectionView.frame.size.width, height: height)
                        }
                    }
                }
                
                // Default size if the above conditions are not met
                return CGSize(width: collectionView.frame.size.width, height: 500)
            }
            else {
                let width = (collectionView.frame.size.width / CGFloat(itemsPerRow) ) - 8
                let height =  width * 1.5;
                let size = CGSize(width: width, height: height)
                print("sizeForItemAt  - \(size)")
                return CGSize(width: width, height: height)
            }
        }
        else {
            
            let width = (collectionView.frame.size.width / CGFloat(itemsPerRow) ) - 8
            let height =  width * 16 / 9;
            let size = CGSize(width: width, height: height)
            print("sizeForItemAt  - \(size)")
            return CGSize(width: width, height: height)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        
        if ( section == 0 ) {
            return .zero
        }
        else if section == 1{
            if hasSeason(){
                return .zero
            }
            else{
                return CGSize(width: collectionView.frame.size.width, height: (isPad ? 80 : 50))
            }
        }
        else if ( section == 2 ) {
            if let detail = contentDetail {
                if let meta = detail.content.meta {
                    if meta.all_cast?.count ?? 0 > 0 {
                        return CGSize(width: collectionView.frame.size.width, height: (isPad ? 80 : 50))
                    }else{
                        return CGSize(width: collectionView.frame.size.width, height: (isPad ? 0 : 0))
                        
                    }
                }
                
            }
            return .zero
        }
        else {
            return CGSize(width: collectionView.frame.size.width, height: (isPad ? 80 : 50))
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        
        if kind == UICollectionView.elementKindSectionHeader {
            if let sectionHeader = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "CollectionViewHeaderTitle", for: indexPath) as? CollectionViewHeaderTitle {
                
                if isPad {
                    sectionHeader.titleLable.font = UIFont(name: "GothamHTF-Medium", size: 20)
                    sectionHeader.buttonViewAll.titleLabel?.font = UIFont(name: "GothamHTF-Medium", size: 20)
                }
                sectionHeader.buttonViewAll.isHidden = true
                //                sectionHeader.backgroundColor = UIColor.orange
                switch (indexPath.section) {
                case 0:
                    sectionHeader.titleLable.text = ""
                case 2:
                    if let detail = contentDetail {
                        if let meta = detail.content.meta {
                            if meta.all_cast?.count ?? 0 > 0 {
                                sectionHeader.titleLable.text = "Starring"
                            }
                            else {
                                sectionHeader.titleLable.text = ""
                            }
                        }
                        else {
                            sectionHeader.titleLable.text = ""
                        }
                    }
                    else {
                        sectionHeader.titleLable.text = ""
                    }
                case 1:
                    if hasSeason() {
                        sectionHeader.titleLable.text = ""
                    }
                    else {
                        sectionHeader.titleLable.text = ((self.similars?.content.count ?? 0) != 0) ? "Similar" : ""
                    }
                case 3:
                    sectionHeader.titleLable.text = ((self.recommended?.content.count ?? 0) != 0) ? "Recommended" : ""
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
                cell.moreSelected = moreSelected
                cell.viewController = self
                cell.episode = self.selected_episode
                cell.isFirstTime = self.isFirstLaunch
                cell.newContentDetail = newContentDetail
                
//                if let contentDetail = contentDetail {
//                    if contentDetail.content.rental == 0 {
//                        cell.heightViewM.constant = 186.0
//                        cell.stackRental.isHidden = true
//                    }
//                    cell.setContents(content: contentDetail.content)
//                }
                
                if let contentDetail = contentDetail {
//                    if contentDetail.content.rental == 0 {
//                        // Check if content_id exists in packages_list
////                        if let activeSubscribe = Globals.activeSubscribe,
////                           activeSubscribe.packages_list.contains(where: { $0.content_id == contentDetail.content.id }) {
//                            cell.heightViewM.constant = 186.0
//                            cell.stackRental.isHidden = true
////                        }
//                    }
//                    else{
//                        if let activeSubscribe = Globals.activeSubscribe,
//                           activeSubscribe.packages_list.contains(where: { $0.content_id == contentDetail.content.id }) {
//                            cell.heightViewM.constant = 186.0
//                            cell.stackRental.isHidden = true
//                        }
//                    }
                    cell.setContents(content: contentDetail.content)
                    let streamName = contentDetail.content.title
                    let playlistURL = contentDetail.content.hls_url
                    let contentId = contentDetail.content.id
                    let stream = Stream(name: streamName , playlistURL: playlistURL ,strContentId: contentId )
                    
                    
                    let urlAsset = AVURLAsset(url: URL(string: contentDetail.content.hls_url )!)
                    let asset = Asset(stream: stream, urlAsset: urlAsset)
                    cell.asset = asset
                }

                cell.delegate = self
                return cell
            }
            else {
                return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 50, height: 250))
            }
        }
        
        if ( indexPath.section == 2) {
            if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellStarting", for: indexPath) as? CollectionCellStarting {
                
                if let contentDetail = contentDetail {
                    if let meta = contentDetail.content.meta {
                        cell.stars = meta.all_cast
                        cell.collectionView.reloadData()
                    }
                    else {
                        cell.stars = nil
                    }
                    cell.viewController = self
                }
                return cell
            }
            else {
                return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
            }
        }
        if (indexPath.section == 1 ) {
            if let detail = contentDetail {
                if hasSeason() {
                    
                    if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellShowsDetail", for: indexPath) as? CollectionCellShowsDetail {
                        cell.delegate = self
                        cell.contentId = detail.content.id
                        cell.viewController = self
                        cell.sessionDetail = detail.content.groupInfo
                        cell.contentDetail = detail.content
                        cell.selectedSessionIndex = self.selectedIndex
//                        cell.configure(with: self)//MARK: This is used for get contentid of every content on the contentdetail view controller
                        cell.downloadUrl = { path in
                            print("Download Path - ",path)
                            let pathStr = path.replacingOccurrences(of: "/ts", with: "")
                            print(pathStr)
                            //self.convertTsFileMP4(localAddress: pathStr)
                        }
                        return cell
                    }
                }
            }
        }
        
        if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRect", for: indexPath) as? CollectionCellHomeHorizontalRect {
            
            print("cell created CollectionCellHomeCategory - \(cell.frame)")
            
            var content : ModelContentRecommended?;
            if (indexPath.section == 1) {
                content = self.similars?.content[indexPath.item]
            }
            
            if ( indexPath.section == 3) {
                content = self.recommended?.content[indexPath.item]
            }
            
            if let cont = content {
                if Network.reachability?.status == .unreachable{
                    print("Hello")
                }else{
                    //                        if Globals.isSubscribe != true {
                    if ( cont.access_type == "paid" ) {
                            DispatchQueue.main.async {
                        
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
                                
                                
                                
                                
//                                cell.imageRent.isHidden = true
                                cell.imagePremiumFree.isHidden = true
                                cell.imagePremium.isHidden = false
                            }
//                        }
//                        cell.imageRent.isHidden = true
                    }
                    else {
//                        cell.imageRent.isHidden = true
                        cell.imagePremium.isHidden = true
                        cell.imagePremiumFree.isHidden = false
                        cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
                        
                    }
                    //                        }else{
                    //                            cell.imagePremiumFree.isHidden = true
                    //                            cell.imagePremium.isHidden = true
                    //                        }
                }
                if content?.is_group == "0"{
                    if let layout_thumbs = cont.layout_thumbs {
                        
                        if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                            
                            cell.downloadShowImage(imagePath: imagePath)
                        }
                        
                    }
                    else {
                        print("NO imagepath")
                    }
                }
                else{
                   if let layout_thumbs = cont.groupInfo?.global_thumb{
                       if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                           
                           cell.downloadShowImage(imagePath: imagePath)
                       }
                    }
                }
            }
            if (layout == "vertical_9x16"){
                cell.imageThumb.image = UIImage(named: "masti-placeholder1 (1)")
            }
            return cell
        }
        print("cell created CollectionCellHomeCategory default")
        return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
        
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard isSelectionEnabled else { return } // Prevent multiple selections
        isSelectionEnabled = false
        if let pipController = pipController, pipController.isPictureInPictureActive {
            pipController.stopPictureInPicture()
        }
        
        
        
        collectionView.deselectItem(at: indexPath, animated: true)
        
        if ( indexPath.section == 1 || indexPath.section == 3) {
            
            var content : ModelContentRecommended?;
            if (indexPath.section == 1) {
                if ( !hasSeason()) {
                    content = self.similars?.content[indexPath.item]
                }
            }
            
            if ( indexPath.section == 3) {
                content = self.recommended?.content[indexPath.item]
            }
            
            if let cont = content {
                print("contentSelected - \(cont)")
//                if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
//
//                    contentDetail.contentId = cont.id
//
//                    self.navigationController?.pushViewController(contentDetail, animated: true)
//                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.videoView.stopPlayer()
                    
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                        contentDetail.contentId = cont.id
                        self.navigationController?.pushViewController(contentDetail, animated: false)
                        self.isSelectionEnabled = true
                    }
                }
            }else{
                self.isSelectionEnabled = true
            }
        }else{
            self.isSelectionEnabled = true
        }
    }
    
    func synopsisExpend(expend : Bool) {
        
        self.moreSelected = expend
        self.collectionView?.performBatchUpdates({ () -> Void in
            
            self.collectionView?.reloadData()
            
        }) { (success) -> Void in
            //completion block
        }
    }
    
    func episodeSelected(episode: ModelSeasonEpisode) {
        
        if !Globals.isloggedIn && episode.access_type.lowercased() == "paid"{
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.videoView.stopPlayer()
            }
            let _ = Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
        }else if Globals.isloggedIn && episode.access_type.lowercased() == "paid" && !Globals.isSubscribe{
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.videoView.stopPlayer()
            }
            let _ = Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
        }else{
            
            
            print("screenWidth:-", UIScreen.main.bounds.size.width)
            print("screenHeight:-", UIScreen.main.bounds.size.height)
            self.selected_episode = episode
            self.contentId = episode.id
            self.isFirstLaunch = false
            if Network.reachability?.status == .unreachable {
                
                //          let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
                //          alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
                //          self.present(alert, animated: true, completion: nil)
                if !isFromDownload{
                    let storyboard = UIStoryboard(name: "Login", bundle: nil)
                    let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                    //vc.modalPresentationStyle = .fullScreen
                    vc.viewController = self
                    self.present(vc, animated: true)
                }
                return
            }
            DispatchQueue.main.async {
                self.activityIndicator.startAnimating()
                //            ProgressHUD.animate(self.status, .activityIndicator)
                
                self.videoView.stopPlayer()
                if (self.playerServer.isRunning) {
                    
                    self.playerServer.stop()
                    self.videoView.plugin.fireStop()
                }
            }
            //        isLoadingShow = true
            
            self.selected_episode = episode
            print(self.selected_episode?.episode_number ?? "")
            self.contentDetail?.content.duration = episode.duration
            self.contentDetail?.content.id = episode.id
            self.contentDetail?.content.hls_url = episode.hls_url
            self.contentDetail?.content.trailer_url = episode.trailer_url
            self.contentDetail?.content.thumbs = episode.thumbs
            self.contentDetail?.content.des = episode.des
            self.contentDetail?.content.short_desc = episode.short_desc
            self.contentDetail?.content.share_url = episode.share_url
            self.contentDetail?.content.meta?.language = episode.language
            self.contentDetail?.content.title = episode.title
            self.contentDetail?.content.season_number = episode.season_number
            self.contentDetail?.content.episode_number = episode.episode_number
            self.contentDetail?.content.season_des = episode.season_des
            self.contentDetail?.content.series_title = episode.title
            self.contentDetail?.content.season_title = episode.season_number
            self.contentDetail?.content.age_group = episode.age_group
            
            DispatchQueue.main.async {
                self.videoView.isSeekBarSet = false
                self.activityIndicator.stopAnimating()
                //            ProgressHUD.dismiss()
                
                if Globals.isSubscribe{
                    if episode.access_type == "paid"{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                    }else{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                    }
                }
                
                //            if episode.access_type == "paid"{
                //                self.isTrailer = false
                //                self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                //            }else{
                //                self.isTrailer = false
                //                self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                //            }
                
                //                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if Globals.isSubscribe{
                    if episode.access_type == "paid"{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                    }else{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "" )
                    }
                }else{
                    if episode.access_type == "paid"{
                        self.isTrailer = true
                        self.makePlayerReady(url: self.contentDetail?.content.trailer_url ?? "" )
                    }else{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail?.content.hls_url ?? "")
                    }
                }
                //                        }
                DispatchQueue.main.async {
                    //                self.collectionView.performBatchUpdates {
                    self.collectionView.reloadData()
                    
                }
                //            }
                self.showImageThumb()
            }
            
            //      DispatchQueue.global().async {
            //          HomeRequest().getContentDetail(content_id: episode) { (response, error) in
            //          if let res = response as? ModelContent {
            //
            //              self.isLoadingShow = false
            ////              self.contentDetail = res
            //              self.contentDetail?.content.id = res.content.id
            //              self.contentDetail?.content.url = res.content.url
            //              self.contentDetail?.content.thumbs = res.content.thumbs
            //
            //              DispatchQueue.main.async {
            //
            //                  self.activityIndicator.stopAnimating()
            //                  DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            //                      self.makePlayerReady(url: res.content.url)
            //                  }
            //                  self.showImageThumb()
            //              }
            //          }
            //      }
            //    }
            if self.isFrom == "DropDown" {
                self.getContentDetail()
                self.isFrom = ""
            }
            else {
                
            }
        }
    }
}

extension ContentDetailViewController: AVPictureInPictureControllerDelegate {
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print(" Perform any necessary UI updates or transitions after exiting PiP mod")
        
        // Perform any necessary UI updates or transitions after exiting PiP mode
    }
}
class PaddedLabel: UILabel {
    var textInsets = UIEdgeInsets.zero

    override func drawText(in rect: CGRect) {
        let insetRect = rect.inset(by: textInsets)
        super.drawText(in: insetRect)
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        let width = size.width + textInsets.left + textInsets.right
        let height = size.height + textInsets.top + textInsets.bottom
        return CGSize(width: width, height: height)
    }
}

// MARK: This extension is use when we hit the back button of AVPlayerController Player, so the player is nil this time
extension AVPlayerViewController {
    open override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.player?.pause()
        player = nil
        print("*** AVPlayer Video Stopped ***")
    }
}
