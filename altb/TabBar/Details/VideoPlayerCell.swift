//
//  VideoPlayerCell.swift
//  altb
//
//  Created by Raju Panwar on 27/11/22.
//

import UIKit
import AVKit
import YouboraLib
import YouboraAVPlayerAdapter
import FirebaseAnalytics

var isCarouselVideoPlaying : Bool = false

class VideoPlayerCell: UIView, AVPictureInPictureControllerDelegate {
    
    @IBOutlet weak var vwPlayer: UIView!
    @IBOutlet weak var optionsBg: UIView!
    @IBOutlet weak var playButton: UIButton!
    @IBOutlet weak var speakerButton: UIButton!
    @IBOutlet weak var fullScreenButton: UIButton!
    @IBOutlet weak var forwardButton: UIButton!
    @IBOutlet weak var backwardButton: UIButton!
    var tapGestre : UITapGestureRecognizer!
    
    @IBOutlet weak var subscribeView: UIStackView!
    @IBOutlet weak var subscribeOption: UIView!
    @IBOutlet weak var subscribeButton: UIButton!
    @IBOutlet weak var posterImageView: UIImageView? {
        didSet {
            updatePosterImage()
        }
    }
    let options = YBOptions()
    var plugin = YBPlugin(options: nil)
    var videoTop : NSLayoutConstraint!
    var videoBottom : NSLayoutConstraint!
    var playerStopped: (()-> Void)?
    var onNoTrailer: (()-> Void)?
    
    var viewController : UIViewController?
    var outputVolumeObserve: NSKeyValueObservation?
    let audioSession = AVAudioSession.sharedInstance()
    fileprivate let seekDuration = 10.0
    var isFullScreen = false
    var player: AVPlayer?
    var contentId: String?
    var cat_id: String?
    let notificationCenter = NotificationCenter.default
    var avPlayerLayer : AVPlayerLayer!
    var videoCompleted: Bool = false
    var reply : Bool = false
    var lastVolume = 0.0
    var isTrailer : Bool = false
    var spriteImageUrl : String = ""
    var contentType : String = ""
    var contentFromPrevious: ModelHomeCategoryContent?
    
    var obs: NSKeyValueObservation?
    
    
    
    var posterPath: String? {
        didSet {
            updatePosterImage()
        }
    }
    var agegroup_player_title : String = ""
    var ageRating : String = ""
    var titleStr : String = ""
    var genre : String = ""
    var ageRatings = ""
    override func layoutSubviews() {
        super.layoutSubviews()
        tapGestre = UITapGestureRecognizer(target: self, action: #selector(didTapView))
        self.subscribeOption?.addGestureRecognizer(tapGestre)
        let upArrowKeyCommand = UIKeyCommand(input: UIKeyCommand.inputUpArrow, modifierFlags: [], action: #selector(handleKeyUp(_:)))
        let downArrowKeyCommand = UIKeyCommand(input: UIKeyCommand.inputDownArrow, modifierFlags: [], action: #selector(handleKeyDown(_:)))
        
        // Add key commands to the view controller
        viewController?.addKeyCommand(upArrowKeyCommand)
        viewController?.addKeyCommand(downArrowKeyCommand)
        
        // Enable key commands
        becomeFirstResponder()
        
        if let _ = avPlayerLayer {
            avPlayerLayer.frame = self.frame
        }
        //        if let playButtonVideo = self.playButton {
        //            playButtonVideo.setImage(UIImage(named: "ic_play_1"), for: .normal)
        //        }
    }
    
    @objc func didTapView(_ sender: UITapGestureRecognizer) {
        sender.isEnabled = false
                   
        defer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
        sender.isEnabled = true
           }
        }
        let _ = Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
    }
    
    func downloadShowImage(imagePath : String) {
        self.posterPath = imagePath
    }
    private func updatePosterImage() {
        posterImageView?.setImageWithURLAlamofire(posterPath, placeholderImageName: "masti-placeholder1 (1)")
    }
    
    @objc func handleKeyUp(_ sender: UIKeyCommand) {
        // Handle key up event
        if sender.input == UIKeyCommand.inputUpArrow {
            print("Up arrow key up")
        }
    }
    
    @objc func handleKeyDown(_ sender: UIKeyCommand) {
        // Handle key down event
        if sender.input == UIKeyCommand.inputDownArrow {
            print("Down arrow key down")
        }
    }
    
    override var canBecomeFirstResponder: Bool {
        return true
    }
    
    @objc func volumeDidChange(notification: NSNotification) {
        let volumeChangeType = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
        
        if volumeChangeType == AVAudioSession.RouteChangeReason.categoryChange.rawValue {
            let volume = AVAudioSession.sharedInstance().outputVolume
            let isVolumeUp = volume > 0.5 // Adjust the threshold as needed
            
            if isVolumeUp {
                // Volume up button pressed
                print("Volume up button pressed")
            } else {
                // Volume down button pressed
                print("Volume down button pressed")
            }
        }
    }
    
    func commonInit() {
        
        print("SpriteUrl:-", self.spriteImageUrl)
        let viewFromXib = Bundle.main.loadNibNamed("VideoPlayerCell", owner: self, options: nil)![0] as! UIView
        viewFromXib.frame = self.bounds
        let scene = UIApplication.shared.connectedScenes.first
        if isPad{
            if let sd : SceneDelegate = (scene?.delegate as? SceneDelegate) {
                print("Height", (self.superview?.frame.size.height ?? 0.0) * 1.14)
                viewFromXib.frame.size.height = (self.superview?.frame.size.height ?? 0.0) * 1.19
            }
        }else{
            if let sd : SceneDelegate = (scene?.delegate as? SceneDelegate) {
                print("Height", self.superview?.frame.size.height ?? 0.0)
                viewFromXib.frame.size.height = self.superview?.frame.size.height ?? 0.0
            }
        }
        subscribeButton.layer.cornerRadius = 5.0
        subscribeOption.isHidden = true
        subscribeView.isHidden = true
        addSubview(viewFromXib)
        addPlayerToView(self.vwPlayer)
        
        let audioSession = AVAudioSession.sharedInstance()
        self.obs = audioSession.observe( \.outputVolume ) { [self] (av, change) in
            print("volume \(av.outputVolume)")
            
            if av.outputVolume == 0.0 {
                speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
                
                self.player?.volume = 0.0
            }
            else {
                
                
                speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
                player?.volume = av.outputVolume
                
            }
            
        }
    }
    
    fileprivate func addPlayerToView(_ view: UIView, player: AVPlayer? = nil, playerLayer: AVPlayerLayer? = nil) {
        if let player {
            self.player = player
//            self.addNPaw()
            self.avPlayerLayer = AVPlayerLayer(player: self.player)
            self.avPlayerLayer.frame = self.frame
            self.avPlayerLayer.backgroundColor = UIColor.black.cgColor
            self.avPlayerLayer.videoGravity = .resizeAspect
            view.layer.insertSublayer(self.avPlayerLayer, at: 0)
            self.setVolumeState(mute: self.player?.isMuted ?? true)
        }else {
            self.player = AVPlayer()
//            self.addNPaw()
            self.mutePlayer(mute: true)
            self.avPlayerLayer = AVPlayerLayer(player: self.player)
            self.avPlayerLayer.frame = self.frame
            self.avPlayerLayer.backgroundColor = UIColor.black.cgColor
            self.avPlayerLayer.videoGravity = .resizeAspect
            view.layer.insertSublayer(self.avPlayerLayer, at: 0)
        }
        
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(playerEndPlay), name: .AVPlayerItemDidPlayToEndTime, object: nil)
        
        do{
            try audioSession.setCategory(.playback, options: .defaultToSpeaker)
            try audioSession.setActive(true)
            
        }catch{
            print(error.localizedDescription)
        }
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(volumeDidChange(notification:)), name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
        //        outputVolumeObserve = audioSession.observe(\.outputVolume) { (audioSession, changes) in
        //                guard let dict = changes, let temp = dict[NSKeyValueChangeKey.newKey] as? Float, temp != 0.5 else { return }
        //                print("Hello", dict)
        //            }
    }
    
    func addNPaw() {
        let options = YBOptions()
        options.accountCode = "multitv"
        
        if Globals.isloggedIn {
            options.userEmail = Globals.loggedInUser?.email
            options.username = "\(Globals.loggedInUser?.id ?? 0)"
            
            if Globals.isSubscribe {
                options.contentResource = self.contentFromPrevious?.hls_url ?? ""
                if let accessType = self.contentFromPrevious?.access_type {
                    if accessType.lowercased() == "paid" {
                        options.contentResource = self.contentFromPrevious?.trailer_url ?? ""
                        if self.isTrailer == true {
                            options.program = "Trailer"
                        }
                        else {
                            options.program = self.contentFromPrevious?.categories ?? ""
                        }
                    } else {
                        options.contentResource = self.contentFromPrevious?.hls_url ?? ""
                        options.program = self.contentFromPrevious?.categories ?? ""
                    }
                }
                else {
                    options.contentResource = self.contentFromPrevious?.hls_url ?? ""
                    if self.isTrailer == true {
                        options.program = "Trailer"
                    }
                    else {
                        options.program = self.contentFromPrevious?.categories ?? ""
                    }
                }
                
            } else {
                if let accessType = self.contentFromPrevious?.access_type {
                    if accessType.lowercased() == "paid" {
                        options.contentResource = self.contentFromPrevious?.trailer_url ?? ""
                        if self.isTrailer == true {
                            options.program = "Trailer"
                        }
                        else {
                            options.program = self.contentFromPrevious?.categories ?? ""
                        }
                    } else {
                        options.contentResource = self.contentFromPrevious?.hls_url ?? ""
                        if self.isTrailer == true {
                            options.program = "Trailer"
                        }
                        else {
                            options.program = self.contentFromPrevious?.categories ?? ""
                        }
                        
                    }
                }
            }
            options.userType = "Registered"
        } else {
            if let accessType = self.contentFromPrevious?.access_type {
                if accessType.lowercased() == "paid" {
                    options.contentResource = self.contentFromPrevious?.trailer_url ?? ""
                    options.program = "Trailer"
                } else {
                    options.contentResource = self.contentFromPrevious?.hls_url ?? ""
                    options.program = self.contentFromPrevious?.categories ?? ""
                }
            }
            options.userType = "Unregistered User"
        }
        
        options.contentTitle = self.contentFromPrevious?.title ?? ""
        //        options.contentDuration = self.episode?.duration
        
        //        options.contentCdnNode = "Unknown"
        //        options.contentCdnType = "1"
        
        let contentDetailSeasonAndSeries = (self.contentFromPrevious?.season_title ?? "") + ": " + (self.contentFromPrevious?.series_title ?? "")
        
        if contentDetailSeasonAndSeries == ":" || contentDetailSeasonAndSeries == ": "  {
            options.contentSeason = ""
        }
        else if self.contentFromPrevious?.season_title == nil && self.contentFromPrevious?.series_title == nil {
            options.contentSeason = ""
        }
        else {
            options.contentSeason = contentDetailSeasonAndSeries
        }
        
        //        options.contentEpisodeTitle = self.episode?.title
        options.contentChannel = ""
        options.contentId = self.contentFromPrevious?.id ?? ""
        
        options.contentType = self.contentFromPrevious?.categories ?? ""
        options.contentGenre = self.contentFromPrevious?.genre?[0].genre_name ?? ""
        
        
//        if let genres = self.contentFromPrevious?.genre, !genres.isEmpty {
//            options.contentGenre = genres[0].genre_name
//        } else {
//            options.contentGenre = ""
//        }
        
        
        
        
        //        options.contentLanguage = self.contentFromPrevious?.meta?.language ?? ""
        //        options.contentSubtitles = "unknown"
        options.contentContractedResolution = "unknown"
        options.contentDrm = self.contentFromPrevious?.drm ?? ""
        options.deviceName = UIDevice.current.name
        options.deviceModel = UIDevice.current.model
        options.deviceOsName = UIDevice.current.systemVersion
        options.contentPlaybackType = "vod"
        options.contentIsLive = NSNumber(value: false)
        var deviceType = UIDevice.current.model
        if deviceType == "iPhone"{
            deviceType = "iPHONE"
        }
        if deviceType == "iPad"{
            deviceType = "iPAD"
        }
        options.appName = "MASTII"
        options.deviceType = deviceType
        options.appReleaseVersion = "\(Bundle.main.appVersionShort)"
//        GlobalsDummy.ybPlugin = YBPlugin(options: options)
//        GlobalsDummy.ybPlugin?.getInfinity().begin(withScreenName: "Home")
    }
    
         func playVideoWithFileName(_ fileName: String, ctntId: String, offline: Bool = false, replay: Bool, cat_id: String, isTrailer : Bool, spriteUrl : String, categoryAutoPlayType: String) {
             if let playBtn = self.playButton{
                 playBtn.isHidden = false
             }
                print("spriteUrl-:", self.spriteImageUrl)
        
        print("playVideoWithFileName - \(fileName)")
        let videoURL = URL(string: fileName) //URL(fileURLWithPath: fileName)
        let playerItem = AVPlayerItem(url: videoURL!)
        let urlString = fileName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        let url = URL(string: urlString!)
        print(urlString)
        
        
        if ( offline ){
            if let appConfig = Globals.appConfig, let playerSettings = appConfig.Player.first {
                let autoPlayFeature = playerSettings.auto_play_feature
                print("auto_play_feature: \(autoPlayFeature)")
                if autoPlayFeature == 1 {
                    if categoryAutoPlayType == "1" {
                        do {
                            try AVAudioSession.sharedInstance().setCategory(.playback)
                        } catch(let error) {
                            print(error.localizedDescription)
                        }
                        self.spriteImageUrl = spriteUrl
                        self.isTrailer = isTrailer
                        self.reply = replay
                        self.contentId = ctntId
                        self.cat_id = cat_id
                        commonInit()
                        
//                        let urlString = fileName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
//                        let url = URL(string: urlString!)
                        
                        let videoURL = URL(fileURLWithPath: fileName)
                        
                        
                        let playerItem = AVPlayerItem(url: videoURL)
                        
                        player?.replaceCurrentItem(with: playerItem)
                        player?.play()
                        isCarouselVideoPlaying = true
                        playButton?.setImage(UIImage(named: "ic_pause"), for: .normal)
                    }
                    else {
                        //                        let videoURL = URL(fileURLWithPath: fileName)
                        //                        let playerItem = AVPlayerItem(url: videoURL)
                        //                        player?.replaceCurrentItem(with: playerItem)
                        //                        player?.pause()
                        //                        isCarouselVideoPlaying = false
                        //                        playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
                        
                    }
                }
                else {
                    //                    let videoURL = URL(fileURLWithPath: fileName)
                    //                    let playerItem = AVPlayerItem(url: videoURL)
                    //                    player?.replaceCurrentItem(with: playerItem)
                    //                    player?.pause()
                    //                    isCarouselVideoPlaying = false
                    //                    playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
                }
            }
            else {
                
            }
        }
       
        //MARK: Added by Shiva -- for the url corrrection
        /*
       else if let urlString = fileName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: urlString) {
           if let appConfig = Globals.appConfig, let playerSettings = appConfig.Player.first {
               let autoPlayFeature = playerSettings.auto_play_feature
               print("auto_play_feature: \(autoPlayFeature)")
               if autoPlayFeature == 1 {
                   if categoryAutoPlayType == "1" {
                       do {
                           try AVAudioSession.sharedInstance().setCategory(.playback)
                       } catch(let error) {
                           print(error.localizedDescription)
                       }
                       self.spriteImageUrl = spriteUrl
                       self.isTrailer = isTrailer
                       self.reply = replay
                       self.contentId = ctntId
                       self.cat_id = cat_id
                       commonInit()
                       
                       let playerItem = AVPlayerItem(url: url)
                       player?.replaceCurrentItem(with: playerItem)
                       player?.play()
                       isCarouselVideoPlaying = true
                       playButton?.setImage(UIImage(named: "ic_pause"), for: .normal)
                       showItems()
                   }
                   else {
                       let playerItem = AVPlayerItem(url: url)
                       player?.replaceCurrentItem(with: playerItem)
                       player?.pause()
                       isCarouselVideoPlaying = false
                       playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
                       showItems()
                   }
               }
               else {
                   //                    let playerItem = AVPlayerItem(url: videoURL)
                   //                    player?.replaceCurrentItem(with: playerItem)
                   //                    player?.pause()
                   //                    isCarouselVideoPlaying = false
                   //                    playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
                   //                    showItems()
               }
           }
           //            switchSpeaker(button: self.speakerButton)
       }
         */
        
        //----------- //----------- //----------- //-----------  //-----------
        
        
        else if let videoURL = URL(string: fileName) {
           // if let appConfig = Globals.appConfig, let playerSettings = appConfig.Player.first {
//                let autoPlayFeature = playerSettings.auto_play_feature
//                print("auto_play_feature: \(autoPlayFeature)")
//                if autoPlayFeature == 1 {
                    if categoryAutoPlayType == "1" {
                        do {
                            try AVAudioSession.sharedInstance().setCategory(.playback)
                        } catch(let error) {
                            print(error.localizedDescription)
                        }
                        self.spriteImageUrl = spriteUrl
                        self.isTrailer = isTrailer
                        self.reply = replay
                        self.contentId = ctntId
                        self.cat_id = cat_id
                        commonInit()
                        
                        let playerItem = AVPlayerItem(url: videoURL)
                        player?.replaceCurrentItem(with: playerItem)
                        player?.play()
                        isCarouselVideoPlaying = true
                        playButton?.setImage(UIImage(named: "ic_pause"), for: .normal)
                        showItems()
                    }
                    else {
                        let playerItem = AVPlayerItem(url: videoURL)
                        player?.replaceCurrentItem(with: playerItem)
                        player?.pause()
                        isCarouselVideoPlaying = false
                        playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
                        showItems()
                    }
//                }
//                else {
//                    //                    let playerItem = AVPlayerItem(url: videoURL)
//                    //                    player?.replaceCurrentItem(with: playerItem)
//                    //                    player?.pause()
//                    //                    isCarouselVideoPlaying = false
//                    //                    playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
//                    //                    showItems()
//                }
            }
            //            switchSpeaker(button: self.speakerButton)
//        }
        
        
        
        
        //--------------------
        else {
            if spriteUrl != "" {
                
            }
            print("Invalid video url - \(fileName)")
            onNoTrailer!()
            
        }
        if fileName.isEmpty {
            print("fileName.isEmpty")
        }
    }
    
    @objc func playerEndPlay() {
        print("Player ends playing video")
        let time2 = CMTimeMake(value: Int64(0), timescale: 1000)
        player?.seek(to: time2)
        playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
        
        if self.reply == true
        {
            playButton.setImage(UIImage(named: "ic_replay"), for: .normal)
        }
        else if Globals.isSubscribe == false {
            DispatchQueue.main.async {
                self.optionsBg?.isHidden = true
                if let subscribeOption = self.subscribeOption {
                    let currentViewController = self.parentViewController().navigationController?.visibleViewController
                    
                    if let currentViewController = currentViewController {
                        if currentViewController is HomeViewController {
                            subscribeOption.isHidden = false
                        }
                        else if currentViewController is ContentDetailViewController {
                            subscribeOption.isHidden = true
                        }
                        else {
                            subscribeOption.isHidden = false
                        }
                    } else {
                        // Handle the case when currentViewController is nil
                        subscribeOption.isHidden = false
                        
                    }
                    
                } else {
                    print("subscribeOption is nil")
                }
                self.avPlayerLayer.isHidden = true
                Globals.cellAutoPlaying?.hidePlayVideoButton()
            }
        }
        self.player?.pause()
        playerStopped!()
        self.stopPlayer()
    }
    @objc func forAudoPlayMode() {
        playButton?.setImage(UIImage(named: "ic_pause"), for: .normal)
    }
    
    
    @IBAction func subscribeNow(button : UIButton) {
        button.isEnabled = false
                   
        defer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
        button.isEnabled = true
           }
        }
        let _ = Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
    }
    
    func stopPlayer() {
        videoCompleted = true
        //        self.player?.pause()
        self.plugin.fireStop()
        pauseVideo()
        hideItems()
    }
    
    func isPlaying() -> Bool {
        
        return player?.timeControlStatus == AVPlayer.TimeControlStatus.playing
        
        //        if (player?.rate != 0 && player?.error == nil) {
        //            return true
        //        } else {
        //            return false
        //        }
        //        player?.timeControlStatus == .playing
    }
    
    
    func showItems() {
        
        if let optionsBg = optionsBg {
            optionsBg.isHidden = false
            self.optionsBg.backgroundColor = UIColor.clear
            UIView.animate(withDuration: 0.3, delay: 0, options: UIView.AnimationOptions.transitionCrossDissolve) {
                
                self.optionsBg.backgroundColor = UIColor.clear
            } completion: { yes in
                if ( yes ) {
                    print("Hello")
                }
            }
        } else {
            // Handle the case where optionsBg is nil, if necessary.
        }
    }
    
    func hideItems() {
        
        DispatchQueue.main.async {
            UIView.animate(withDuration: 0.1, delay: 0, options: UIView.AnimationOptions.transitionCrossDissolve) {
                
                self.optionsBg?.backgroundColor = UIColor.black.withAlphaComponent(0.0)
            } completion: { yes in
                if ( yes ) {
                    self.optionsBg?.isHidden = true
                }
            }
        }
    }
    
    //    @IBAction func tapGestureDetected(gesture: UITapGestureRecognizer) {
    //
    ////        print("tapGestureDetected event - \(gesture)")
    //
    //        if ( optionsBg.isHidden ) {
    //
    //            optionsBg.isHidden = false
    //            self.optionsBg.backgroundColor = UIColor.black.withAlphaComponent(0.0)
    //            UIView.animate(withDuration: 0.3, delay: 0, options: UIView.AnimationOptions.transitionCrossDissolve) {
    //
    //                self.optionsBg.backgroundColor = UIColor.black.withAlphaComponent(0.6)
    //            } completion: { yes in
    //                if ( yes ) {
    //                }
    //            }
    //        }
    //        else {
    //
    //            UIView.animate(withDuration: 0.1, delay: 0, options: UIView.AnimationOptions.transitionCrossDissolve) {
    //
    //                self.optionsBg.backgroundColor = UIColor.black.withAlphaComponent(0.0)
    //            } completion: { yes in
    //                if ( yes ) {
    //                    self.optionsBg.isHidden = true
    //                }
    //            }
    //        }
    //    }
    
    @IBAction func forwardVideo(button : UIButton) {
        
        if let duration  = player?.currentItem?.duration  {
            
            if let player = player {
                
                let playerCurrentTime = CMTimeGetSeconds(player.currentTime())
                let newTime = playerCurrentTime + seekDuration
                
                if newTime < CMTimeGetSeconds(duration) {
                    
                    let time2 = CMTimeMake(value: Int64(newTime * 1000), timescale: 1000)
                    player.seek(to: time2)
                }
            }
        }
    }
    
    @IBAction func backwardVideo(button : UIButton) {
        
        if let player = player {
            
            let playerCurrentTime = CMTimeGetSeconds(player.currentTime())
            let newTime = playerCurrentTime - seekDuration
            
            if newTime > 0 {
                
                let time2 = CMTimeMake(value: Int64(newTime * 1000), timescale: 1000)
                player.seek(to: time2)
            }
        }
    }
    
    @IBAction func fullScreenVideo(button : UIButton) {
        
        if ( isFullScreen ) {
            
            isFullScreen = false
            self.viewController?.navigationController?.setNavigationBarHidden(false, animated: true)
            self.viewController?.tabBarController?.tabBar.isHidden = false
            AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
            leaveFullScreen()
        }
        else {
            
            //    optionsBg.isHidden = true
            isFullScreen = true
            let story = UIStoryboard(name: "Home", bundle: nil)
            if let fullPlayer = story.instantiateViewController(withIdentifier: "FullScreenPlayer") as? FullScreenPlayer {
                fullPlayer.leaveFullScreen = {[weak self] (player: AVPlayer?, playerLayer: AVPlayerLayer?) in
                    guard let self = self else {return}
                    self.isFullScreen = false
                    //self.optionsBg.isHidden = false
                    
                    
                    if player?.rate == 1.0 {
                        self.playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
                    }else{
                        self.playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
                    }
                    self.addPlayerToView(self.vwPlayer, player: player, playerLayer: playerLayer)
                }
                
                fullPlayer.player?.isMuted = ((player?.isMuted) != nil)
                fullPlayer.spriteImageUrl = self.spriteImageUrl
                fullPlayer.titleStr = self.titleStr
                fullPlayer.ageRating = self.ageRating
                fullPlayer.agegroup_player_title = self.agegroup_player_title
                fullPlayer.genreStr = self.genre
                self.viewController?.present(fullPlayer, animated: true, completion: {
                    fullPlayer.addPlayer(player: self.player!, playerLayer: self.avPlayerLayer)
                })
            }
            
            //            self.viewController?.navigationController?.setNavigationBarHidden(true, animated: true)
            //            self.viewController?.tabBarController?.tabBar.isHidden = true
            //            AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.landscape, andRotateTo: UIInterfaceOrientation.landscapeLeft)
            //            makeFullScreen()
        }
    }
    
    private func makeFullScreen() {
        
        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
            
            //            self.videoTop.constant = 0
            //            self.videoBottom.constant = -20
        }, completion: nil
        )
    }
    
    private func leaveFullScreen() {
        
        let width = UIScreen.main.bounds.width
        let height = UIScreen.main.bounds.height
        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 1, options: .curveEaseIn, animations: {
            
            let h = height - 55 - width * 9 / 16;
            
            //            self.videoTop.constant = -55
            //            self.videoBottom.constant = h
        }, completion: nil
        )
    }
    
    @IBAction func playPauseVideo(button : UIButton) {
        
        if ( player?.rate == 0) {
            Globals.cellAutoPlaying?.hidePlaybutton()

            playVideo()
        }
        else {
            pauseVideo()
        }
    }
    
    func playVideo() {
        if subscribeOption != nil && !subscribeOption.isHidden  {
            return
        }
        if let pipController = pipController{
            if !pipController.isPictureInPictureActive{
                player?.play()
                isCarouselVideoPlaying = true
                playButton?.setImage(UIImage(named: "ic_pause"), for: .normal)
            }
        }
        else{
            player?.play()
            isCarouselVideoPlaying = true
            playButton?.setImage(UIImage(named: "ic_pause"), for: .normal)
        }
        let analyticsManager = AnalyticsManager.shared
        analyticsManager.logEvent(eventId: "START_VIDEO", parameters: [
                "user-Id": "\(Globals.loggedInUser?.id ?? 0)",
                                "Device": "ios" as NSObject
                            ])
    }
    
    
    func pauseVideo() {
        
        
        isCarouselVideoPlaying = false
        
        DispatchQueue.main.async {
            if let player = self.player {
                player.pause()
            }
            self.posterImageView?.isHidden = false
            //            self.posterImageView?.alpha = 0.5
            //            self.subscribeOption.bringSubviewToFront(self.subscribeView)
            //            self.posterImageView?.makeBlurImage(targetImageView: self.posterImageView)
            self.playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
            if self.subscribeOption != nil{
                print("Dataaaaaaaaaaaa \(self.contentType)")
                //                self.subscribeOption.bringSubviewToFront(self.subscribeView)
               // self.subscribeOption.isHidden = true
               // self.subscribeView.isHidden = true
            }
        }
        
        self.sendPlayDurationUpdate()
    }
    
    
    func setState() {
        //        self.playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
        if self.subscribeOption != nil{
            self.subscribeView.isHidden = true
            self.playButton.isHidden = false
            print("Dataaaaaaaaaaaa \(self.contentType)")
            if self.contentType == "paid" {
                if Globals.isSubscribe == true {
                    DispatchQueue.main.async {
                        self.playButton.isHidden = false
                        self.subscribeView.isHidden = true
                        self.subscribeOption.isHidden = true
                        self.playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
                        self.subscribeOption.removeFromSuperview()
                    }
                }
                else {
                    DispatchQueue.main.async {
                        self.playButton.isHidden = true
                        let currentViewController = self.parentViewController().navigationController?.visibleViewController
                        
                        if let currentViewController = currentViewController {
                            if currentViewController is HomeViewController {
                                self.subscribeOption.isHidden = true
                                self.subscribeView.isHidden = true
                            }
                        } else {
                            // Handle the case when currentViewController is nil
                            self.subscribeOption.isHidden = true
                            self.subscribeView.isHidden = true
                            
                        }
                        self.subscribeView.tag = 5566
                        //                        self.subscribeOption.bringSubviewToFront(self.subscribeView)
                    }
                }
            }
            else if self.contentType == "free" {
                DispatchQueue.main.async {
                    self.playButton.isHidden = false
                    self.playButton?.setImage(UIImage(named: "ic_replay"), for: .normal)
                    //                    if self.contentFromPrevious?.categories == "Music Videos" {
                    //                        self.subscribeOption.isHidden = false
                    //                        self.subscribeView.isHidden = false
                    //                        self.subscribeOption.bringSubviewToFront(self.subscribeView)
                    //
                    //                    }
                    //                    else {
                    if self.reply == false {
                        // Check if playButton exists before hiding it
                        if self.contentFromPrevious?.categories == "Music Videos" {
                            self.subscribeOption.isHidden = true
                            self.subscribeView.isHidden = true
                            if let playButton = self.playButton {
                                self.playButton.isHidden = false
                            }
                            self.stopPlayer()
                            self.hideItems()
                        }
                        else {
                            if let playButton = self.playButton {
                                self.playButton.isHidden = true
                            }
                            
                            self.subscribeOption.isHidden = false
                            self.subscribeView.isHidden = false
                            self.subscribeOption.bringSubviewToFront(self.subscribeView)
                        }
                    }
                    else{
                        self.subscribeOption.isHidden = true
                        self.subscribeOption.removeFromSuperview()
                        //                    }
                    }
                }
            }
        }
    }
    func sendPlayDurationUpdate() {
        
        if self.isTrailer == true {
            return
        }
        
        if let player = player, let id = Globals.loggedInUser?.id {
            if let duration = player.currentItem?.duration.seconds {
                
                if duration.isNaN == false
                {
                    DispatchQueue.global().async {
                        
                        HomeRequest().addContinueWatching(userId: "\(id)", contentId: self.contentId!, td: Int(duration), pd: Int(player.currentTime().seconds), cat_id: self.cat_id ?? "", content_title: "") { (added, error) in
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "continueWatchingRefresh"), object: nil, userInfo:nil)
                            
                            print("addContinueWatching added - \(added)")
                            print("addContinueWatching error - \(error)")
                        }
                    }
                }
            }
        }
    }
    
    @IBAction func switchSpeaker(button : UIButton) {
        
        if let p = player {
            mutePlayer(mute: !p.isMuted)
            self.setVolumeState(mute: p.isMuted)
        }
    }
    
    func mutePlayer(mute: Bool) {
        player?.isMuted = mute
        self.setVolumeState(mute: mute)
    }
    
    func setVolumeState(mute: Bool) {
        if mute {
            speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
        }
        else {
            speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
        }
    }
    
    
    
    
    private func playerViewController(_ playerViewController: AVPlayerViewController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        
        print("restoreUserInterfaceForPictureInPictureStopWithCompletionHandler")
        let currentviewController = parentViewController().navigationController?.visibleViewController
        
        if currentviewController != playerViewController{
            
            currentviewController?.present(playerViewController, animated: true, completion: nil)
            
        }
    }
    
}

extension VideoPlayerCell : UIGestureRecognizerDelegate {
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive event: UIEvent) -> Bool {
        print("shouldReceive event - \(event)")
        return true
    }
}

func checkDeviceType() -> String {
    
    if UIDevice.current.userInterfaceIdiom == .pad {
        // The device is an iPad
        print(UIScreen.main.nativeBounds.height)
        print(UIScreen.main.nativeBounds.width)
        if UIScreen.main.nativeBounds.height == 2388 && UIScreen.main.nativeBounds.width == 1668 {
            return "This is an iPad Pro (11-inch)"
        } else if UIScreen.main.nativeBounds.height == 2732 && UIScreen.main.nativeBounds.width == 2048 {
            return "This is an iPad Pro (12.9-inch)"
        } else if UIScreen.main.nativeBounds.height == 2048 && UIScreen.main.nativeBounds.width == 1536 {
            return "This is an iPad mini"
        } else if UIScreen.main.nativeBounds.height == 2266 && UIScreen.main.nativeBounds.width == 1488 {
            return "This is an iPad mini"
        } else {
            return "This is an iPad, but not an iPad Pro or iPad mini"
        }
    } else {
        return "This is not an iPad."
    }
}

extension UIImageView
{
    func makeBlurImage(targetImageView:UIImageView?)
    {
        targetImageView?.alpha = 0.5
        //        let blurEffect = UIBlurEffect(style: UIBlurEffect.Style.regular)
        //        let blurEffectView = UIVisualEffectView(effect: blurEffect)
        //        blurEffectView.frame = targetImageView!.bounds
        //
        //        blurEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight] // for supporting device rotation
        //        targetImageView?.addSubview(blurEffectView)
    }
}
