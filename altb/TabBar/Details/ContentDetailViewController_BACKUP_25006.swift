//
//  ContentDetailViewController.swift
//  altb
//
//  Created by Raju Panwar on 05/10/22.
//

import Foundation
import UIKit
import GCDWebServer
import SVGKit
import AVKit
import mobileffmpeg

class ContentDetailViewController : UIViewController, AdultContentViewControllerDelegate, ParentalLockValidatorDelegate,VideoPlayerDelegate {
    func hideButton(isHide: Bool) {
       backButton.isHidden = isHide
    }
    
    func playContentValidate(validate: Bool) {
        
        if validate == true {
            self.playButton.isHidden = true
            if let userId = Globals.loggedInUser?.id {
                print("Playing video online for user ld...")
                
                HomeRequest().ifAllowed(userId: "\(userId)", contentId: self.contentDetail!.content.id) { status, error in
                    
                    DispatchQueue.main.async {
                        if ( status == true ) {
                            if !Utils.isContentAllowedToPlayInSubscription(isPaid: self.contentDetail!.content.access_type, id: self.contentDetail!.content.id) {
                                
                                return
                            }
                            else {
                                self.startVideo(url: self.selectedUrl, id: self.contentDetail!.content.id, isTrailer: self.isTrailer)
                            }
                        }
                        else if let e = error {
                            Utils.showMessagePop(message: e, type: 1)
                        }
                    }
                }
            }
        }
        else {
            self.playButton.isHidden = false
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
                    self.startVideo(url: url, id: self.contentDetail!.content.id, isTrailer: isTrailer)
                }
            }
            else {
                if let url = self.contentDetail?.content.trailer_url {
                    self.isTrailer = true
                    self.startVideo(url: url, id: self.contentDetail!.content.id, isTrailer: isTrailer)
                }
            }
        }
        else {
            self.playButton.isHidden = false
            self.view.bringSubviewToFront(self.playButton)
        }
    }
    
    
    @IBOutlet weak var videoView : VideoPlayer!
    @IBOutlet weak var imageViewThumb : UIImageView!
    @IBOutlet weak var collectionView : UICollectionView!
    @IBOutlet weak var activityIndicator : UIActivityIndicatorView!
    @IBOutlet weak var videoTop : NSLayoutConstraint!
    @IBOutlet weak var videoBottom : NSLayoutConstraint!
    
    @IBOutlet weak var backLeading: NSLayoutConstraint!
    @IBOutlet weak var backTop: NSLayoutConstraint!
    @IBOutlet weak var backButton : UIButton!
    @IBOutlet weak var playButton : UIButton!
    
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.navigationBar.isHidden = true
       // let vc = VideoPlayer()
        videoView.pipController?.delegate = self
        
        self.collectionView.contentInset = UIEdgeInsets(top: 15, left: 0, bottom: 0, right: 0)
        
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
        }
        if contentDetail != nil {
            
               if (!hasSeason()) {
                   self.getContentSimilar()
                   self.showImageThumb()
               }
               DispatchQueue.main.async {
                   self.collectionView.reloadData()
                   self.activityIndicator.stopAnimating()
                   
                   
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
        if let isBackFromFullScreen = notification.userInfo?["isFullScreenVisible"] as? Bool {
            self.isBackFromFullScreen = isBackFromFullScreen
            if !self.isBackFromFullScreen{
                AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
            }
        }
//        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "isFromFullScreen"), object: nil)

    }
    
    @IBAction func playButtonPressed(_ button : UIButton) {
        DispatchQueue.main.async {
            if self.contentDetail != nil {
                if Globals.isSubscribe{
                    if self.contentDetail?.content.access_type == "paid"{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail!.content.hls_url )
                    }else{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail!.content.hls_url )
                    }
                }else{
                    if self.contentDetail?.content.access_type == "paid"{
                        self.isTrailer = true
                        self.makePlayerReady(url: self.contentDetail!.content.trailer_url ?? "" )
                    }else{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail!.content.hls_url )
                    }
                }
            }
        }
    }
    
    
    @IBAction func backButtonPressed(_ button : UIButton) {
        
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
<<<<<<< HEAD
=======
            if self.videoView.seasionSelectorView.isHidden == false {
                self.videoView.btnHideSeasionView(self)
            }
>>>>>>> b53abc2968d05a65ba65c4890eab8ba3617f3de0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.collectionView.reloadData()
        }        
        Utils.cleanupSessionClicked()
        self.videoView.plugin.fireStop()
        if isBackFromFullScreen == true {
            self.videoView.dismissFullScreen()
            self.isBackFromFullScreen = false
        }else{
            navigationController?.navigationBar.isHidden = false
            self.dismissMe(animated: true)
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [self] in
            
//            if ( self.screenDisappeared == false) {
//            if let downloadPath = self.contentDetail?.content.download_path {
                
            self.videoView.isFullScreen = false
            self.videoView.commonInit()
            self.videoView.isFromContinueWatching = true
            self.videoView.fullScreenVideo(button: UIButton())
            self.videoView.contentInfo = content
            self.videoView.episode = episode
            self.videoView.playVideoWithFileName(url , ctntId: contentId, offline: true)
            self.videoView.setInfo(content: content, episode: episode, isLast: true)
////            }
//        }
        }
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
    
    override func viewWillAppear(_ animated: Bool) {
        screenDisappeared = false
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
        
        super.viewWillAppear(animated)
        
        print("screenWidth:-", UIScreen.main.bounds.size.width)
        print("screenHeight:-", UIScreen.main.bounds.size.height)
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.navigationBar.isHidden = false
        if !Globals.isloggedIn{
            UserDefaults.standard.set(false, forKey: "isAgeGroup18")
        }
        AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
        screenDisappeared = true
        self.videoView.stopPlayer()
        self.videoView.plugin.fireStop()
        if (self.playerServer.isRunning) {
            
            self.playerServer.stop()
        }
    }
    
//    override func viewDidDisappear(_ animated: Bool) {
//
//         let audioSession = AVAudioSession.sharedInstance()
//            audioSession.removeObserver(self, forKeyPath: "outputVolume", context: nil)
//
//    }
    
    func getContentWatchAndFavouriteDetail() {
        
        if Network.reachability?.status == .unreachable{
            loadNetworkMessageViewController()
        }
            
            HomeRequest().getContentWatchAndFavouriteDetail(content_id: self.contentId) { (response, error) in
                if let res = response as? NewContentDetailModal {
                    DispatchQueue.main.async {
                        self.activityIndicator.stopAnimating()
                    }
                    self.newContentDetail = res
                    self.videoView.videoNewContentDetail = self.newContentDetail

                    if self.cat_type == "continue_watching"{
                        if self.contentDetail != nil {
                            self.isTrailer = false
                            if let contentWatch = self.newContentDetail?.content_watched, contentWatch.count > 0, let duration = contentWatch[0].duration, duration > 0 {
                                    let time = CMTimeMake(value: Int64(duration), timescale: 1)
                                self.videoView.player?.seek(to: time)
                            }
                            DispatchQueue.main.async {
                                self.playButton.isHidden = true
                                self.videoView.isFullScreen = false
                                // self.videoView.viewController = self.viewController
                                self.videoView.commonInit()
                                self.videoView.spriteImageUrl = self.contentDetail?.content.sprite_url?.web ?? ""
                                self.videoView.isFromContinueWatching = true
                                self.videoView.fullScreenVideo(button: UIButton())
                                self.collectionView.isHidden = false
                                self.videoView.isHidden = false
                                self.backButton.isHidden = false
                            }
                        }
                    }
                    DispatchQueue.main.async {
                        self.collectionView.reloadData()
                    }
                }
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
        }
        
        DispatchQueue.global().async {
            
            HomeRequest().getContentDetail(content_id: self.contentId) { (response, error) in
            if let res = response as? ModelContent {
                self.contentDetail = res
                if !Globals.isloggedIn{
                    if self.contentDetail?.content.access_type.lowercased() == "paid"{
                        UserDefaults.standard.set(false, forKey: "isAgeGroup18")
                    }else{
                        UserDefaults.standard.set(true, forKey: "isAgeGroup18")
                    }
                }
                self.videoView.sessionDetail = res.content.groupInfo
                self.getEpisodesforSeason(id: res.content.groupInfo?.child?.first?.id ?? "")
                if  Globals.isloggedIn == true {
                    self.getContentWatchAndFavouriteDetail()
                }

                if (!self.hasSeason()) {
                    self.getContentSimilar()
                }
                DispatchQueue.main.async {
                    self.showImageThumb()
                    self.activityIndicator.stopAnimating()
                    let downloadPath = DownloadController().isContentDownloaded(content: res.content)
                    if ( !downloadPath.isEmpty ) {
                        self.contentDetail?.content.download_path = downloadPath
//                        self.playVideoOffline()
                    }
                    else {
                        if Globals.isAutoPlay == false && Globals.isloggedIn == true {
                            self.playButton.isHidden = false
                            self.view.bringSubviewToFront(self.playButton)
                        }
                        else {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                if Globals.isSubscribe{
                                    if self.contentDetail!.content.access_type == "paid"{
                                        self.isTrailer = false
                                        self.makePlayerReady(url: self.contentDetail!.content.hls_url )
                                    }else{
                                        self.isTrailer = false
                                        self.makePlayerReady(url: self.contentDetail!.content.hls_url)
                                    }
                                }else{
                                    if self.contentDetail!.content.access_type == "paid"{
                                        self.isTrailer = true
                                        self.makePlayerReady(url: self.contentDetail!.content.trailer_url ?? "" )
                                    }else{
                                        self.isTrailer = false
                                        self.makePlayerReady(url: self.contentDetail!.content.hls_url )
                                    }
                                }
                            }
                        }
                    }
                    self.collectionView.reloadData()

                }
            }
        }
        }
    }
    
    func getEpisodesforSeason(id : String) {
        
        if Network.reachability?.status == .unreachable{
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.viewController?.present(alert, animated: true, completion: nil)
            if !isFromDownload{
                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                //vc.modalPresentationStyle = .fullScreen
                vc.viewController = self
                self.viewController?.present(vc, animated: true)
            }
            return
        }

        DispatchQueue.global().async {
            HomeRequest().getEpisodesForSeason(seasonId: id, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)") { response, error in
            
                if let res = response as? ModelSeasonEpisodes {
                    if (res.content.count > 0)
                    {
                        self.selected_episode = res.content[0]
                        DispatchQueue.main.async {
                            self.collectionView.reloadData()
                        }
                    }
                }
            }
        }
    }
    
    func getContentSimilar() {
        
        if let ids = self.contentDetail?.content.category_ids?.first {
            
            if Network.reachability?.status == .unreachable
            {
                let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
                alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
                self.present(alert, animated: true, completion: nil)
                if !isFromDownload{
                    let storyboard = UIStoryboard(name: "Login", bundle: nil)
                    let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                    //vc.modalPresentationStyle = .fullScreen
                    vc.viewController = self
                    self.present(vc, animated: true)
                }
                return
            }
            
            DispatchQueue.global().async {
                HomeRequest().getContentSimilar(content_ids: [ids]) { (response, error) in
            
                    if let res = response as? ModelRecommended {
                
                        self.similars = res
                
                        DispatchQueue.main.async {
                    
                            self.collectionView.reloadData()
                        }
                    }
                    self.getContentRecommended()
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
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                //vc.modalPresentationStyle = .fullScreen
                vc.viewController = self
                self.present(vc, animated: true)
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
                    if let thumbs = contentDetail.content.groupInfo?.child?.first?.banner {
                        let thumb = thumbs.filter { res in
                            return res.platform.lowercased() == "ios" ? true : false
                        }
                        let url = thumb.first?.image_size?.first?.url
                        imageViewThumb.setImageWithURLAlamofire(url, placeholderImageName: "menuLogo")
//                        isFirstLaunch = false
                    }
                } else {
                    if let thumbs = contentDetail.content.thumbs?.first {
                        let url = thumbs.thumb.small
                        imageViewThumb.setImageWithURLAlamofire(url, placeholderImageName: "menuLogo")
                    }
                }
            }else{
                if let thumbs = contentDetail.content.thumbs?.first {
                    let url = thumbs.thumb.small
                    imageViewThumb.setImageWithURLAlamofire(url, placeholderImageName: "menuLogo")
                }
            }
        }
    }
    
    func makePlayerReady(url : String) {
        
        print("Playing video online...")
        
        DispatchQueue.main.async {
            self.playButton.isHidden = false
            self.view.bringSubviewToFront(self.playButton)
        }
        
        self.selectedUrl = url

        if (Globals.isSubscribe == true) && (Globals.isParentalLockEnabled == true) {
            
            if Int(self.contentDetail?.content.age_group ?? "0") ?? 0 == 999 && ((Globals.loggedInUser?.restriction_level == -1) || (Globals.loggedInUser?.restriction_level == 999)){
                Utils.showParentalLockValidatorPopup(delegate: self, parent: self)
            }
            else if Globals.loggedInUser?.restriction_level == -1 {
                Utils.showParentalLockValidatorPopup(delegate: self, parent: self)
            }
            else if Globals.loggedInUser?.restriction_level == 16 && Int(self.contentDetail?.content.age_group ?? "0") ?? 0 >= 16
            {
                Utils.showParentalLockValidatorPopup(delegate: self, parent: self)
            }
            else if Globals.loggedInUser?.restriction_level == 18 && Int(self.contentDetail?.content.age_group ?? "0") ?? 0 >= 18
            {
                Utils.showParentalLockValidatorPopup(delegate: self, parent: self)
            }
            else if Globals.loggedInUser?.restriction_level == 7 && Int(self.contentDetail?.content.age_group ?? "0") ?? 0 >= 7
            {
                Utils.showParentalLockValidatorPopup(delegate: self, parent: self)
            }
            else
            {
                self.playVod()
            }
        }
        else {
            self.playVod()
        }
    }
    func playVod() {
        if let userId = Globals.loggedInUser?.id {
            print("Playing video online for user ld...")

            HomeRequest().ifAllowed(userId: "\(userId)", contentId: self.contentDetail!.content.id) { status, error in
                
                DispatchQueue.main.async {
                    if ( status == true ) {
                        self.playButton.isHidden = true
                        self.isTrailer = false
                        self.startVideo(url: self.selectedUrl, id: self.contentDetail!.content.id, isTrailer: self.isTrailer)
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
                    print ("User Age : \(isAgeGroup18) \n Content age group : \(self.contentDetail!.content.age_group)")
                    
                    let age = self.contentDetail?.content.age_group
                    if (age == "18" || age == "-1" || age == "")  && isAgeGroup18 == false && (Globals.isSubscribe == false)
                    {
                        Utils.showAgeConsultPage(controller: self)
                    }
                    else {
                        DispatchQueue.main.async {
                            self.playButton.isHidden = true
                            self.isTrailer = false
                            self.startVideo(url: url, id: self.contentDetail!.content.id, isTrailer: self.isTrailer)
                        }
                    }
                }
            } else {
                if self.contentDetail?.content.access_type.lowercased() == "paid"{
                    if let url = self.contentDetail?.content.trailer_url {
                        
                        let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
                        print ("User Age : \(isAgeGroup18) \n Content age group : \(self.contentDetail!.content.age_group)")
                        
                        let age = self.contentDetail?.content.age_group
                        if (age == "18" || age == "-1" || age == "")  && isAgeGroup18 == false && (Globals.isSubscribe == false)
                        {
                            DispatchQueue.main.async {
//                                self.shareObject?.dismiss(animated: false){
                                    Utils.showAgeConsultPage(controller: self)

//                                }
                            }
                        }
                        else {
                            DispatchQueue.main.async {
                                self.playButton.isHidden = true
                                self.isTrailer = true
                                self.startVideo(url: url, id: self.contentDetail!.content.id, isTrailer: self.isTrailer)
                            }
                            
                        }
                    }
                }else{
                    if let url = self.contentDetail?.content.hls_url {
                        
                        let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
                        print ("User Age : \(isAgeGroup18) \n Content age group : \(self.contentDetail!.content.age_group)")
                        
                        let age = self.contentDetail?.content.age_group
                        if (age == "18" || age == "-1" || age == "")  && isAgeGroup18 == false && (Globals.isSubscribe == false)
                        {
                            Utils.showAgeConsultPage(controller: self)
                        }
                        else {
                            DispatchQueue.main.async {
                                self.playButton.isHidden = true
                                self.isTrailer = false
                                self.startVideo(url: url, id: self.contentDetail!.content.id, isTrailer: self.isTrailer)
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
            self.playButton.isHidden = false
            self.view.bringSubviewToFront(self.playButton)
            return
        }
        self.isTrailer = isTrailer
        DispatchQueue.main.async {
            
            if ( self.screenDisappeared == false) {
                self.playButton.isHidden = true
                self.videoView.playVideoWithFileNameNew(url, ctntId: self.contentDetail!.content.id, contentDetails: self.contentDetail!, isTrailer: self.isTrailer, spriteUrl: self.contentDetail?.content.sprite_url?.web ?? "")
                self.videoView.setInfo(content: self.contentDetail!.content, episode: self.selected_episode, isLast: self.isLastEpisode)
                Utils.appsFlyerLogging(name: "Details Page", values: Utils.appsFlyerContentLogging(content_parent_title: self.contentDetail!.content.title, content_type: self.contentDetail!.content.categories, content_id: self.contentDetail!.content.id, content_source: "", playback_state: "Start", episode_title: "", content_parent_id: "\(self.contentDetail!.content.category_ids?.first ?? "")"))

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
}

extension ContentDetailViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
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
                    return 1
            case 2:
                if (hasSeason()) {
                    return 1
                }
                return self.similars?.content.count ?? 0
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
                            plot = "Synopsis: " + contentDetail.content.des
                        }else{
                            plot = "Synopsis: " + contentDetail.content.season_des
                        }
                    }
                    
                    
                    
                    
                    let text = plot +  director + advisory + context + theme + impact + audience
                    let boundingBox = text.boundingRect(with: constraintSize, options: NSStringDrawingOptions.usesLineFragmentOrigin, attributes: [.font: UIFont(name: "GothamHTF-Medium", size: 14) as Any], context: nil)
                    constraintSize.height = ceil(boundingBox.height) + 240 + (CGFloat(spacingCount) * 8.0)

                print("constraintSize =\(constraintSize)")
                return constraintSize
                }
                else {
                    return CGSize(width: collectionView.frame.size.width, height: 340) ;
                }
            }
            else {
                print("NO content detail")
                return CGSize(width: collectionView.frame.size.width, height: 200)
            }
        }
        else if ( indexPath.section == 1) {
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
        else if ( indexPath.section == 2) {
            if hasSeason() {
                return CGSize(width: collectionView.frame.size.width, height: 500)
            }
            else {
                let width = (collectionView.frame.size.width / CGFloat(itemsPerRow) ) - 8
                let height =  width * 16 / 9;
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
        else if ( section == 1 ) {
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
                case 1:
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
                case 2:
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
                
                if let contentDetail = contentDetail {
                    cell.setContents(content: contentDetail.content)
                }
                cell.delegate = self
                return cell
            }
            else {
                return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 50, height: 250))
            }
        }
        
        if ( indexPath.section == 1) {
            if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellStarting", for: indexPath) as? CollectionCellStarting {
                
                if let contentDetail = contentDetail {
                    if let meta = contentDetail.content.meta {
                        cell.stars = meta.all_cast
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
        if (indexPath.section == 2 ) {
            if let detail = contentDetail {
                if hasSeason() {
                    
                    if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellShowsDetail", for: indexPath) as? CollectionCellShowsDetail {
                        cell.contentId = detail.content.id
                        cell.viewController = self
                        cell.sessionDetail = detail.content.groupInfo
                        cell.contentDetail = detail.content
                        cell.selectedSessionIndex = self.selectedIndex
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
                if (indexPath.section == 2) {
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
                                    let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "")!
                                    let data = try? Data(contentsOf: svg)
                                    let receivedimage: SVGKImage = SVGKImage(data: data)
                                    cell.imagePremium.image = receivedimage.uiImage
                                    cell.imagePremiumFree.isHidden = true
                                    cell.imagePremium.isHidden = false
                                }
                            }
                            else {
                                cell.imagePremium.isHidden = true
                                cell.imagePremiumFree.isHidden = false
                                cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "menuLogo")
                                
                            }
//                        }else{
//                            cell.imagePremiumFree.isHidden = true
//                            cell.imagePremium.isHidden = true
//                        }
                    }
                    if let layout_thumbs = cont.layout_thumbs {
                        
                        if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                            
                            cell.downloadShowImage(imagePath: imagePath)
                        }
                        
                    }
                    else {
                        print("NO imagepath")
                    }
                }
                if (layout == "vertical_9x16"){
                    cell.imageThumb.image = UIImage(named: "noimage")
                }
                return cell
            }
            print("cell created CollectionCellHomeCategory default")
            return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
            
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        if ( indexPath.section == 2 || indexPath.section == 3) {
            
            var content : ModelContentRecommended?;
            if (indexPath.section == 2) {
                if ( !hasSeason()) {
                    content = self.similars?.content[indexPath.item]
                }
            }
               
            if ( indexPath.section == 3) {
                content = self.recommended?.content[indexPath.item]
            }
               
            if let cont = content {
                print("contentSelected - \(cont)")
                if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                    
                    contentDetail.contentId = cont.id
                    
                    self.navigationController?.pushViewController(contentDetail, animated: true)
                }
            }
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
        
        print("screenWidth:-", UIScreen.main.bounds.size.width)
        print("screenHeight:-", UIScreen.main.bounds.size.height)
        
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
            self.videoView.stopPlayer()
            if (self.playerServer.isRunning) {
                
                self.playerServer.stop()
                self.videoView.plugin.fireStop()
            }
        }
//        isLoadingShow = true
        
        self.selected_episode = episode
        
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
            
            self.activityIndicator.stopAnimating()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if Globals.isSubscribe{
                    if episode.access_type == "paid"{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail!.content.hls_url )
                    }else{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail!.content.hls_url )
                    }
                }else{
                    if episode.access_type == "paid"{
                        self.isTrailer = true
                        self.makePlayerReady(url: self.contentDetail!.content.trailer_url ?? "" )
                    }else{
                        self.isTrailer = false
                        self.makePlayerReady(url: self.contentDetail!.content.hls_url )
                    }
                }
            }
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
//      }
    }
}

extension ContentDetailViewController: AVPictureInPictureControllerDelegate {
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print(" Perform any necessary UI updates or transitions after exiting PiP mod")
        // Perform any necessary UI updates or transitions after exiting PiP mode
    }
}
