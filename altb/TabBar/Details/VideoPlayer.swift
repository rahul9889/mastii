//
//  VideoPlayer.swift
//  altb
//
//  Created by Raju Panwar on 01/11/22.
//

import UIKit
import AVKit
//import ConvivaSDK
import GoogleInteractiveMediaAds
//import ConvivaIMASDK
import SVGKit
import YouboraLib
import YouboraAVPlayerAdapter
import Deviice

protocol VideoPlayerDelegate: AnyObject {
    func hideButton(isHide:Bool)
    func backButtonCalled(isHide:Bool)
}

class VideoPlayer: UIView, AVPictureInPictureControllerDelegate {
    weak var delegate: VideoPlayerDelegate?
    var playerEndPlayExecuted = false

    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var timerStack: UIStackView!
    @IBOutlet weak var timeSeparatorLabel: UILabel!
    @IBOutlet weak var liveTextPaddingLabel: PaddingLabel!
    @IBOutlet weak var liveUserStackView: UIStackView!
    @IBOutlet weak var liveUserCountLabel: UILabel!
    @IBOutlet weak var liveEyeImageView: UIImageView!
    @IBOutlet weak var liveLogoImageViewTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var liveLogoImageView: UIImageView!
    @IBOutlet weak var vwPlayer: UIView!
    @IBOutlet weak var subscribeView: UIStackView!
    @IBOutlet weak var skipButton: UIButton!
    @IBOutlet weak var skipStackView: UIStackView!
    @IBOutlet weak var optionsBg: UIView!
    @IBOutlet weak var playButton: UIButton!
    @IBOutlet weak var speakerButton: UIButton!
    @IBOutlet weak var fullScreenButton: UIButton!
    @IBOutlet weak var pipButton: UIButton!
    @IBOutlet weak var forwardButton: UIButton!
    @IBOutlet weak var backwardButton: UIButton!
    @IBOutlet weak var tapGestre : UITapGestureRecognizer!
    
    @IBOutlet weak var subscribeButton: UIButton!
    @IBOutlet weak var playerSettingsView: UIView!
    @IBOutlet weak var playerSettingsTopBar: UIView!
    @IBOutlet weak var playerSettingsTableView: UITableView!
    
    @IBOutlet weak var seasoinSelectorTopBar: UIView!
    @IBOutlet weak var labelPlayerTotalDuration: UILabel!
    @IBOutlet weak var labelPlayerCurrentTIme: UILabel!
    @IBOutlet weak var buttonSettings: UIButton!
    @IBOutlet weak var sliderVolume: UISlider!
    @IBOutlet weak var sliderSeekbar: UISlider!{
        didSet {
            self.sliderSeekbar.addTarget(self, action: #selector(onTapToSlide), for: .touchDragInside)
        }
    }
    @IBOutlet weak var bufferringIndicator: UIActivityIndicatorView!
    
    
    @IBOutlet weak var labelAge: UILabel!
    @IBOutlet weak var labelTitle: UILabel!
    @IBOutlet weak var labelGenre: UILabel!
    @IBOutlet weak var labelLanguage: UILabel!
    
    @IBOutlet weak var btnSeasonSelector: UIButton!
    @IBOutlet weak var middlePlayerOption: UIStackView!
    @IBOutlet weak var bottomPlayerOptions: UIStackView!
    @IBOutlet weak var lowerBottonPlayerOptions: UIStackView!
    
    @IBOutlet weak var contentDetailStatck: UIStackView!
    
    @IBOutlet weak var contentTop: NSLayoutConstraint!
    
    @IBOutlet weak var speakerButtonSmall: UIButton!
    @IBOutlet weak var ageStack: UIStackView!
    @IBOutlet weak var contentLeading: NSLayoutConstraint!
    
    @IBOutlet weak var seasionSelectorView: UIView!
    
    @IBOutlet weak var seasionTitle: UILabel!
    @IBOutlet weak var seasionTopBarView: UIView!
    
    @IBOutlet weak var subscribeOptionView: UIView!
    @IBOutlet weak var seasionCollectionView: UICollectionView!
    
    @IBOutlet weak var btn_SelectVideoQuality: UIButton!
    
    @IBOutlet weak var btn_SelectVideoSpeed: UIButton!
    
    @IBOutlet weak var btnSelectAudio: UIButton!
    
    @IBOutlet weak var ageLanguageStackLeading: NSLayoutConstraint!
    
    @IBOutlet weak var imgThumnail: UIImageView!
    
    var isPlayerPause = false
    var isFirstTime = false
    var nextSkipSeconds: TimeInterval = 0.0
    var videoTop : NSLayoutConstraint!
    var videoBottom : NSLayoutConstraint!
    var isFrom: String = ""
    var viewController : UIViewController?
    var isNextButtonPressed = false
    var pipPossibleObservation: NSKeyValueObservation?
    
  //  var pictureInPictureProxy: IMAPictureInPictureProxy?
    var outputVolumeObserve: NSKeyValueObservation?
    // IMA SDK handles.
//    var contentPlayhead: IMAAVPlayerContentPlayhead?
//    var adsLoader: IMAAdsLoader!
//    var adsManager: IMAAdsManager?
//    var companionSlot: IMACompanionAdSlot?
    @IBOutlet weak var companionView: UIView!
    var videoUrl: URL?
    var selectedVideoData: [IndexPath] = []
    var selectedSpeedData: [IndexPath] = []
    var selectedAudioData: [IndexPath] = []
    
    
//    let options = YBOptions()
//    var plugin = YBPlugin(options: nil)
    
    // Tracking for play/pause.
    var isAdPlayback = false
    
    var isSeekBarSet = false
    fileprivate let seekDuration = 10.0
    var isFullScreen = false
    var isFromContinueWatching = false
    
    var isLastEpisode: Bool = false
    var player: AVPlayer?
    var contentId: String?
    var contentInfo: ModelContentDetail?
    var episode: ModelSeasonEpisode?
    var avPlayerLayer : AVPlayerLayer!
    var optionsTimer : Timer?
    var videoNewContentDetail : NewContentDetailModal?
    var sessionDetail : ModelSessionInfo?
    var episodeFilters = Array<ModelEpisode>()
    var seasonEpisodes = Array<ModelSeasonEpisode>()
    var seasonEpisodesFiltered = Array<ModelSeasonEpisode>()
    
    var newSeasonEpisodes = Array<ModelSeasonEpisode>()
    var newSeasonEpisodesFiltered = Array<ModelSeasonEpisode>()
    
    let codeSegmented = CustomSegmentedControl()
    var contentDetail : ModelContent?
    
    var firstEpisodeLoaded = false
    var isLoading = false
    var OffSetCount = 0
    var MaxCount = 50
    var selectedSessionIndex = 0
    let playbacklSpeed = ["0.75x", "1x", "1.25x","1.50x","2.0x","2.5x"]
    var tapCount = 0
    var isTrailer : Bool = false
    var spriteImageUrl : String = ""
    private var thumanilImage : UIImage? = nil
    
    let notificationCenter = NotificationCenter.default
    var backgroundUpdateTask = UIBackgroundTaskIdentifier(rawValue: 0)
    
    var adTimer: Timer?
    
    let playerSettingOptions = try! PropertyListDecoder().decode(PlayerSettingOption.self, from: Data(contentsOf: Bundle.main.url(forResource: "PlayerSettings", withExtension: ".plist")!)) as PlayerSettingOption
    
    var selectedSetting = 0
    var blacklistPlayerControlsForLiveStreaming: [UIView] = []
    var playerControlsExceptBack: [UIView] = []
    var homeData : ModelHomeData?
    var itemSize = Dictionary<Int, CGSize>()
    var lastVolume = 0.0
    var playlistItems = [ModelSeasonEpisode]()
    let options = YBOptions()
    var plugin = YBPlugin(options: nil)
    /// Did player got ready or not.
    var hasPlayerReady = false {
        didSet {
            if hasPlayerReady {
                if let seasonId = self.contentInfo?.season_id {
                    if !didPlaylistReceived {
                        self.getEpisodesWithSeasonId(seasonId)
                    }
                }
            }
        }
    }
    
    var didPlaylistReceived = false
    var pipController: AVPictureInPictureController?
    var obs: NSKeyValueObservation?
    private var lastSeekTime: TimeInterval = 0
    private let seekCooldown: TimeInterval = 0.5
    
    //  var playerSettingSavedOption = PlayerSettingSavedOption()
    
    @IBOutlet weak var seasionHeight: NSLayoutConstraint!
    
    override func layoutSubviews() {
        super.layoutSubviews()
        let upArrowKeyCommand = UIKeyCommand(input: UIKeyCommand.inputUpArrow, modifierFlags: [], action: #selector(handleKeyUp(_:)))
        let downArrowKeyCommand = UIKeyCommand(input: UIKeyCommand.inputDownArrow, modifierFlags: [], action: #selector(handleKeyDown(_:)))
        
        // Add key commands to the view controller
        viewController?.addKeyCommand(upArrowKeyCommand)
        viewController?.addKeyCommand(downArrowKeyCommand)
        
        // Enable key commands
        becomeFirstResponder()
        
        if let layer = avPlayerLayer {
            layer.frame = self.bounds
        }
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
    
    func commonInit() {
        if player == nil {
            let viewFromXib = Bundle.main.loadNibNamed("VideoPlayer", owner: self, options: nil)![0] as! UIView
            viewFromXib.frame = self.bounds
            addSubview(viewFromXib)
            self.layoutIfNeeded()
            addPlayerToView(self.vwPlayer)
            
            playerControlsExceptBack = [
                playButton,
                sliderSeekbar,
                buttonSettings,
                forwardButton,
                backwardButton,
                pipButton,
                sliderVolume,
                skipButton,
                fullScreenButton,
                speakerButton,
                labelPlayerTotalDuration,
                labelPlayerCurrentTIme,
                buttonSettings,
                labelAge,
                labelTitle,
                labelGenre,
                labelLanguage
            ]
            labelAge.layer.borderColor = UIColor.white.cgColor // Set the border color
            labelAge.layer.borderWidth = 0.5 // Set the border width
            labelAge.layer.cornerRadius = 5.0 // Set the corner radius
            labelAge.layer.masksToBounds = true
            DispatchQueue.main.async {
                let options = CustomSegmentedControl(frame: self.playerSettingsTopBar.bounds, buttonTitle: ["VIDEO", "AUDIO", "TEXT"])
                options.delegate = self
                self.playerSettingsTopBar.addSubview(options)
                
                let nib = UINib(nibName: "PlayerSettingsCell", bundle: nil)
                self.playerSettingsTableView.register(nib, forCellReuseIdentifier: "PlayerSettingsCell")
                self.playerSettingsTableView.delegate = self
                self.playerSettingsTableView.dataSource = self
                
                
                
                let bannerNib = UINib(nibName: "SeasionSelectorCell", bundle: nil)
                self.seasionCollectionView.register(bannerNib, forCellWithReuseIdentifier: "SeasionSelectorCell")
                self.seasionCollectionView.delegate = self
                self.seasionCollectionView.dataSource = self
                self.seasionCollectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
                
                
                //                [
                //                    self.sliderSeekbar,
                //                    self.sliderVolume,
                //                    self.buttonSettings,
                //                    self.speakerButton
                //
                //                ].forEach { view in
                //                    view?.alpha = 0
                //                }
                if self.isFullScreen{
                    self.buttonSettings.isHidden = false
                    self.sliderSeekbar.isHidden = false
                    self.lowerBottonPlayerOptions.isHidden = false
                }else{
                    self.buttonSettings.isHidden = true
                    self.sliderSeekbar.isHidden = true
                    self.lowerBottonPlayerOptions.isHidden = true
                    
                }
                if self.isFrom == "continue_watching" {
                    self.nextButton.isHidden = true
                    self.sliderVolume.isHidden = false
                    self.btnSeasonSelector.isHidden = true
                }
                else{
                    self.btnSeasonSelector.isHidden = true
                }
                
                self.blacklistPlayerControlsForLiveStreaming = [
                    self.sliderSeekbar,
                    self.forwardButton,
                    self.backwardButton
                ]
                
                if (self.contentInfo?.is_live ?? .zero) == 1 {
                    self.blacklistPlayerControlsForLiveStreaming.forEach { control in
                        control.alpha = 0
                    }
                    self.liveLogoImageView.isHidden = false
                    if Globals.appConfig?.Player.first?.player_live_img?.isAllow == 1,
                       let imageURLString = Globals.appConfig?.Player.first?.player_live_img?.url {
                        let imageURL = URL(string: imageURLString)
                        self.liveLogoImageView.setImageWithURLAlamofire(imageURL, placeholderImageName: "masti-placeholder1 (1)")
                        self.adjustLiveLogoPosition()
                        self.setUpLiveCount()
                    }
                } else {
                    self.liveLogoImageView?.isHidden = true
                    self.liveUserStackView?.isHidden = true
                }
                
            }
        }
        self.listenVolumeButton()
        hasPlayerReady = false
        delegate?.hideButton(isHide: true)
        NotificationCenter.default.addObserver(self, selector: #selector(volumeButtonPressed), name: NSNotification.Name(rawValue: "AVSystemController_SystemVolumeDidChangeNotification"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(pauseVideoPlayer(_:)), name: NSNotification.Name(rawValue: "pauseVideoPlayerNotification"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(resumePlayerState(_:)), name: NSNotification.Name(rawValue: "savePlayerState"), object: nil)
        
        
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playback)
            try audioSession.overrideOutputAudioPort(.none)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            
            //                try audioSession.setCategory(.ambient, options: .defaultToSpeaker)
            //                try audioSession.setActive(true)
            //                audioSession.addObserver(self, forKeyPath: "outputVolume", options: [.new], context: nil)
        } catch {
            // Handle the error
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(volumeDidChange(notification:)), name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(volumeChangeNotificationReceived(_:)), name: NSNotification.Name(rawValue: "setPlayerAudioValue"), object: nil)
        
        sliderVolume.setThumbImage(UIImage(named: "slider_thumb"), for: .normal)
        
        let audioSession2 = AVAudioSession.sharedInstance()
        self.obs = audioSession2.observe( \.outputVolume ) { [self] (av, change) in
            print("volume \(av.outputVolume)")
            
            self.player?.isMuted = false
            
            self.player?.volume = av.outputVolume
            
            if self.player?.volume == 0.0 {
                
                speakerButtonSmall.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
                
            }
            else
            {
                
                speakerButtonSmall.setImage(UIImage(named: "ic_speaker"), for: .normal)
                
            }
            
        }
    }
    
    @objc func volumeChangeNotificationReceived(_ notification: NSNotification) {
        if let audioValue = notification.userInfo?["playerAudioValue"] as? Float {
            self.sliderVolume.value = audioValue
            if audioValue <= 0.0 {
                speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
            }  else {
                speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
                
            }
        }
    }
    
    func listenVolumeButton(){
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            //               try audioSession.setActive(true, options: [])
            
            self.sliderVolume.value = audioSession.outputVolume
            
        } catch {
            print("Error")
        }
    }
    
    @IBAction func nextButtonPressed(_ sender: Any) {
        if self.subscribeView.isHidden == false {
            return
        }
        guard !isNextButtonPressed else {
            return
        }
        
        // Set the flag to true to prevent multiple presses
        isNextButtonPressed = true
        
        self.playNextEpisode()
    }
    
    @IBAction func subscribeButtonPressed(_ sender: Any) {
       
        dismissFullScreen()
        delegate?.backButtonCalled(isHide: false)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.50) {
            Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
        }
       
    }
    
    
    
    @objc func volumeButtonPressed() {
        // Perform actions when volume button is pressed
        self.player?.isMuted = false
    }
    func hasSeason() -> Bool {
        if let detail = self.contentInfo {
            if (detail.groupInfo?.child?.count ?? 0 > 0) {
                if isFullScreen{
                    if detail.is_group == "1"{
                        if self.isFrom == "continue_watching" {
                            self.nextButton.isHidden = true
                            self.sliderVolume.isHidden = false
                            self.btnSeasonSelector.isHidden = true
                        }
                        else{
                            if self.isTrailer {
                                btnSeasonSelector.isHidden = true
                            }
                            else{
                                btnSeasonSelector.isHidden = false
                                DispatchQueue.main.async {
                                    guard let nextButton = self.nextButton else {
                                        print("nextButton is nil")
                                        return
                                    }
                                    nextButton.isHidden = false
                                }
                            }
                        }
                    }else{
                        btnSeasonSelector.isHidden = true
                    }
                    buttonSettings.isHidden = false
                }else{
                    btnSeasonSelector.isHidden = true
                    buttonSettings.isHidden = true
                }
                return true
                //                if let seasons = detail.content.groupInfo?.child {
                //
                //                    if !seasons.isEmpty {
                //                        return true
                //                    }
                //                }
            }else{
                if self.isFullScreen{
                    self.sliderSeekbar.isHidden = false
                    self.sliderVolume.isHidden = false
                    
                }
                btnSeasonSelector.isHidden = true
                return true
                
            }
        }
        return true
    }
    
    private func adjustLiveLogoPosition() {
        guard contentInfo?.is_live ?? .zero == 1,
              let appDelegate = (UIApplication.shared.delegate as? AppDelegate) else {
            return
        }
        if appDelegate.orientationLock == .portrait {
            liveLogoImageViewTopConstraint.constant = 72
        } else {
            liveLogoImageViewTopConstraint.constant = 46
        }
    }
    @IBAction func btnHideSeasionView(_ sender: Any) {
        hideSeasonSelectionView()
    }
    private func hideSeasonSelectionView() {
        self.seasionSelectorView.isHidden = true
        playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
        self.tapGestre.isEnabled = true
        bottomPlayerOptions.isHidden = false
        lowerBottonPlayerOptions.isHidden = false
        // liveUserStackView.isHidden = false
        middlePlayerOption.isHidden = false
        self.player!.play()
    }
    
    @IBAction func btnHideSettingView(_ sender: Any) {
        self.playerSettingsView.isHidden = true
        playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
        bottomPlayerOptions.isHidden = false
        lowerBottonPlayerOptions.isHidden = false
        middlePlayerOption.isHidden = false
        self.tapGestre.isEnabled = true
        if player != nil && self.subscribeView.isHidden == true {
            let videoSpeedValue = Globals.selectedVideoSpeed?.1 ?? "1.00"
            let videoQualityValue = Globals.selectedVideoQuality?.1 ?? "1500000"
            if let bitrateValue = Double(videoQualityValue) {
                if let currentItem = self.player?.currentItem {
                    currentItem.preferredPeakBitRate = bitrateValue
                    let currentTime = self.player?.currentTime()
                    player?.seek(to: currentTime!)
                    }
                }
         
            // Set the player's playback speed and adjust buffering rate
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.player?.play()
               // let limitedSpeed = min(speed ?? 1.00, 2.0)
                self.player?.playImmediately(atRate: Float(videoSpeedValue) ?? 1.0)
                self.player?.automaticallyWaitsToMinimizeStalling = false
            }
        }
    }
    
    
    
    
//    func addNPaw() {
//        let options = YBOptions()
//        options.accountCode = "multitv"
//
//        if Globals.isloggedIn {
//            options.userEmail = Globals.loggedInUser?.email
//            options.username = "\(Globals.loggedInUser?.id ?? 0)"
//
//            if Globals.isSubscribe {
//                options.contentResource = self.contentDetail?.content.hls_url ?? self.contentInfo?.hls_url
//                if let accessType = self.contentDetail?.content.access_type {
//                    if accessType.lowercased() == "paid" {
//                        options.contentResource = self.contentDetail?.content.trailer_url ?? self.contentInfo?.trailer_url
//                        if self.isTrailer == true {
//                            options.program = "Trailer"
//                        }
//                        else {
//                            options.program = self.contentDetail?.content.categories ?? self.contentInfo?.categories
//                        }
//                    } else {
//                        options.contentResource = self.contentDetail?.content.hls_url ?? self.contentInfo?.hls_url
//                        options.program = self.contentDetail?.content.categories ?? self.contentInfo?.categories
//                    }
//                }
//                else {
//                    options.contentResource = self.contentDetail?.content.hls_url ?? self.contentInfo?.hls_url
//                    if self.isTrailer == true {
//                        options.program = "Trailer"
//                    }
//                    else {
//                        options.program = self.contentDetail?.content.categories ?? self.contentInfo?.categories
//                    }
//                }
//
//            } else {
//                if let accessType = self.contentDetail?.content.access_type {
//                    if accessType.lowercased() == "paid" {
//                        options.contentResource = self.contentDetail?.content.trailer_url ?? self.contentInfo?.trailer_url
//                        if self.isTrailer == true {
//                            options.program = "Trailer"
//                        }
//                        else {
//                            options.program = self.contentDetail?.content.categories ?? self.contentInfo?.categories
//                        }
//                    } else {
//                        options.contentResource = self.contentDetail?.content.hls_url ?? self.contentInfo?.hls_url
//                        if self.isTrailer == true {
//                            options.program = "Trailer"
//                        }
//                        else {
//                            options.program = self.contentDetail?.content.categories ?? self.contentInfo?.categories
//                        }
//
//                    }
//                }
//            }
//            options.userType = "Registered"
//        } else {
//            if let accessType = self.contentDetail?.content.access_type {
//                if accessType.lowercased() == "paid" {
//                    options.contentResource = self.contentDetail?.content.trailer_url ?? self.contentInfo?.trailer_url
//                    options.program = "Trailer"
//                } else {
//                    options.contentResource = self.contentDetail?.content.hls_url ?? self.contentInfo?.hls_url
//                    options.program = self.contentDetail?.content.categories ?? self.contentInfo?.categories
//                }
//            }
//            options.userType = "Unregistered User"
//        }
//
//        options.contentTitle = self.contentDetail?.content.title ?? self.contentInfo?.title
//        //        options.contentDuration = self.episode?.duration
//
//        //        options.contentCdnNode = "Unknown"
//        //        options.contentCdnType = "1"
//
//        let contentInfoSeasonAndSeries = (self.contentInfo?.season_title ?? "") + ": " + (self.contentInfo?.series_title ?? "")
//        let contentDetailSeasonAndSeries = (self.contentDetail?.content.season_title ?? "") + ": " + (self.contentDetail?.content.series_title ?? "")
//
//        if contentDetailSeasonAndSeries == ":" && contentInfoSeasonAndSeries == ":" || contentDetailSeasonAndSeries == ": " && contentInfoSeasonAndSeries == ": "  {
//            options.contentSeason = ""
//        }
//        else if self.contentDetail?.content.season_title == nil && self.contentDetail?.content.series_title == nil {
//            options.contentSeason = (self.contentInfo?.season_title ?? "") + ": " + (self.contentInfo?.series_title ?? "")
//        }
//        else {
//            options.contentSeason = contentDetailSeasonAndSeries
//        }
//
//        //        options.contentEpisodeTitle = self.episode?.title
//        options.contentChannel = ""
//        options.contentId = self.contentDetail?.content.id ?? self.contentInfo?.id
//
//        options.contentType = self.contentDetail?.content.categories ?? self.contentInfo?.categories
//        options.contentGenre = self.contentDetail?.content.meta?.genre ?? self.contentInfo?.meta?.genre
//        options.contentLanguage = self.contentDetail?.content.meta?.language ?? self.contentInfo?.meta?.language
//        //        options.contentSubtitles = "unknown"
//        options.contentContractedResolution = "unknown"
//        options.contentDrm = self.contentDetail?.content.meta?.drm ?? self.contentInfo?.meta?.drm
//        options.deviceName = UIDevice.current.name
//        //        options.deviceOsName = UIDevice.current.systemVersion
//        options.contentPlaybackType = "vod"
//        options.contentIsLive = NSNumber(value: false)
//
//
//
//        var deviceType = UIDevice.current.model
//        if deviceType == "iPhone"{
//            deviceType = "iPHONE"
//        }
//        if deviceType == "iPad"{
//            deviceType = "iPAD"
//        }
//        options.deviceModel = Deviice.current.model
//        options.deviceType = deviceType
//        options.deviceOsName = UIDevice.current.systemVersion
//        options.appName = "MASTII"
//        options.appReleaseVersion = "\(Bundle.main.appVersionShort)"
//        options.contentPlaybackType = "vod"
//        options.contentIsLive = NSNumber(value: false)
//        GlobalsDummy.ybPlugin = YBPlugin(options: options)
//        GlobalsDummy.ybPlugin?.adapter = YBAVPlayerAdapterSwiftTranformer.transform(from: YBAVPlayerAdapter(player: self.player!))
//
//
//    }
    
    
    func mutePlayerInitially(){
        
        self.player?.isMuted = true
        speakerButtonSmall.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
    }
    
    fileprivate func addPlayerToView(_ view: UIView) {
        player = AVPlayer()
        if self.contentInfo != nil || self.contentDetail != nil {
            //            self.addNPaw()
        }
        //self.mutePlayerInitially()
        avPlayerLayer = AVPlayerLayer(player: player)
        avPlayerLayer.frame = self.bounds
        avPlayerLayer.videoGravity = .resizeAspect
        view.layer.insertSublayer(avPlayerLayer, at: 0)
        let audioSession = AVAudioSession.sharedInstance()
        do{
            
            try audioSession.setCategory(.playback)
            try audioSession.overrideOutputAudioPort(.none)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            
        }
        catch{
            print(error.localizedDescription)
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(volumeDidChange(notification:)), name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
        //        outputVolumeObserve = audioSession.observe(\.outputVolume) { (audioSession, changes) in
        //                guard let dict = changes, let temp = dict[NSKeyValueChangeKey.newKey] as? Float, temp != 0.5 else { return }
        //                print("Hello", dict)
        //            }
        
        
        //        if AVPictureInPictureController.isPictureInPictureSupported() {
        //
        //            pipController = AVPictureInPictureController(playerLayer: avPlayerLayer)
        //
        //            pipController?.delegate = self
        //
        //            // Set ourselves up for PiP.
        //           // pictureInPictureProxy = IMAPictureInPictureProxy(avPictureInPictureControllerDelegate: self)
        ////            if pipController != nil {
        ////                pipController!.delegate = pictureInPictureProxy
        ////            }
        //
        //            if #available(iOS 14.2, *) {
        //                pipController?.canStartPictureInPictureAutomaticallyFromInline = true
        //            }
        //
        //            pipPossibleObservation = pipController?.observe(\AVPictureInPictureController.isPictureInPicturePossible,
        //                                                             options: [.initial, .new]) { [weak self] _, change in
        //
        //
        //                print("changeoldValue:-", change.oldValue)
        //                print("change:-", change)
        //
        //            }
        //
        //
        //
        //        }
        //        else {
        //            print("NO isPictureInPictureSupported")
        //        }
        //
        //    }
        
        
        
        
        if AVPictureInPictureController.isPictureInPictureSupported() {
            print("Initializing PiP Controller...")
            
            if let playerLayer = avPlayerLayer {
                pipController = AVPictureInPictureController(playerLayer: playerLayer)
                pipController?.delegate = self
                print("PiP Controller initialized.")
                
                if #available(iOS 14.2, *) {
                    pipController?.canStartPictureInPictureAutomaticallyFromInline = true
                }
                
                pipPossibleObservation = pipController?.observe(\AVPictureInPictureController.isPictureInPicturePossible,
                                                                 options: [.initial, .new]) { [weak self] _, change in
                    print("PiP possibility changed: \(String(describing: change.newValue))")
                }
            } else {
                print("Error: avPlayerLayer is nil.")
            }
        } else {
            print("PiP is not supported on this device.")
        }
    }
        
        
    // MARK: IMA SDK methods
    
    // Initialize ad display container.
//    func createAdDisplayContainer() -> IMAAdDisplayContainer {
//        // Create our AdDisplayContainer. Initialize it with our videoView as the container. This
//        // will result in ads being displayed over our content video.
//        if companionView != nil {
//            return IMAAdDisplayContainer(
//                adContainer: vwPlayer, viewController: viewController, companionSlots: [companionSlot!])
//        } else {
//            return IMAAdDisplayContainer(
//                adContainer: vwPlayer, viewController: viewController, companionSlots: nil)
//        }
//    }
    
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
    
    
    // Register companion slots.
//    func setUpCompanions() {
//        companionSlot = IMACompanionAdSlot(
//            view: companionView,
//            width: Int(companionView.frame.size.width),
//            height: Int(companionView.frame.size.height))
//    }
    
    // Initialize AdsLoader.
//    func setUpAdsLoader() {
//        if adsLoader != nil {
//            adsLoader = nil
//        }
//        let settings = IMASettings()
//        settings.language = "en"
//        settings.enableBackgroundPlayback = true
//        adsLoader = IMAAdsLoader(settings: settings)
//    }
    
    
    // Initialize AdsLoader.
//    func setUpIMA() {
//        if adsManager != nil {
//            adsManager!.destroy()
//        }
//        adsLoader.contentComplete()
//        adsLoader.delegate = self
//        if companionView != nil {
//            setUpCompanions()
//        }
//    }
    
    // Request ads for provided tag.
//    func requestAdsWithTag(_ adTagUrl: String!) {
//        guard let contentPlayer = self.player else { return }
//        guard let pictureInPictureProxy = self.pictureInPictureProxy else { return }
//        print("Requesting ads")
//
//        // Create an ad request with our ad tag, display container, and optional user context.
//        let request = IMAAdsRequest(
//            adTagUrl: adTagUrl,
//            adDisplayContainer: createAdDisplayContainer(),
//            avPlayerVideoDisplay: IMAAVPlayerVideoDisplay(avPlayer: contentPlayer),
//            pictureInPictureProxy: pictureInPictureProxy,
//            userContext: nil)
//
//        setUpAdsLoader()
//        setUpIMA()
//        adsLoader.requestAds(with: request)
//
//        var info = [String: Any]()
//
//        info[CIS_SSDK_METADATA_AD_TAG_URL] = adTagUrl;
//
//        info[CIS_SSDK_AD_BREAK_AD_PLAYER] = AdPlayer.ADPLAYER_CONTENT.rawValue;
//
//        let proxy = CISIMAProxy.createIMAProxy(adsLoader as IMAAdsLoader);
//        if Globals.convivaAdAnalytics != nil {
//            //Globals.convivaAdAnalytics?.setAdListener(proxy, andInfo:info);
//        }
//    }
    
    // Notify IMA SDK when content is done for post-rolls.
    @objc func contentDidFinishPlaying(_ notification: Notification) {
        // Make sure we don't call contentComplete as a result of an ad completing.
        
        
        if (notification.object as? AVPlayerItem) == self.player!.currentItem {
            //adsLoader.contentComplete()
            middlePlayerOption.isHidden = false
            bottomPlayerOptions.isHidden = false
            lowerBottonPlayerOptions.isHidden = false
        }
    }
    
    func setInfo(content: ModelContentDetail, episode: ModelSeasonEpisode?, isLast: Bool) {
        self.isLastEpisode = isLast
        //        if isLast{
        //            self.nextButton.isHidden = true
        //        }
        self.contentInfo = content
        self.episode = episode
        if content.agegroup_description == ""{
            if content.age_group == "999"
            {
                self.labelAge.text = "U"
            }
            else if content.age_group == "-1"
            {
                self.labelAge.text = "A"
            }
            else if content.age_group == "16"
            {
                self.labelAge.text = "U/A 16+"
            }
            else if content.age_group == "18"
            {
                self.labelAge.text = "U/A 18+"
            }
            else
            {
                self.labelAge.text = " U/A \(content.age_group)"
            }
        }else{
            self.labelAge.text = " " + "\(content.agegroup_player_title)" + " "
        }
        if let meta = content.meta {
            self.labelLanguage.text = "\(meta.language)"
            
            if meta.genre.isEmpty {
                self.labelGenre.text = "\(self.labelLanguage.text ?? "")"
            }else{
                
                self.labelGenre.text = "\(meta.genre),\(self.labelLanguage.text ?? "")"
            }
        }
        else {
            self.labelLanguage.text = ""
            self.labelGenre.text = ""
        }
        
        if content.is_group == "1" {
            if !isFirstTime {
                if !Globals.isSubscribe{
                    if content.access_type.lowercased() == "paid"{
                        self.labelTitle.text = "\(content.season_title)"
                    }else if content.access_type.lowercased() == "free"{
                        self.subscribeView.isHidden = true
                        self.labelTitle.text = "\(content.episode_number): \(content.title)"
                    }
                }else{
                    self.labelTitle.text = "\(content.episode_number): \(content.title)"
                    self.isFirstTime = true
                }
            }else{
                self.labelTitle.text = "\(content.episode_number): \(content.title)"
            }
        }else{
            self.labelTitle.text = content.title
        }
        
        
        if Globals.isloggedIn == false{
            
            if content.access_type == "paid"{
                
                self.labelTitle.text = "\(content.series_title)" + " " + "\(content.season_title)"
                
            }
            else{
                if content.categories == "Music Videos" {
                    self.labelTitle.text = "\(content.title)"
                }
                else{
                    self.labelTitle.text = "\(content.episode_number): \(content.title)"
                }
                
                
            }
            
            
        }
        else if (Globals.isloggedIn == true){
            
            if content.access_type == "free"{
                self.subscribeView.isHidden = true
                //                self.labelTitle.text = "\(content.episode_number): \(content.title)"
                //                self.labelTitle.text = "\(content.title)"
                
            }
            
            if Globals.isSubscribe == true{
                
                //                self.labelTitle.text = "\(content.episode_number): \(content.title)"
                //                self.labelTitle.text = "\(content.title)"
                
                
            }else{
                if content.series_title != "" || content.season_title != "" {
                    self.labelTitle.text = "\(content.series_title)" + " " + "\(content.season_title)"
                }
                
                if content.access_type == "free"{
                    
                    //                    self.labelTitle.text = "\(content.episode_number): \(content.title)"
                    
                    
                }
                
            }
        }
        
        else if Globals.isloggedIn == true && Globals.isSubscribe  == true{
            
            self.labelTitle.text = "\(content.episode_number): \(content.title)"
            
            
        }
        
        
        
        if content.series_title == "" {
            self.seasionTitle.text = "\(content.title)"
        }
        else{
            self.seasionTitle.text = "\(content.series_title)"
        }
        
        self.labelTitle.sizeToFit()
        
        if Globals.appConfig?.Player.first?.UA_setting?.isAllow == 1 {
            if let text = self.labelAge.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
                self.labelAge.isHidden = false
            } else {
                self.labelAge.isHidden = true
            }
            self.delegate?.hideButton(isHide: false)
            displayUARating("", forDuration: TimeInterval(Globals.appConfig?.Player.first?.UA_setting?.duration_in_sec ?? 0))
        }else{
            self.labelAge.isHidden = true
        }
        //self.labelTitle.isHidden = true
        
        if self.player != nil {
//            if let _ = Globals.convivaAnalytics {
//               // self.createVideoSession()
//                self.endBackgroundTask()
//                self.registerBackgroundTask()
//                self.registerBackGroundForeGroundHandler()
//            }
        }
        
        if let tagsUrl = self.contentInfo?.ad_tag?.first?.url {
            if Globals.appConfig?.Player[0].google_ads?.is_allow == 1
            {
                if Globals.appConfig?.Player[0].google_ads?.registered == 1 || Globals.appConfig?.Player[0].google_ads?.subscriber == 1 || Globals.appConfig?.Player[0].google_ads?.guest == 1 {
                    if isAdPlayback == true {
//                        if self.adsManager != nil {
//                            self.adsManager!.pause()
//                        }
                    }
                    self.player?.isMuted = false
                   // self.requestAdsWithTag(tagsUrl)
                }
                else {
                    player?.play()
                }
            }
            else {
                player?.play()
            }
        }
        else {
            if !seasionSelectorView.isHidden {
                self.player?.pause()
            }else{
                player?.play()
            }
        }
        hasSeason()
        if let text = self.labelAge.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
            self.labelAge.isHidden = false
        } else {
            self.labelAge.isHidden = true
        }
        
    }
    
    func playVideoWithFileName(_ fileName: String, ctntId: String, offline: Bool = false) {
        var file = ""
        //        self.getStreamURL(cat_id: ctntId, completion: { url in
        //            file = url ?? ""
        //        })
        self.contentId = ctntId
        commonInit()
        if !isFromContinueWatching && !isFullScreen{
            [
                self.sliderSeekbar,
                self.sliderVolume,
                self.buttonSettings,
                self.speakerButton
                
            ].forEach { view in
                view?.alpha = 0
            }
        }
        player?.pause()
        print("playVideoWithFileName - \(fileName)")
        
        if ( offline ){
            videoUrl = URL(fileURLWithPath: fileName)
        }
        else {
            videoUrl = URL(string: fileName)
        }
        if let url = videoUrl {
            //                let asset = AVAsset(url: url)
            let playerItem = AVPlayerItem(url: url)
            
            //let playerItem = AVPlayerItem(url: url)
            
            player?.replaceCurrentItem(with: playerItem)
            //player?.play()
            removeDidFinishPlaybackObserver()
            NotificationCenter.default.addObserver(self, selector: #selector(playerEndPlay), name: .AVPlayerItemDidPlayToEndTime, object: playerItem)
            player?.addObserver(self, forKeyPath: "rate", options: [.new, .old], context: nil)
            player?.addObserver(self, forKeyPath: "isReadyForDisplay", options: [.new], context: nil)
            player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
            player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
            player?.currentItem?.addObserver(self, forKeyPath: "playbackLikelyToKeepUp", options: .new, context: nil)
            player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferEmpty", options: .new, context: nil)
            
            
            player?.addPeriodicTimeObserver(forInterval: CMTimeMake(value: 1, timescale: 1), queue: .main) { [weak self] cmTime in
                guard let self = self else { return }
                print("addPeriodicTimeObserver - \(cmTime)")
                
                checkVolume()
                
                DispatchQueue.main.async {
                    let currentDuration = cmTime.seconds
                    self.labelPlayerCurrentTIme.text = "\(Utils.getHoursMinutesSeconds(seconds: currentDuration))"
                    UIView.animate(withDuration: 0.95, animations: {
                        self.sliderSeekbar.value = Float(Int(currentDuration))
                    })
                    
                }
                self.setTotalDuration()
                if !self.isAdPlayback {
                    DispatchQueue.global().async {
                        self.checkForSkipDuration(currentTime: cmTime.seconds)
                    }
                }
            }
            
            // Add observer for AVPlayer status and AVPlayerItem status
            self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.status), options: [.new, .initial], context: nil)
            self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.currentItem.duration), options:[.new], context: nil)
            self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.currentItem.status), options:[.new, .initial], context: nil)
            
            // Create content playhead
           // contentPlayhead = IMAAVPlayerContentPlayhead(avPlayer: self.player!)
            //setUpAdsLoader()
           // setUpIMA()
            
            
        }
        else {
            print("Invalid video url - \(fileName)")
//            DispatchQueue.global().async {
//                if let _ = Globals.convivaVideoAnalytic {
//                    Globals.convivaVideoAnalytic.reportPlaybackRequested(nil)
//                }
//            }
        }
        
    }
    
    func playVideo() {
        
            restartOptionsTimer()
          
             playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
            self.player?.play()
            let videoSpeedValue = Globals.selectedVideoSpeed?.1 ?? "1.00"
            self.player?.playImmediately(atRate: Float(videoSpeedValue) ?? 1.0)
            self.player?.automaticallyWaitsToMinimizeStalling = false
               
    }
            

  
    
    func checkVolume() {
        //        let volume = AVAudioSession.sharedInstance().outputVolume
        //
        //        // Mute/unmute video based on volume
        //        if volume == 0 && !self.player!.isMuted {
        //            self.player!.isMuted = true
        //        } else if volume > 0 && ((self.player?.isMuted) != nil) {
        //            self.player?.volume = volume
        //            self.player!.isMuted = false
        //        }
    }
    
    func playVideoWithFileNameNew(_ fileName: String, ctntId: String, contentDetails: ModelContent, offline: Bool = false, isTrailer : Bool) {
        var files = ""
        //            self.getStreamURL(cat_id: ctntId) { url in
        //                files = url ?? ""
        //            }
        self.isTrailer = isTrailer
        self.contentDetail = contentDetails
        self.contentId = ctntId
        
        let dimensions = ["Title" : self.contentDetail?.content.title ?? ""]
//        GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Content-Stream", dimensions: dimensions, values: nil, topLevelDimensions: dimensions)
        
        commonInit()
        if !isFromContinueWatching && !isFullScreen{
            [
                self.sliderSeekbar,
                self.sliderVolume,
                self.buttonSettings,
                self.speakerButton
            ].forEach { view in
                view?.alpha = 0
            }
        }
        
        player?.pause()
        print("playVideoWithFileName - \(fileName)")
        
        if ( offline ){
            videoUrl = URL(fileURLWithPath: fileName)
        }
        else {
            videoUrl = URL(string: fileName)
        }
        if let url = videoUrl {
            //                let asset = AVAsset(url: url)
            let playerItem = AVPlayerItem(url: url)
            
            //let playerItem = AVPlayerItem(url: url)
            
            player?.replaceCurrentItem(with: playerItem)
            //player?.play()
            removeDidFinishPlaybackObserver()
            NotificationCenter.default.addObserver(self, selector: #selector(playerEndPlay), name: .AVPlayerItemDidPlayToEndTime, object: playerItem)
            player?.addObserver(self, forKeyPath: "rate", options: [.new, .old], context: nil)
            player?.addObserver(self, forKeyPath: "isReadyForDisplay", options: [.new], context: nil)
            player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
            player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
            player?.currentItem?.addObserver(self, forKeyPath: "playbackLikelyToKeepUp", options: .new, context: nil)
            player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferEmpty", options: .new, context: nil)
            
            
            player?.addPeriodicTimeObserver(forInterval: CMTimeMake(value: 1, timescale: 1), queue: nil, using: { [self] cmTime in
                print("addPeriodicTimeObserver - \(cmTime)")
                
                checkVolume()
                
                DispatchQueue.main.async {
                    let currentDuration = cmTime.seconds
                    self.labelPlayerCurrentTIme.text = "\(Utils.getHoursMinutesSeconds(seconds: currentDuration))"
                    UIView.animate(withDuration: 0.95, animations: {
                        self.sliderSeekbar.value = Float(Int(currentDuration))
                    })
                    
                }
                self.setTotalDuration()
                if !self.isAdPlayback {
                    DispatchQueue.global().async {
                        self.checkForSkipDuration(currentTime: cmTime.seconds)
                    }
                }
            })
            //
            //            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0, execute: {[weak self] in
            //                guard let self = self else {return}
            //                let totalDuration = self.player!.currentItem!.asset.duration.seconds
            //                if !totalDuration.isNaN {
            //                    self.sliderSeekbar.maximumValue = Float(Int(totalDuration))
            //                }
            //                else {
            //                    print("totalDuration = \(totalDuration)")
            //                }
            //
            //
            //
            //    //            self.volumeSlider.value = self.player!.volume
            //            })
            //
            
            // Add observer for AVPlayer status and AVPlayerItem status
            self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.status), options: [.new, .initial], context: nil)
            self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.currentItem.duration), options:[.new], context: nil)
            self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.currentItem.status), options:[.new, .initial], context: nil)
            
            // Create content playhead
           // contentPlayhead = IMAAVPlayerContentPlayhead(avPlayer: self.player!)
           // setUpAdsLoader()
            //setUpIMA()
            
            
        }
        else {
            print("Invalid video url - \(fileName)")
//            DispatchQueue.global().async {
//                if let _ = Globals.convivaVideoAnalytic {
//                    Globals.convivaVideoAnalytic.reportPlaybackRequested(nil)
//                }
//            }
        }
    }
    func removeSpeed_Video_Audio(){
        Globals.selectedVideoSpeed = nil
        Globals.selectedVideoQuality = nil
        Globals.selectedAudio = nil
        selectedVideoData.removeAll()
        selectedSpeedData.removeAll()
        selectedAudioData.removeAll()
        UserDefaults.standard.removeObject(forKey: "playerSpeedSetting")
        UserDefaults.standard.removeObject(forKey: "playerAudioSetting")
        UserDefaults.standard.removeObject(forKey: "playerVideoSetting")
    }
    func playVideoWithFileNameNew(_ fileName: String, ctntId: String, contentDetails: ModelContent, offline: Bool = false, isTrailer : Bool, spriteUrl : String) {
        self.removeSpeed_Video_Audio()
        if self.isTrailer {
            self.vwPlayer.isHidden = false
            //            self.sliderSeekbar.isHidden = true
            self.timerStack.isHidden = true
            self.subscribeView.isHidden = true
        }
        
        var files = ""
        //        self.getStreamURL(cat_id: ctntId) { url in
        //            files = url ?? ""
        //        }
        self.isTrailer = isTrailer
        if self.isTrailer{
            isFirstTime = false
        }
        self.contentDetail = contentDetails
        self.contentId = ctntId
        self.spriteImageUrl = spriteUrl
        
        downlodThumnailImage()
        let dimensions = ["Title" : self.contentDetail?.content.title ?? ""]
//        GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Content-Stream", dimensions: dimensions, values: nil, topLevelDimensions: dimensions)
        
        commonInit()
        if !isFromContinueWatching && !isFullScreen{
            [
                self.sliderSeekbar,
                self.sliderVolume,
                self.buttonSettings,
                self.speakerButton
            ].forEach { view in
                view?.alpha = 0
            }
        }
        
        player?.pause()
        print("playVideoWithFileName - \(fileName)")
        
        if ( offline ){
            videoUrl = URL(fileURLWithPath: fileName)
        }
        else {
            videoUrl = URL(string: fileName)
        }
        if self.isFrom == "continue_watching" {
            if let url = videoUrl {
                let playerItem = AVPlayerItem(url: url)
                
                //let playerItem = AVPlayerItem(url: url)
                
                player?.replaceCurrentItem(with: playerItem)

                self.sliderSeekbar.isHidden = false
                self.sliderVolume.isHidden = false
                self.speakerButton.isHidden = false
                self.nextButton.isHidden = true
                self.btnSeasonSelector.isHidden = true
                
                if let contentWatch = self.videoNewContentDetail?.content_watched,
                   contentWatch.count > 0,
                   let duration = contentWatch[0].duration,
                   duration > 0 {
                    let time = CMTimeMake(value: Int64(duration), timescale: 1)
                    if let player = self.player {
                        
                        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero) { (isFinished) in
                            if isFinished {
                                // Player finished seeking, handle completion if needed
                                self.bottomPlayerOptions.isHidden = false
                                self.player?.play()
                            } else {
                                // Seek operation not finished, handle if needed
                            }
                        }
                    } else {
                        print("Player is not initialized.")
                    }
                } else {
                    print("Invalid content watch data or duration.")
                }
                
                removeDidFinishPlaybackObserver()
                player?.addObserver(self, forKeyPath: "rate", options: [.new, .old], context: nil)
                player?.addObserver(self, forKeyPath: "isReadyForDisplay", options: [.new], context: nil)
                player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
                player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
                player?.currentItem?.addObserver(self, forKeyPath: "playbackLikelyToKeepUp", options: .new, context: nil)
                player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferEmpty", options: .new, context: nil)
                
                // Add observer for AVPlayer status and AVPlayerItem status
                self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.status), options: [.new, .initial], context: nil)
                self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.currentItem.duration), options:[.new], context: nil)
                self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.currentItem.status), options:[.new, .initial], context: nil)
                player?.addPeriodicTimeObserver(forInterval: CMTimeMake(value: 1, timescale: 1), queue: nil, using: { [self] cmTime in
                    print("addPeriodicTimeObserver - \(cmTime)")
                    
                    checkVolume()
                    
                    DispatchQueue.main.async {
                        let currentDuration = cmTime.seconds
                        self.labelPlayerCurrentTIme.text = "\(Utils.getHoursMinutesSeconds(seconds: currentDuration))"
                        UIView.animate(withDuration: 0.95, animations: {
                            self.sliderSeekbar.value = Float(Int(currentDuration))
                        })
                        
                    }
                    self.setTotalDuration()
                    if !self.isAdPlayback {
                        DispatchQueue.global().async {
                            self.checkForSkipDuration(currentTime: cmTime.seconds)
                        }
                    }
                })
                // Create content playhead
               // contentPlayhead = IMAAVPlayerContentPlayhead(avPlayer: self.player!)
               // setUpAdsLoader()
               // setUpIMA()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.50) {
                    self.player?.play()
                }
            }
            else {
                print("Invalid video url - \(fileName)")
//                DispatchQueue.global().async {
//                    if let _ = Globals.convivaVideoAnalytic {
//                        Globals.convivaVideoAnalytic.reportPlaybackRequested(nil)
//                    }
//                }
            }
        }
        else{
            if let url = videoUrl {
                //            let asset = AVAsset(url: url)
                let playerItem = AVPlayerItem(url: url)
                
                //let playerItem = AVPlayerItem(url: url)
                
                player?.replaceCurrentItem(with: playerItem)
                //player?.play()
                removeDidFinishPlaybackObserver()
                NotificationCenter.default.addObserver(self, selector: #selector(playerEndPlay), name: .AVPlayerItemDidPlayToEndTime, object: playerItem)
                player?.addObserver(self, forKeyPath: "rate", options: [.new, .old], context: nil)
                player?.addObserver(self, forKeyPath: "isReadyForDisplay", options: [.new], context: nil)
                player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
                player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
                player?.currentItem?.addObserver(self, forKeyPath: "playbackLikelyToKeepUp", options: .new, context: nil)
                player?.currentItem?.addObserver(self, forKeyPath: "playbackBufferEmpty", options: .new, context: nil)
                
                
                player?.addPeriodicTimeObserver(forInterval: CMTimeMake(value: 1, timescale: 1), queue: nil, using: { [self] cmTime in
                    print("addPeriodicTimeObserver - \(cmTime)")
                    
                    checkVolume()
                    
                    DispatchQueue.main.async {
                        let currentDuration = cmTime.seconds
                        self.labelPlayerCurrentTIme.text = "\(Utils.getHoursMinutesSeconds(seconds: currentDuration))"
                        UIView.animate(withDuration: 0.95, animations: {
                            self.sliderSeekbar.value = Float(Int(currentDuration))
                        })
                        
                    }
                    self.setTotalDuration()
                    if !self.isAdPlayback {
                        DispatchQueue.global().async {
                            self.checkForSkipDuration(currentTime: cmTime.seconds)
                
                        }
                    }
                })
                //
                //            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0, execute: {[weak self] in
                //                guard let self = self else {return}
                //                let totalDuration = self.player!.currentItem!.asset.duration.seconds
                //                if !totalDuration.isNaN {
                //                    self.sliderSeekbar.maximumValue = Float(Int(totalDuration))
                //                }
                //                else {
                //                    print("totalDuration = \(totalDuration)")
                //                }
                //
                //
                //
                //    //            self.volumeSlider.value = self.player!.volume
                //            })
                //
                
                // Add observer for AVPlayer status and AVPlayerItem status
                self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.status), options: [.new, .initial], context: nil)
                self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.currentItem.duration), options:[.new], context: nil)
                self.player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.currentItem.status), options:[.new, .initial], context: nil)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.player?.rate = Float(Globals.selectedVideoSpeed?.1 ?? "1") ?? 1.0
                    self.player?.play()
                }
                // Create content playhead
               // contentPlayhead = IMAAVPlayerContentPlayhead(avPlayer: self.player!)
               // setUpAdsLoader()
               // setUpIMA()
            }
            else {
                print("Invalid video url - \(fileName)")
//                DispatchQueue.global().async {
//                    if let _ = Globals.convivaVideoAnalytic {
//                        Globals.convivaVideoAnalytic.reportPlaybackRequested(nil)
//                    }
//                }
            }
        }
    }
    
    
    
    
    
    //    func changeVideoQuality(url:URL, videoTrack: String){
    //
    //
    //        let asset = AVURLAsset(url: url)
    //        let composition = AVMutableComposition()
    //
    ////        guard let vTrack = asset.tracks(withMediaType: .video).first else {
    ////            print("No video track found in the asset")
    ////            return
    ////        }
    //
    //
    //        if let currentItem = player?.currentItem {
    //            // Access the video track using the presentation size
    //            let videoTrack = currentItem.asset.tracks(withMediaType: .video).first
    //
    //            // Check if a video track is available
    //            if let track = videoTrack {
    //                // Use the track for further operations
    //                let width = track.naturalSize.width
    //                let height = track.naturalSize.height
    //
    //                // Print the dimensions of the video track
    //                print("Video track dimensions: \(width) x \(height)")
    //
    //                // Perform additional actions with the video track
    //            } else {
    //                print("No video track available")
    //            }
    //        } else {
    //            print("No current item in the player")
    //        }
    //
    //
    ////        do {
    ////            let compositionVideoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)
    ////            try compositionVideoTrack?.insertTimeRange(CMTimeRange(start: .zero, duration: asset.duration), of: vTrack, at: .zero)
    ////        } catch {
    ////            print("Failed to load video track: \(error)")
    ////            return
    ////        }
    //
    //
    ////
    ////        let playerItem = AVPlayerItem(asset: composition)
    ////
    ////
    ////        let videoComposition = AVMutableVideoComposition()
    ////        videoComposition.renderSize = CGSize(width: 854, height: 480) // Set the desired render size
    ////        videoComposition.frameDuration = CMTime(value: 1, timescale: 30)
    ////
    ////        playerItem.videoComposition = videoComposition
    ////        player?.replaceCurrentItem(with: playerItem)
    //        player?.currentItem?.preferredMaximumResolution = CGSize(width: 854, height: 480)
    //        player?.play()
    //
    //
    //    }
    func displayUARating(_ message: String, forDuration duration: TimeInterval) {
        labelAge.alpha = 1.0
        
        // Use DispatchQueue to delay the dismissal
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            //  UIView.animate(withDuration: 0.5) {
            self.labelAge.alpha = 0.0
            if Globals.appConfig?.Player.first?.UA_setting?.isAllow == 1 {
                //                if ((self.labelAge.text?.isEmpty) != nil) {
                //                    self.labelAge.isHidden = true
                //                }
                //                else{
                //                    self.labelAge.isHidden = false
                //                }
                //                self.displayUARating("", forDuration: TimeInterval(Globals.appConfig?.Player.first?.UA_setting?.duration_in_sec ?? 0))
            }else{
                self.labelAge.isHidden = true
            }
            //                    self.ageStack.isHidden = true
            
            //  }
        }
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        
        if keyPath == #keyPath(AVPlayer.currentItem.status) {
            
            let newStatus: AVPlayerItem.Status
            if let newStatusAsNumber = change?[NSKeyValueChangeKey.newKey] as? NSNumber {
                newStatus = AVPlayerItem.Status(rawValue: newStatusAsNumber.intValue)!
            } else {
                newStatus = .unknown
                
            }
            if newStatus == .failed {
                let errorMessage = "\(String(describing: self.player?.currentItem?.error?.localizedDescription))"
                NSLog("Error: \(errorMessage) , error: \(String(describing: self.player?.currentItem?.error))")
                
//                if let _ = Globals.convivaVideoAnalytic {
//                    Globals.convivaVideoAnalytic.reportPlaybackError(errorMessage , errorSeverity: .ERROR_FATAL)
//
//                    Globals.convivaVideoAnalytic.reportPlaybackEnded()
//
//                }
                DispatchQueue.main.async {
                    self.bufferringIndicator.stopAnimating()
                    self.pauseVideo()
                    
                }
            }
            if newStatus == .readyToPlay {
                
            }
        }
        if keyPath == #keyPath(AVPlayer.currentItem.duration) {
            if !hasPlayerReady {
                hasPlayerReady = true
            }
        }
        if keyPath == "rate" {
            if player != nil && self.subscribeView.isHidden == true {
                if player!.rate > 0 {
                    print("video started")
                    if self.isFullScreen == false {
                        self.sliderSeekbar.isHidden = true
                        self.timerStack.isHidden = true
                    }
                    else {
                        DispatchQueue.main.async {
                            self.bufferringIndicator.stopAnimating()
                        }
                        self.sliderSeekbar.isHidden = false
                        self.timerStack.isHidden = false
                    }
                    self.setTotalDuration()
                    
                    DispatchQueue.main.async {
                        
                        self.playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
                        
                        self.updateMetaDataClicked()
                        if Globals.isFromDownload{
                            print("download")
                        }else{
                            (self.viewController as! ContentDetailViewController).imageViewThumb.isHidden = true
                        }
                    }
                }
            }
        }
        else if keyPath == "isReadyForDisplay" {
            print("isReadyForDisplay")
        }
        else if keyPath == "playbackLikelyToKeepUp" {
            DispatchQueue.main.async {
                self.bufferringIndicator.stopAnimating()
            }
        }
        else if keyPath == "playbackBufferFull" {
            DispatchQueue.main.async {
                self.bufferringIndicator.stopAnimating()
            }
            
        }
        else if keyPath == "playbackBufferEmpty" {
            DispatchQueue.main.async {
               // self.bufferringIndicator.startAnimating()
            }
        }
        
    }
    
    
    func checkForSkipDuration(currentTime : TimeInterval) {
        
        if let durations = contentInfo?.skip_duration {
            
            var skipRangeFound = false
            var skipTitle = ""
            var isNextEpisode = false
            durations.forEach { duration in
                
                let startSeconds = getSecondsFromHHMMSS(time: duration.start)
                let endSeconds = getSecondsFromHHMMSS(time: duration.end)
                if ( currentTime >= startSeconds && currentTime < endSeconds ) {
                    
                    print("Show skip option - \(startSeconds)")
                    print("Show skip option - \(endSeconds)")
                    print("Show skip option - \(duration.title)")
                    skipRangeFound = true
                    skipTitle = duration.title
                    self.nextSkipSeconds = endSeconds
                    isNextEpisode = duration.title == "Next Episode"
                    return
                }
            }
            if ( skipRangeFound ) {
                DispatchQueue.main.async {
                    
//                    if nil != Globals.convivaVideoAnalytic {
//                        let contentInfo = ["New state" : "Player Pause"]
//                        Globals.convivaVideoAnalytic.reportPlaybackEvent("Pause", withAttributes: contentInfo as [AnyHashable : Any])
//                    }
                    //                    self.skipStackView.isHidden = false
                    self.skipButton.tag = isNextEpisode ? 102 : 101
                    self.skipButton.setTitle("\(skipTitle)", for: .normal)
                }
            }
            else {
                print("Show skip option ENDED")
                self.nextSkipSeconds = 0.0
                DispatchQueue.main.async {
                    self.skipStackView.isHidden = true
                }
            }
        }
    }
    
    func getSecondsFromHHMMSS(time: String) -> TimeInterval {
        
        let times = time.split(separator: ":")
        if times.count == 3 {
            if let hh = Double(times[0]), let mm = Double(times[1]), let ss = Double(times[2]) {
                let seconds = (hh * 60.0 * 60.0) + (mm * 60.0) + (ss)
                return seconds
            }
        }
        return -1.0
    }
    
    @IBAction func skipPlayBack(button: UIButton) {
        
        if ( nextSkipSeconds > 0 ) && button.tag == 101 {
            
            let time2 = CMTimeMake(value: Int64(nextSkipSeconds), timescale: 1)
            player?.pause()
            player?.seek(to: time2)
            player?.play()
//            if nil != Globals.convivaVideoAnalytic {
//                let contentInfo = ["New state" : "Player Play"]
//                Globals.convivaVideoAnalytic.reportPlaybackEvent("Play", withAttributes: contentInfo as [AnyHashable : Any])
//            }
        } else {
            // goto next episode
            if let content = self.fetchNextContent(self.episode?.id ?? self.contentInfo?.id) {
                if let controller = self.viewController as? ContentDetailViewController {
                    self.skipStackView.isHidden = true
                    controller.episodeSelected(episode: content)
                }
            }
        }
    }
    
//    func buildContentInfo() ->  [AnyHashable : Any]{
//
//        var contentInfo = [AnyHashable : Any]();
//
//        if (self.episode == nil) {
//            //Movie Pattern
//            contentInfo[CIS_SSDK_METADATA_ASSET_NAME] = "[\(self.contentInfo?.id ?? "")]" + "\(self.contentInfo?.title ?? "")" //"asset";
//        }
//        else {
//            //Episode Pattern
//            contentInfo[CIS_SSDK_METADATA_ASSET_NAME] = "[\(self.contentInfo?.id ?? "")]" + "\(self.contentInfo?.title ?? "") - " + "S:\(self.contentInfo?.season_id ?? ""):E:\(self.episode?.episode_number ?? "") - " + "\(self.episode?.title ?? "")"
//        }
//
//        let deviceID = UIDevice.current.identifierForVendor?.uuidString
//
//        if (Globals.loggedInUser?.id) != nil {
//            // url
//            contentInfo[CIS_SSDK_METADATA_STREAM_URL] = "\(self.contentInfo?.url ?? "")"
//            contentInfo[CIS_SSDK_METADATA_VIEWER_ID] = "\(Globals.loggedInUser?.id ?? 0)";
//        }
//        else {
//            //trailer
//            contentInfo[CIS_SSDK_METADATA_STREAM_URL] = "\(self.contentInfo?.trailer_url ?? "")"
//            contentInfo[CIS_SSDK_METADATA_VIEWER_ID] = "\(deviceID ?? "1111111")";
//        }
//
//        contentInfo[CIS_SSDK_METADATA_IS_LIVE] = NSNumber(booleanLiteral: false);
//        contentInfo[CIS_SSDK_METADATA_PLAYER_NAME] = "AltBalaji-iOS";
//        contentInfo[CIS_SSDK_PLAYER_FRAMEWORK_NAME] = "AVFoundation";
//        contentInfo[CIS_SSDK_METADATA_DEFAULT_RESOURCE] = "";
//
//        if let palyer = self.player {
//
//            if let duration = palyer.currentItem?.duration.seconds {
//
//                if duration.isNaN == false
//                {
//                    contentInfo[CIS_SSDK_METADATA_DURATION] = Int(duration);
//                }
//                else {
//                    contentInfo[CIS_SSDK_METADATA_DURATION] = 100;
//                }
//            }
//            else {
//                contentInfo[CIS_SSDK_METADATA_DURATION] = 100;
//            }
//
//            let asset = palyer.currentItem?.asset
//            let tracks = asset?.tracks(withMediaType: .video)
//            let fps = tracks?.first?.nominalFrameRate
//            if fps != nil && fps ?? 0.0 > 0.0 {
//               // contentInfo[CIS_SSDK_METADATA_ENCODED_FRAMERATE] = Int(fps ?? 0)
//            }
//        }
//
//        let systemVersion = UIDevice.current.systemVersion
//       // contentInfo[CIS_SSDK_PLAYER_FRAMEWORK_VERSION] = "iOS-SDK - \(systemVersion)";
//        contentInfo["c3.app.version"] = "\(Bundle.main.appVersionLong)"
//
//        if let seriesName = self.contentInfo?.title {
//            if seriesName.count > 0 {
//                contentInfo["c3.cm.seriesName"] = "\(seriesName)"
//            }
//        }
//        if self.contentInfo?.meta != nil {
//            if let genre = self.contentInfo?.meta?.genre {
//                if genre.count > 0 {
//                    contentInfo["c3.cm.genre"] = "\(genre)"
//                }
//            }
//        }
//        if let contentType = self.contentInfo?.media_type {
//            if contentType.count > 0 {
//                contentInfo["c3.cm.contentType"] = "\(contentType)"
//            }
//        }
//        if let categoryType = self.contentInfo?.categories {
//            if categoryType.count > 0 {
//                contentInfo["c3.cm.categoryType"] = "\(categoryType)"
//            }
//        }
//        if let seasonNo = self.contentInfo?.season_id {
//            if seasonNo.count > 0 {
//                contentInfo["c3.cm.seasonNumber"] = "\(seasonNo)"
//            }
//        }
//        if let showTitle = self.episode?.title {
//            if showTitle.count > 0 {
//                contentInfo["c3.cm.showTitle"] = "\(showTitle)"
//            }
//        }
//        if let episodeNumber = self.episode?.episode_number {
//            if episodeNumber.count > 0 {
//                contentInfo["c3.cm.episodeNumber"] = "\(episodeNumber)"
//            }
//        }
//
//        return contentInfo;
//    }
    
    
//    func createVideoSession() {
//        if nil != Globals.convivaVideoAnalytic  {
//            let contentInfo = self.buildContentInfo()
//            Globals.convivaVideoAnalytic.setPlayer(self.player)
//            Globals.convivaVideoAnalytic.reportPlaybackRequested(contentInfo)
//        }
//    }
    
    
    func userWaitStartAdPlayer() {
      //  let event = CISConstants.getEventsStringValue(.USER_WAIT_STARTED)!;
       // Globals.convivaAdAnalytics?.reportAdPlayerEvent(event,details: nil);
    }
    
    func userWaitEndAdPlayer() {
      //  let event = CISConstants.getEventsStringValue(.USER_WAIT_ENDED)!;
       // Globals.convivaAdAnalytics?.reportAdPlayerEvent(event,details: nil);
    }
    
    func registerBackgroundTask()  {
        backgroundUpdateTask = UIApplication.shared.beginBackgroundTask(expirationHandler: {
            
        })
    }
    
    func endBackgroundTask()   {
        UIApplication.shared.endBackgroundTask(backgroundUpdateTask)
        backgroundUpdateTask = UIBackgroundTaskIdentifier.invalid
    }
    
    func registerBackGroundForeGroundHandler()  {
        
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(appStateChangeHandler(_:)), name: UIApplication.didEnterBackgroundNotification, object: nil)
        
        notificationCenter.addObserver(self, selector: #selector(appStateChangeHandler(_:)), name: UIApplication.willEnterForegroundNotification, object: nil)
    }
    
    @objc func appStateChangeHandler(_ notification : NSNotification)  {
        if(notification.name == UIApplication.didEnterBackgroundNotification){
          //  Globals.convivaAnalytics?.reportAppBackgrounded();
        }
        else{
           // Globals.convivaAnalytics?.reportAppForegrounded();
        }
    }
    
    func updateMetaDataClicked() {
        if self.player != nil {
            var contentInfo = [AnyHashable : Any]();
            
            if let palyer = self.player {
                
                if let duration = palyer.currentItem?.duration.seconds {
                    
                    if duration.isNaN == false
                    {
                       // contentInfo[CIS_SSDK_METADATA_DURATION] = Int(duration)
                        
                    }
                }
                
                let asset = palyer.currentItem?.asset
                print("current asset =  \(String(describing: palyer.currentItem?.asset))")
                
                let tracks = asset?.tracks(withMediaType: .video)
                let fps = tracks?.first?.nominalFrameRate
                if fps != nil && fps ?? 0.0 > 0.0 {
                   // contentInfo[CIS_SSDK_METADATA_ENCODED_FRAMERATE] = Int(fps ?? 0)
                }
//                if nil != Globals.convivaVideoAnalytic && contentInfo.keys.count > 0 {
//                    Globals.convivaVideoAnalytic.setContentInfo(contentInfo);
//                }
            }
        }
        else {
            DispatchQueue.global().async {
           //     Utils.cleanupSessionClicked()
            }
        }
    }
    
    func setTotalDuration() {
        
        if ( isSeekBarSet == false ) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0, execute: {
                
                if let player = self.player,
                   let currentItem = player.currentItem,
                   currentItem.asset != nil {
                    let totalDuration = currentItem.asset.duration.seconds
                    if !totalDuration.isNaN {
                        self.isSeekBarSet = true
                        self.labelPlayerTotalDuration.text = "\((Utils.getHoursMinutesSeconds(seconds: totalDuration)))"
                        self.sliderSeekbar.maximumValue = Float(Int(totalDuration))
                    }
                    else {
                        print("totalDuration = \(totalDuration)")
                    }
                } else {
                    // Handle the case where player, currentItem, or asset is nil
                    // For example, show an error message or log a message
                    print("Player, currentItem, or asset is nil.")
                }
                
                //                self.sliderVolume.value = self.player!.volume
                self.showItems()
                
                
                if Globals.isloggedIn
                {
                    if self.isFrom == "continue_watching" {
                        self.nextButton.isHidden = true
                        self.btnSeasonSelector.isHidden = true
                        self.sliderVolume.isHidden = false
                        if let contentWatch = self.videoNewContentDetail?.content_watched,
                           contentWatch.count > 0,
                           let duration = contentWatch[0].duration,
                           duration > 0 {
                            let time = CMTimeMake(value: Int64(duration), timescale: 1)
                            if let player = self.player {
                                //                                player.seek(to: time)
                                self.bottomPlayerOptions.isHidden = false
                            } else {
                                print("Player is not initialized.")
                            }
                        } else {
                            print("Invalid content watch data or duration.")
                        }
                    } else {
                        if let duration = self.contentInfo?.play_duration,
                           let seekTime = Int(duration),
                           seekTime > 0 {
                            let time = CMTimeMake(value: Int64(seekTime), timescale: 1)
                            if let player = self.player {
                                player.seek(to: time)
                            } else {
                                print("Player is not initialized.")
                            }
                        } else {
                            print("Invalid content duration or seek time.")
                        }
                    }
                    
                }else{
                    if let duration = self.contentInfo?.play_duration, let seekTime = Int(duration), seekTime > 0 {
                        let time = CMTimeMake(value: Int64(seekTime), timescale: 1)
                        self.player?.seek(to: time)
                    }
                }
            })
        }
    }
    
    
    
    @objc func playerEndPlay() {
        print("Player ends playing video")
        if isTrailer {
            playerEndPlayExecuted = false
        }
        guard !playerEndPlayExecuted else {
            if isTrailer {
                // Your code here
            } else {
                self.hideItems()
            }
            return
        }

        // Set the flag to true to indicate that playerEndPlay has been executed

        
        if let duration = player?.currentItem?.duration.seconds {
            if duration.isNaN == false {
                let difference = abs(Int(duration) - Int(player?.currentTime().seconds ?? 0))
                if difference == 1 || difference == 0 || (difference < 1 && difference > 0){
                    print("----Video Completed----")
                    self.removeFromContinueWatching()
                    //                    self.hideItems()
                    if Globals.isSubscribe == false {
                        // Hide the player view
                        if self.contentInfo?.replay == "1" && self.contentInfo?.access_type == "free" {
                            self.vwPlayer.isHidden = false
                            self.sliderSeekbar.isHidden = true
                            self.timerStack.isHidden = true
                            self.subscribeView.isHidden = true
                        }
                        else {
                            if self.contentInfo?.access_type.lowercased() == "free" {
                                
                                self.vwPlayer.isHidden = false
                                self.sliderSeekbar.isHidden = true
                                self.timerStack.isHidden = true
                                self.subscribeView.isHidden = true
                                
                            }
                            else{
                                self.vwPlayer.isHidden = true
                                (self.viewController as! ContentDetailViewController).imageViewThumb.isHidden = false
                                
                            }
                        }
                        // Make sure the thumbnail image view is visible
                        
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            if !(self.subscribeView.isHidden) {
                                if let viewController = self.viewController as? ContentDetailViewController {
                                    
                                    // Add subscribeView to 'imageViewThumb'
                                    viewController.view.addSubview(self.subscribeView)
                                    
                                    // Enable Auto Layout for subscribeView
                                    self.subscribeView.translatesAutoresizingMaskIntoConstraints = false
                                    
                                    // Create constraints to center subscribeView within imageViewThumb
                                    NSLayoutConstraint.activate([
                                        self.subscribeView.centerXAnchor.constraint(equalTo: viewController.imageViewThumb.centerXAnchor),
                                        self.subscribeView.centerYAnchor.constraint(equalTo: viewController.imageViewThumb.centerYAnchor),
                                        self.subscribeView.widthAnchor.constraint(equalToConstant: 200.0),  // Adjust based on your subscribeView's width
                                        self.subscribeView.heightAnchor.constraint(equalToConstant: 100.0)  // Adjust based on your subscribeView's height
                                    ])
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                        // Bring subscribeView to the front within the key window
                                        viewController.view.bringSubviewToFront(self.subscribeView)
                                    }
                                }
                            }
                            
                        }
                    }
                    
                    
                }
            }
        }
        if isAdPlayback == false
        {
            let dimensions = ["" : ""]
            //GlobalsDummy.ybPlugin?.getInfinity().fireEvent("Completion-watch", dimensions: dimensions, values: nil, topLevelDimensions: dimensions)
            DispatchQueue.main.async {
                let contentInfo = ["New state" : "Stopped"]
//                if !self.isAdPlayback {
//                    Globals.convivaVideoAnalytic.reportPlaybackEvent("Stop", withAttributes: contentInfo as [AnyHashable : Any])
//                    Utils.cleanupSessionClicked()
//                }
            }
            if let content = self.fetchNextContent(self.episode?.id ?? self.contentInfo?.id) {
                /* UDIT */
                //                if let controller = self.viewController as? ContentDetailViewController {
                //                    controller.episodeSelected(episode: content)
                //                }
            }
            else {
                let time2 = CMTimeMake(value: Int64(0), timescale: 1000)
                player?.seek(to: time2)
                playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
            }
            if self.contentInfo?.replay == "1" || self.fetchNextContent(self.episode?.id ?? self.contentInfo?.id) == nil {
                if Globals.isSubscribe
                {
                    if  self.contentInfo?.categories.lowercased() == "music videos"{
                        self.forwardButton.isHidden = true
                        self.backwardButton.isHidden = true
                        self.bottomPlayerOptions.isHidden = true
                        self.playButton.setImage(UIImage(named: "ic_replay"), for: .normal)
                    }
                    self.playNextEpisode()
                }
                else if !Globals.isSubscribe && self.contentInfo?.categories.lowercased() != "music videos" && self.contentInfo?.categories.lowercased() != "news"
                {
                    if self.contentInfo?.access_type.lowercased() == "free" {
                        self.playNextEpisode()
                    }
                    else {
                        self.middlePlayerOption.isHidden = true
                        self.subscribeView.isHidden = false
                        self.addBlurEffect()
                        self.vwPlayer.bringSubviewToFront(self.subscribeView)
                    }
                }
                else if  self.contentInfo?.categories.lowercased() == "music videos"
                {
                    //                    self.middlePlayerOption.isHidden = true
                    self.forwardButton.isHidden = true
                    self.backwardButton.isHidden = true
                    self.bottomPlayerOptions.isHidden = true
                    self.playButton.setImage(UIImage(named: "ic_replay"), for: .normal)
                }
            }
            else
            {
                if Globals.isSubscribe{
                    self.playNextEpisode()
                }
                else if !Globals.isSubscribe && self.contentInfo?.categories.lowercased() != "music videos" && self.contentInfo?.categories.lowercased() != "news"{
                    if self.contentInfo?.access_type.lowercased() == "free" {
                        self.sliderSeekbar.isHidden = false
                        if self.fetchNextContent(self.episode?.id ?? self.contentInfo?.id) != nil{
                            self.playNextEpisode()
                        }
                    }
                    else{
                        self.middlePlayerOption.isHidden = true
                        self.subscribeView.isHidden = false
                        self.addBlurEffect()
                        self.vwPlayer.bringSubviewToFront(self.subscribeView)
                    }
                }
            }
            
            //            if Globals.isloggedIn == false {
            //                DispatchQueue.main.async {
            //                    if ( self.isFullScreen ) {
            //
            //                        self.isFullScreen = false
            //                        self.viewController?.navigationController?.setNavigationBarHidden(false, animated: true)
            //
            //                        AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
            //                        self.leaveFullScreen()
            //                    }
            //                    Utils.showMessagePop(message: "", type: 0)
            //                }
            //            }
        }
        
        if self.contentInfo?.categories.lowercased() == "Coming soon"
        {
            self.playButton.setImage(UIImage(named: "ic_replay"), for: .normal)
        }
    }
    
    func addBlurEffect(){
        //        let blurEffect = UIBlurEffect(style: UIBlurEffect.Style.regular)
        //        let blurEffectView = UIVisualEffectView(effect: blurEffect)
        //        blurEffectView.frame = self.vwPlayer.bounds
        //        blurEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        //        self.vwPlayer.addSubview(blurEffectView)
        self.vwPlayer.alpha = 0.5
        self.vwPlayer.bringSubviewToFront(self.subscribeView)
    }
    
    func stopPlayer() {
        if let timer = optionsTimer {
            if timer.isValid {
                timer.invalidate()
            }
            optionsTimer = nil
        }
        removeDidFinishPlaybackObserver()
        pauseVideo()
    }
    
    func isPlaying() -> Bool {
        
        return player?.rate == 0
    }
    
    @IBAction func tapGestureDetected(gesture: UITapGestureRecognizer) {
        if self.subscribeView.isHidden == false {
            delegate?.hideButton(isHide: false)
            return
        }
        tapCount = tapCount + 1
        print("tapCount",tapCount)
        if (optionsBg.isHidden || tapCount == 1) {
            delegate?.hideButton(isHide: true)
            showItems()
            if Globals.appConfig?.Player.first?.UA_setting?.isAllow == 1 {
                if let text = self.labelAge.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
                    self.labelAge.isHidden = false
                } else {
                    self.labelAge.isHidden = true
                }
                self.displayUARating("", forDuration: TimeInterval(Globals.appConfig?.Player.first?.UA_setting?.duration_in_sec ?? 0))
            }else{
                self.labelAge.isHidden = true
            }
            if isFromContinueWatching {
                //                self.bottomPlayerOptions.isHidden = true
                delegate?.backButtonCalled(isHide: false)
            }
            else{
                
            }
        }
        else {
            delegate?.hideButton(isHide: false)
            tapCount = 0
            hideItems()
            //            if isFromContinueWatching {
            //                self.bottomPlayerOptions.isHidden = false
            //            }
        }
        
        //        let cell = gesture?.superview??.superviewOfClassType(UITableViewCell.self) as! UITableViewCell
        //        let tbl = cell.superviewOfClassType(UITableView.self) as! UITableView
        
    }
    
    func removeOptionsTimer() {
        
        if let timer = optionsTimer {
            if timer.isValid {
                timer.invalidate()
            }
            optionsTimer = nil
        }
    }
    
    func restartOptionsTimer() {
        
        if let timer = optionsTimer {
            if timer.isValid {
                timer.invalidate()
            }
            optionsTimer = nil
        }
        //        self.tapGestre.isEnabled = true
        optionsTimer = Timer.scheduledTimer(timeInterval: 10, target: self, selector: #selector(hideItems), userInfo: nil, repeats: false)
    }
    
    func showItems() {
        
        //self.optionsBg.backgroundColor = UIColor.black.withAlphaComponent(0.0)
        UIView.animate(withDuration: 0.3, delay: 0, options: UIView.AnimationOptions.transitionCrossDissolve) {
            
            //self.optionsBg.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        } completion: { yes in
            if ( yes ) {
                self.optionsBg.isHidden = false
            }
        }
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "userTouchOnFullScreen"), object: nil, userInfo: ["userTouchOnScreen": false])
        
        restartOptionsTimer()
        DispatchQueue.main.async {
            if let text = self.labelAge.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
                self.labelAge.isHidden = false
            } else {
                self.labelAge.isHidden = true
            }
        }
    }
    
    
    @objc func hideItems() {
        
        removeOptionsTimer()
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "userTouchOnFullScreen"), object: nil, userInfo: ["userTouchOnScreen": true])
        
        DispatchQueue.main.async {
            if let labelAge = self.labelAge {
                labelAge.isHidden = true
            } else {
                print("Error: labelAge is nil")
            }
            if let optionsBg = self.optionsBg {
                optionsBg.isHidden = true
                UIView.animate(withDuration: 0.5, delay: 0, options: UIView.AnimationOptions.transitionCrossDissolve) {
                    
                    self.optionsBg.backgroundColor = UIColor.black.withAlphaComponent(0.0)
                } completion: { yes in
                    if ( yes ) {
                    }
                }
            } else {
                print("Error: labelAge is nil")
            }
        }
    }
    
    @IBAction func forwardVideo(button : UIButton) {
        
        restartOptionsTimer()
        if let duration  = player?.currentItem?.duration  {
            
            if let player = player {
                
                let playerCurrentTime = CMTimeGetSeconds(player.currentTime())
                let newTime = playerCurrentTime + seekDuration
                
                if newTime < CMTimeGetSeconds(duration) {
                    
                    let time2 = CMTimeMake(value: Int64(newTime * 1000), timescale: 1000)
                    player.seek(to: time2)
                    
                    if Globals.isloggedIn == true {
                        if let contentWatch = self.videoNewContentDetail?.content_watched, contentWatch.count > 0, let duration = contentWatch[0].duration {
                            contentWatch[0].duration = Int(newTime)
                        }
                    }else{
                        if let duration = self.contentInfo?.play_duration {
                            self.contentInfo?.play_duration = String(newTime)
                        }
                        
                    }
                    
//                    DispatchQueue.main.async {
//                        let contentInfo = ["New state" : "Player Forward"]
//                        Globals.convivaVideoAnalytic.reportPlaybackEvent("Forward", withAttributes: contentInfo as [AnyHashable : Any])
//                    }
                }
            }
        }
        
        
//
//            let currentTime = Date().timeIntervalSince1970
//            if currentTime - lastSeekTime < seekCooldown { return } // Avoid rapid seeks
//            lastSeekTime = currentTime
//
//            restartOptionsTimer()
//
//            if let duration = player?.currentItem?.duration, let player = player {
//                let playerCurrentTime = CMTimeGetSeconds(player.currentTime())
//                let videoDuration = CMTimeGetSeconds(duration)
//                var newTime = playerCurrentTime + seekDuration
//
//                if newTime > videoDuration {
//                    newTime = videoDuration
//                }
//
//                let seekTime = CMTimeMakeWithSeconds(newTime, preferredTimescale: 1000)
//                player.seek(to: seekTime) { completed in
//                    if completed {
//                        self.player?.play()
//                    }
//                }
//            }
//
//
        
        
        
    }
    
    @IBAction func backwardVideo(button : UIButton) {
        
        restartOptionsTimer()
        if let player = player {
            
            let playerCurrentTime = CMTimeGetSeconds(player.currentTime())
            let newTime = playerCurrentTime - seekDuration
            
            if newTime > 0 {
                
                let time2 = CMTimeMake(value: Int64(newTime * 1000), timescale: 1000)
                player.seek(to: time2)
                
                if Globals.isloggedIn == true {
                    if let contentWatch = self.videoNewContentDetail?.content_watched, contentWatch.count > 0, let duration = contentWatch[0].duration {
                        contentWatch[0].duration = Int(newTime)
                    }
                }else{
                    if let duration = self.contentInfo?.play_duration {
                        self.contentInfo?.play_duration = String(newTime)
                    }
                }
//                DispatchQueue.main.async {
//
//                    let contentInfo = ["New state" : "Player Backward"]
//                    Globals.convivaVideoAnalytic.reportPlaybackEvent("Backward", withAttributes: contentInfo as [AnyHashable : Any])
//                }
            }
        }
    }
    
    func dismissFullScreen() {
        AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
        self.viewController?.setNeedsStatusBarAppearanceUpdate()
        if #available(iOS 16.0, *) {
            self.viewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
        } else {
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
            UIViewController.attemptRotationToDeviceOrientation()
        }
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "playerStateNotification"), object: nil, userInfo: ["isPlayerFullMode": false])
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [self] in
            leaveFullScreen()
        }
        
        self.imgThumnail.isHidden = true
        isFullScreen = false
        timerStack.isHidden = true
        self.labelTitle.isHidden = true
        self.viewController?.navigationController?.setNavigationBarHidden(false, animated: true)
        
        if isFromContinueWatching {
            isFromContinueWatching = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.50) {
                self.viewController?.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    
    func leaveFullScreen() {
        let width = UIScreen.main.bounds.width
        let height = UIScreen.main.bounds.height
        
        let h = height - (isPad ? 0 : 55) - width * 9 / 16
        self.videoTop.constant = (isPad ? 0 : 0)
        self.videoBottom.constant = h
        self.viewController?.view.frame.size.width = width
        self.adjustLiveLogoPosition()
        self.contentTop.constant = 2
        self.viewController?.view.layoutIfNeeded() // Ensure layout updates immediately
        
        [
            self.sliderSeekbar,
            self.sliderVolume,
            self.buttonSettings,
            self.speakerButton
        ].forEach { view in
            view?.alpha = 0
        }
        
        self.nextButton.isHidden = true
        self.buttonSettings.isHidden = true
        self.btnSeasonSelector.isHidden = true
        self.speakerButton.isHidden = false
        self.speakerButtonSmall.isHidden = false
        self.lowerBottonPlayerOptions.isHidden = false
        self.hasSeason()
    }
    
    
    @IBAction func fullScreenVideo(button : UIButton?) {
        // self.videoView.isHidden = true
        
        self.sliderSeekbar.isHidden = false
        self.sliderVolume.isHidden = false
        self.speakerButton.isHidden = false
        //        self.speakerButtonSmall.isHidden = false
        
        if deviceHasNotch {
            self.ageLanguageStackLeading.constant = 35
        } else {
            self.ageLanguageStackLeading.constant = 35
        }
        restartOptionsTimer()
        if ( isFullScreen ) {
            self.dismissFullScreen()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0){
                if UIApplication.shared.statusBarOrientation.isPortrait {
                    self.sliderSeekbar.isHidden = true
                    self.sliderVolume.isHidden = true
                    self.speakerButton.isHidden = true
                    //                    self.speakerButtonSmall.isHidden = true
                } else {
                    self.sliderSeekbar.isHidden = false
                    self.sliderVolume.isHidden = false
                    self.speakerButton.isHidden = false
                    //                    self.speakerButtonSmall.isHidden = false
                }
            }
            
            if let p = player {
                if ( p.isMuted ) {
                    speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
                    speakerButtonSmall.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
                } else {
                    speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
                    speakerButtonSmall.setImage(UIImage(named: "ic_speaker"), for: .normal)
                }
            }
            
            self.downlodThumnailImage()
            self.isSeekBarSet = false
            isFullScreen = true
            
            self.labelTitle.isHidden = false
            self.viewController?.navigationController?.setNavigationBarHidden(false, animated: true)
            
            AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.landscape, andRotateTo: UIInterfaceOrientation.landscapeLeft)
            self.viewController?.setNeedsStatusBarAppearanceUpdate()
            
            if #available(iOS 16.0, *) {
                self.viewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
            } else {
                UIDevice.current.setValue(UIInterfaceOrientation.landscapeLeft.rawValue, forKey: "orientation")
                UIViewController.attemptRotationToDeviceOrientation()
            }
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "playerStateNotification"), object: nil, userInfo: ["isPlayerFullMode": true])
            
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "isFromFullScreen"), object: nil, userInfo: ["isFullScreenVisible": isFullScreen])
            timerStack.isHidden = false
            
            makeFullScreen()
        }
    }
    
    private func makeFullScreen() {
        self.hasSeason()
        if Globals.isFromDownload {
            print("Play offline")
            UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
//                self.videoTop.constant = 0
//                self.videoBottom.constant = -20
//                self.contentTop.constant = 10
//                self.viewController?.view.layoutIfNeeded() // Ensure layout updates immediately
            }, completion: nil)
            
            [
                self.sliderSeekbar,
                self.sliderVolume,
                self.buttonSettings,
                self.speakerButton
            ].forEach { view in
                view?.alpha = 1
            }
            
            if Globals.isSubscribe {
                // Your code for subscription handling
            } else {
                // Your code for non-subscription handling
            }
            if let text = self.labelAge.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
                self.labelAge.isHidden = false
            } else {
                self.labelAge.isHidden = true
            }
            
            // Update UI elements visibility
            self.speakerButton.isHidden = false
            self.speakerButtonSmall.isHidden = true
            self.buttonSettings.isHidden = false
            self.lowerBottonPlayerOptions.isHidden = false
            if let detail = self.contentInfo {
                if detail.categories.lowercased() == "movies" || detail.categories.lowercased() == "music videos"{
                    self.btnSeasonSelector.isHidden = true
                } else {
                    // Your conditions for btnSeasonSelector visibility
                }
            }
            if isFirstResponder {
                resignFirstResponder()
            }
            adjustLiveLogoPosition()
        }
        else{
            print("Play online")
            UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
                self.videoTop.constant = 0
                self.videoBottom.constant = 0
                self.contentTop.constant = 10
                self.viewController?.view.layoutIfNeeded() // Ensure layout updates immediately
            }, completion: nil)
            
            [
                self.sliderSeekbar,
                self.sliderVolume,
                self.buttonSettings,
                self.speakerButton
            ].forEach { view in
                view?.alpha = 1
            }
            
            if Globals.isSubscribe {
                // Your code for subscription handling
            } else {
                // Your code for non-subscription handling
            }
            if let text = self.labelAge.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
                self.labelAge.isHidden = false
            } else {
                self.labelAge.isHidden = true
            }
            
            // Update UI elements visibility
            self.speakerButton.isHidden = false
            self.speakerButtonSmall.isHidden = true
            self.buttonSettings.isHidden = false
            self.lowerBottonPlayerOptions.isHidden = false
            if let detail = self.contentInfo {
                if detail.categories.lowercased() == "movies" || detail.categories.lowercased() == "music videos"{
                    self.btnSeasonSelector.isHidden = true
                } else {
                    // Your conditions for btnSeasonSelector visibility
                }
            }
            if isFirstResponder {
                resignFirstResponder()
            }
            adjustLiveLogoPosition()
        }
//        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
//            self.videoTop.constant = 0
//            self.videoBottom.constant = -20
//            self.contentTop.constant = 10
//            self.viewController?.view.layoutIfNeeded() // Ensure layout updates immediately
//        }, completion: nil)
//
//        [
//            self.sliderSeekbar,
//            self.sliderVolume,
//            self.buttonSettings,
//            self.speakerButton
//        ].forEach { view in
//            view?.alpha = 1
//        }
//
//        if Globals.isSubscribe {
//            // Your code for subscription handling
//        } else {
//            // Your code for non-subscription handling
//        }
//        if let text = self.labelAge.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
//            self.labelAge.isHidden = false
//        } else {
//            self.labelAge.isHidden = true
//        }
//
//        // Update UI elements visibility
//        self.speakerButton.isHidden = false
//        self.speakerButtonSmall.isHidden = true
//        self.buttonSettings.isHidden = false
//        self.lowerBottonPlayerOptions.isHidden = false
//        if let detail = self.contentInfo {
//            if detail.categories.lowercased() == "movies" || detail.categories.lowercased() == "music videos"{
//                self.btnSeasonSelector.isHidden = true
//            } else {
//                // Your conditions for btnSeasonSelector visibility
//            }
//        }
//        if isFirstResponder {
//            resignFirstResponder()
//        }
//        adjustLiveLogoPosition()
    }
    
    
    
    @IBAction func playPauseVideo(button : UIButton,withRate: Float) {
        
        if ( player?.rate == 0 || withRate == 1.0) {
            playVideo()
        }
        else {
            pauseVideo()
        }
        
    }
    @objc func pauseVideoPlayer(_ notification: NSNotification) {
        
        
        if player?.rate == 0.0 {
            // Player is currently paused
            isPlayerPause = true
        } else if player?.rate == 1.0 {
            // Player is currently playing
            isPlayerPause = false
            pauseVideo()
            
        }
        
        
    }
    
    @objc func resumePlayerState(_ notification: NSNotification) {
        
        if isPlayerPause{
            pauseVideo()
            
        }else{
            playVideo()
        }
    }
    
    
    
    func pauseVideo() {
        
        removeOptionsTimer()
        if !isAdPlayback {
            player?.pause()
        }
        else {
            //adsManager?.pause()
        }
        playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
        
        self.sendPlayDurationUpdate()
        
//        DispatchQueue.main.async {
//            if nil != Globals.convivaVideoAnalytic {
//                let contentInfo = ["New state" : "Player Pause"]
//                Globals.convivaVideoAnalytic.reportPlaybackEvent("Pause", withAttributes: contentInfo as [AnyHashable : Any])
//            }
//        }
    }
    
    
    func sendPlayDurationUpdate() {
        if isTrailer == true  {
            return
        }
        
        if let player = player, let id = Globals.loggedInUser?.id {
            
            if let duration = player.currentItem?.duration.seconds {
                
                if duration.isNaN == false
                {
                    DispatchQueue.global().async { [self] in
                        let difference = abs(Int(duration) - Int(player.currentTime().seconds))
                        if difference == 1 || difference == 0 || (difference < 1 && difference > 0){
                            print("----Video Completed----")
                            self.removeFromContinueWatching()
                            return
                        }else{
                            HomeRequest().addContinueWatching(userId: "\(id)", contentId: self.contentId!, td: Int(duration), pd: Int(player.currentTime().seconds), cat_id: self.contentDetail?.content.category_ids?.first ?? "",content_title: (contentDetail?.content.title) ?? "" ) { (added, error) in
                                
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "continueWatchingRefresh"), object: nil, userInfo:nil)
                                
                                print("addContinueWatching added - \(added)")
                                print("addContinueWatching error - \(String(describing: error))")
                            }
                        }
                    }
                }
            }
        }
    }
    
    
    func removeFromContinueWatching(){
        if let userId = Globals.loggedInUser?.id, let id = self.contentId {
            
            HomeRequest().clearContinueWatchList(userId: "\(userId)", contentId: id, cat_id: self.contentDetail?.content.category_ids?.first ?? "", completion: { response, message in
                
                if response == true {
                    print("----Video remove from CW----")
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "continueWatchingRefresh"), object: nil, userInfo:nil)
                    
                    
                }else{
                    
                }
            })
        }
        
    }
    
    
    @IBAction func btnSeasonSelector(_ sender: Any) {
        if ( isSeekBarSet ) {
            removeOptionsTimer()
            self.tapGestre.isEnabled = false
            self.seasionSelectorView.isHidden = false
            self.seasionCollectionView.reloadData()
            
            playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
            bottomPlayerOptions.isHidden = true
            lowerBottonPlayerOptions.isHidden = true
            // liveUserStackView.isHidden = true
            middlePlayerOption.isHidden = true
            
            self.player!.pause()
            
            if let session = self.sessionDetail {
                playButton.setImage(UIImage(named: "ic_play"), for: .normal)
                self.player!.pause()
                
                if var itemSession = session.child?.map({$0.title}) {
                    itemSession = itemSession.map{$0.uppercased()}
                    let seasions = CustomSegmentedControl(frame: self.seasoinSelectorTopBar.bounds, buttonTitle: itemSession)
                    seasions.delegate = self
                    seasions.removeFromSuperview()
                    self.seasoinSelectorTopBar.addSubview(seasions)
                    
                    if let item = session.child?.first {
                        self.episodeFilters.removeAll()
                        self.episodeFilters.append(contentsOf: item.episode_arrays)
                        DispatchQueue.main.async {
                            self.seasonEpisodes.removeAll()
                            self.seasonEpisodesFiltered.removeAll()
                            self.OffSetCount = 0
                            self.MaxCount = 10
                            self.isLoading = false
                            self.getEpisodesforSeason(id: item.id)
                        }
                    }
                }
            }
        }
    }
    func playNextEpisode(){
        if self.isTrailer == true {
            return
        }
        DispatchQueue.main.async {
            if self.episode?.season_id == nil || self.episode?.season_id == "" {
                if let detail = self.sessionDetail {
                    let index = detail.child?.firstIndex(where: {$0.id == self.contentInfo?.season_id})
                    if let season = detail.child?[index ?? 0] {
                        self.getEpisodesforSeasonNew(id: season.id)
                    }
                }
            }
            else {
                self.getEpisodesforSeasonNew(id: self.episode?.season_id ?? "")
            }
            
            //            if let detail = self.sessionDetail {
            //                let index = detail.child?.firstIndex(where: {$0.id == self.contentInfo?.season_id})
            //                if let season = detail.child?[index ?? 0] {
            //                    if self.newSeasonEpisodes.count == 0{
            //                        self.getEpisodesforSeasonNew(id: season.id)
            //                    }else{
            //                        let indices = self.newSeasonEpisodesFiltered.firstIndex { (item) -> Bool in
            //                            return item.id == self.episode?.id
            //                        }
            //                        if (indices ?? -1) + 1 == self.newSeasonEpisodesFiltered.count-1{
            //                            self.nextButton.isHidden = true
            //                        }
            //                        if indices ?? -1 < self.newSeasonEpisodesFiltered.count-1{
            //                            DispatchQueue.main.async {
            //
            //                                if let controller = self.viewController as? ContentDetailViewController {
            //                                    controller.episodeSelected(episode: self.newSeasonEpisodesFiltered[(indices ?? -1)+1])
            //                                }
            //
            //                            }
            //                        }
            //                    }
            //                }
            //            }
        }
    }
    func getEpisodesforSeasonNew(id : String) {
        
        if Network.reachability?.status == .unreachable
        {
            //            self.isLoading = false
            //            self.bufferringIndicator.stopAnimating()
            return
        }
        
        //        self.bufferringIndicator.startAnimating()
        if self.newSeasonEpisodes.count > 0 {
            self.newSeasonEpisodes.removeAll()
        }
        if self.newSeasonEpisodesFiltered.count > 0 {
            self.newSeasonEpisodesFiltered.removeAll()
        }
        //        self.seasionCollectionView.reloadData()
        
        DispatchQueue.global().async {
            HomeRequest().getEpisodesForSeason(seasonId: id, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)") { response, error in
                
                if let res = response as? ModelSeasonEpisodes {
                    
                    if (res.content.count > 0)
                    {
                        // Sort episodes by episode_number
                        let sortedEpisodes = res.content.sorted { (episode1, episode2) -> Bool in
                            guard let num1 = Int(episode1.episode_number.dropFirst()),
                                  let num2 = Int(episode2.episode_number.dropFirst()) else {
                                return false
                            }
                            return num1 < num2
                        }
                        
                        // Select the first episode after sorting
                        
                        self.videoNewContentDetail = nil
                        let newElementsCount = sortedEpisodes.count
                        
                        // Check if there is enough capacity in the arrays
                        if self.newSeasonEpisodes.capacity < self.newSeasonEpisodes.count + newElementsCount {
                            self.newSeasonEpisodes.reserveCapacity(self.newSeasonEpisodes.count + newElementsCount)
                        }
                        
                        if self.newSeasonEpisodesFiltered.capacity < self.newSeasonEpisodesFiltered.count + newElementsCount {
                            self.newSeasonEpisodesFiltered.reserveCapacity(self.newSeasonEpisodesFiltered.count + newElementsCount)
                        }
                        
                        
                        self.newSeasonEpisodes.append(contentsOf: sortedEpisodes)
                        self.newSeasonEpisodesFiltered.append(contentsOf: sortedEpisodes)
                        
                        //                        if ( self.firstEpisodeLoaded == false ) {
                        //                            self.firstEpisodeLoaded = true
                        // Find the index of the current episode in self.newSeasonEpisodesFiltered
                        if let currentEpisodeID = self.episode?.id,
                           let indices = self.newSeasonEpisodesFiltered.firstIndex(where: { $0.id == currentEpisodeID }) {
                            
                            // Check if the current episode is the second last episode
                            if indices == self.newSeasonEpisodesFiltered.count - 2 {
                                // If it is, hide the nextButton
                                DispatchQueue.main.async {
                                    self.nextButton.isHidden = true
                                }
                            }
                            
                            // Calculate the index of the next episode
                            let nextIndex = min(indices + 1, self.newSeasonEpisodesFiltered.count - 1)
                            
                            // Find the next non-ad episode
                            var nextNonAdIndex = nextIndex
                            while nextNonAdIndex < self.newSeasonEpisodesFiltered.count &&
                                    self.newSeasonEpisodesFiltered[nextNonAdIndex].is_ad == "1" {
                                nextNonAdIndex += 1
                            }
                            
                            // Execute code based on the next episode
                            DispatchQueue.main.async {
                                if let controller = self.viewController as? ContentDetailViewController {
                                    if Globals.isSubscribe {
                                        controller.episodeSelected(episode: self.newSeasonEpisodesFiltered[nextNonAdIndex])
                                        self.isNextButtonPressed = false
                                    } else {
                                        let nextEpisode = self.newSeasonEpisodesFiltered[nextNonAdIndex]
                                        if nextEpisode.access_type.lowercased() == "paid" {
                                            self.stopPlayer()
                                            self.playerEndPlay()
                                            self.isNextButtonPressed = true
                                            self.subscribeView.isHidden = false
                                            self.vwPlayer.bringSubviewToFront(self.subscribeView)
                                        } else if nextEpisode.access_type.lowercased() == "free" {
                                            controller.episodeSelected(episode: nextEpisode)
                                            self.isNextButtonPressed = false
                                        } else {
                                            self.isNextButtonPressed = true
                                        }
                                    }
                                }
                            }
                        }
                        
                        
                        
                        //                        }
                    }
                    else {}
                }
                else {}
            }
        }
    }
    
    func getEpisodesforSeason(id : String) {
        
        if Network.reachability?.status == .unreachable
        {
            self.isLoading = false
            self.bufferringIndicator.stopAnimating()
            return
        }
        
        self.bufferringIndicator.startAnimating()
        self.seasonEpisodes.removeAll()
        self.seasonEpisodesFiltered.removeAll()
        self.seasionCollectionView.reloadData()
        
        DispatchQueue.global().async {
            HomeRequest().getEpisodesForSeason(seasonId: id, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)") { response, error in
                
                if let res = response as? ModelSeasonEpisodes {
                    
                    if (res.content.count > 0)
                    {
                        self.seasonEpisodes.append(contentsOf: res.content)
                        self.seasonEpisodesFiltered.append(contentsOf: res.content)
                        
                        
                        if ( res.content.count >= self.MaxCount ) {
                            self.isLoading = false
                        }
                        else {
                            self.isLoading = true
                        }
                        
                        DispatchQueue.main.async {
                            // self.bgNoContent.isHidden = true
                            self.bufferringIndicator.stopAnimating()
                            
                            // self.tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
                            self.seasionCollectionView.reloadSections(IndexSet(integer: 0))
                        }
                    }
                    else {
                        self.isLoading = true
                        DispatchQueue.main.async {
                            //   self.activityIndicator.stopAnimating()
                            
                            if self.seasonEpisodes.count == 0
                            {
                                //self.bgNoContent.isHidden = false
                            }
                            self.seasionCollectionView.reloadSections(IndexSet(integer: 0))
                        }
                    }
                }
                else {
                    self.isLoading = true
                    DispatchQueue.main.async {
                        // self.activityIndicator.stopAnimating()
                        
                        if self.seasonEpisodes.count == 0
                        {
                            //self.bgNoContent.isHidden = false
                        }
                        self.seasionCollectionView.reloadSections(IndexSet(integer: 0))
                    }
                }
            }
        }
    }
    
    @IBAction func switchPiP(button : UIButton) {
        
//        do {
//            if let picture = pipController, AVPictureInPictureController.isPictureInPictureSupported() {
//                if picture.isPictureInPictureActive {
//                    try picture.stopPictureInPicture()
//                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pipChangeHandlerNotification"), object: nil, userInfo: ["value": false])
//                } else {
//                    try picture.startPictureInPicture()
//                    picture.requiresLinearPlayback = false
//                    picture.setValue(1, forKey: "requiresLinearPlayback")
//                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pipChangeHandlerNotification"), object: nil, userInfo: ["value": true])
//                }
//            }
//        } catch {
//            print("Error handling Picture in Picture: \(error.localizedDescription)")
//        }
        if pipController == nil{
            if let playerLayer = avPlayerLayer {
                pipController = AVPictureInPictureController(playerLayer: playerLayer)
                pipController?.delegate = self
                print("player Init")
            }
            return
        }
               
        do {
               if let picture = pipController, AVPictureInPictureController.isPictureInPictureSupported() {
                   print("PiP is supported and pipController is not nil.")
                   if picture.isPictureInPictureActive {
                       print("PiP is active. Stopping PiP.")
                       try picture.stopPictureInPicture()
                       NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pipChangeHandlerNotification"), object: nil, userInfo: ["value": false])
                       print("PiP stopped.")
                   } else {
                       print("PiP is not active. Starting PiP.")
                       try picture.startPictureInPicture()
                       picture.requiresLinearPlayback = false
                       picture.setValue(1, forKey: "requiresLinearPlayback")
                       NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pipChangeHandlerNotification"), object: nil, userInfo: ["value": true])
                       print("PiP started.")
                   }
               } else {
                   print("PiP is either not supported or pipController is nil.")
               }
           } catch {
               print("Error handling Picture in Picture: \(error.localizedDescription)")
           }
        
        
        
    }
    
    @IBAction func playerSettings(button: UIButton) {
        
        if self.subscribeView.isHidden == false {
            return
        }
        print("playerSettings")
        //        if ( isSeekBarSet ) {
        removeOptionsTimer()
        self.tapGestre.isEnabled = false
        self.playerSettingsView.isHidden = false
        self.playerSettingsTableView.reloadData()
        playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
        bottomPlayerOptions.isHidden = true
        lowerBottonPlayerOptions.isHidden = true
        // liveUserStackView.isHidden = true
        middlePlayerOption.isHidden = true
        
        self.player!.pause()
        //        }
    }
    
    @IBAction func playerSeekBarUpdate(slider: UISlider) {
        
        
        
        self.imgThumnail.isHidden = true
        
        print("playerSeekBarUpdate - ", slider.value)
        if !isAdPlayback {
            restartOptionsTimer()
            
            var seekToPosition = CMTimeGetSeconds(self.player?.currentItem?.duration ?? CMTime(value: 0, timescale: 0))
            seekToPosition = seekToPosition * Float64(slider.value)
            
            let cmTime = CMTimeMake(value: Int64(slider.value), timescale: 1)
            self.player?.pause()
            
            
            self.player?.seek(to: cmTime, toleranceBefore: CMTime.zero, toleranceAfter: .zero, completionHandler: { (isFinished:Bool) in
                
               // Globals.convivaVideoAnalytic.reportPlaybackMetric(CIS_SSDK_PLAYBACK_METRIC_SEEK_STARTED, value: seekToPosition * 1000)
                
                
                self.player?.play()
                if isFinished == true {
                    
                   // Globals.convivaVideoAnalytic.reportPlaybackMetric(CIS_SSDK_PLAYBACK_METRIC_SEEK_ENDED, value: seekToPosition * 1000)
                }
                //self.player?.play()
                
            })
        }
    }
    
    @objc private func onTapToSlide() {
        self.isThumbSeek = true
        
        if self.sliderSeekbar.isTracking == true {
            self.setThumnailToImage()
            self.scribingAndPositioning(show: true)
        } else {
            guard let duration = self.player?.currentItem?.duration else { return }
            let value = Float64(self.sliderSeekbar.value) * CMTimeGetSeconds(duration)
            if value.isNaN == false {
                let seekTime = CMTime(seconds: value, preferredTimescale: 1)
                self.player?.seek(to: seekTime, completionHandler: { [weak self] completed in
                    guard let self = self else { return }
                    if completed {
                        self.isThumbSeek = false
                        self.scribingAndPositioning(show: false)
                    }
                })
            }
        }
    }
    @IBAction func volumeUpdate(slider: UISlider) {
        if self.subscribeView.isHidden == false {
            return
        }
        print("volumeUpdate - ", slider.value)
        restartOptionsTimer()
        self.player?.volume = slider.value
        if ( slider.value < 0.01 ) {
            self.player?.isMuted = false
        }
        else {
            self.player?.isMuted = true
        }
        // switchPlayerMute()
        if let p = player {
            
            if ( p.isMuted ) {
                p.isMuted = false
                
                speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
                speakerButtonSmall.setImage(UIImage(named: "ic_speaker"), for: .normal)
                
            }
            else {
                p.isMuted = true
                
                speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
                speakerButtonSmall.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
                
            }
        }
    }
    
    
    @IBAction func switchSpeaker(button : UIButton) {
        
        restartOptionsTimer()
        self.switchPlayerMute()
    }
    
    func switchPlayerMute() {
        
        if let p = player {
            
            if ( p.isMuted ) {
                p.isMuted = false
                //                self.sliderVolume.value = Float(lastVolume)
                speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
                speakerButtonSmall.setImage(UIImage(named: "ic_speaker"), for: .normal)
                
            }
            else {
                p.isMuted = true
                //                lastVolume = Double(self.sliderVolume.value)
                //
                //                self.sliderVolume.value = 0
                speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
                speakerButtonSmall.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
                
            }
        }
    }
    
    @IBAction func btnSelectVideoQuality(_ sender: Any) {
        selectedSetting = 0
        DispatchQueue.main.async {
            self.playerSettingsTableView.reloadData()
            self.playerSettingsTableView.reloadSections(IndexSet(integer: 0), with: .automatic)
            self.btn_SelectVideoQuality.tintColor = .white
            self.btn_SelectVideoSpeed.tintColor = .lightGray
            self.btnSelectAudio.tintColor = .lightGray
            
        }
    }
    
    @IBAction func btnSelectVideoSpeed(_ sender: Any) {
        selectedSetting = 1
        DispatchQueue.main.async {
            self.playerSettingsTableView.reloadData()
            self.playerSettingsTableView.reloadSections(IndexSet(integer: 0), with: .automatic)
            
            
            self.btn_SelectVideoQuality.tintColor = .lightGray
            self.btn_SelectVideoSpeed.tintColor = .white
            self.btnSelectAudio.tintColor = .lightGray
            
            
            
            
        }
    }
    @IBAction func btnAudioSetting(_ sender: Any) {
        selectedSetting = 2
        DispatchQueue.main.async {
            self.playerSettingsTableView.reloadData()
            self.playerSettingsTableView.reloadSections(IndexSet(integer: 0), with: .automatic)
            self.btn_SelectVideoQuality.tintColor = .lightGray
            self.btn_SelectVideoSpeed.tintColor = .lightGray
            
            self.btnSelectAudio.tintColor = .white
            
        }
    }
    
    func getPayerSettingPrefrence(){
        if let videoQualityData = UserDefaults.standard.data(forKey: "playerVideoSetting") {
            let decoder = JSONDecoder()
            if let decodedVideoStruct = try? decoder.decode(playerVideoSetting.self, from: videoQualityData) {
                // Use the decoded struct
                print(decodedVideoStruct)
                selectedVideoData = [IndexPath(row: decodedVideoStruct.v_quality_index, section: 0)]
            }
        }
        
        if let speedData = UserDefaults.standard.data(forKey: "playerSpeedSetting") {
            let decoder = JSONDecoder()
            if let decodedSpeedStruct = try? decoder.decode(playerSpeedSetting.self, from: speedData) {
                // Use the decoded struct
                print(decodedSpeedStruct)
                selectedSpeedData = [IndexPath(row: decodedSpeedStruct.v_speed_index, section: 0)]
                
            }
        }
        
        if let audioData = UserDefaults.standard.data(forKey: "playerAudioSetting") {
            let decoder = JSONDecoder()
            if let decodedAudioStruct = try? decoder.decode(playerAudioSetting.self, from: audioData) {
                print(decodedAudioStruct)
                selectedAudioData = [IndexPath(row: decodedAudioStruct.a_index, section: 0)]
            }
        }
    }
    
    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        if pictureInPictureController.isPictureInPictureActive {
            print("PIP Status Active")
            // Picture-in-Picture mode is active
            // Handle the change accordingly
        } else {
            print("PIP Status Not Active")
            
            // Picture-in-Picture mode is not active
            // Handle the change accordingly
        }
    }
    func playerViewControllerDidStopPictureInPicture(_ playerViewController: AVPlayerViewController) {
        print("Perform actions after exiting PiP mode")
        
        // Perform actions after exiting PiP mode
        // Example: Transition to full-screen player interface
    }
    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print("pictureInPictureControllerWillStopPictureInPicture")
        
    }
    
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print("Present your full-screen player interface")
        
        
        // Present your full-screen player interface
        // Example: push or present a new view controller with your player in full-screen mode
    }
    
    private func playerViewController(_ playerViewController: AVPlayerViewController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        
        print("restoreUserInterfaceForPictureInPictureStopWithCompletionHandler")
        let currentviewController = parentViewController().navigationController?.visibleViewController
        
        if currentviewController != playerViewController{
            
            currentviewController?.present(playerViewController, animated: true, completion: nil)
            
        }
    }
    
    private func downlodThumnailImage() {
        if let url = URL(string: self.spriteImageUrl) {
            let urlRequest = URLRequest(url: url)
            URLSession.shared.dataTask(with: urlRequest) { data, response, error in
                DispatchQueue.main.async {
                    if let data = data {
                        print("Image is Downloaded")
                        self.sliderSeekbar.isHidden = false
                        self.forwardButton.isHidden = false
                        self.backwardButton.isHidden = false
                        //                            self.nextButton.isHidden = false
                        self.sliderVolume.isHidden = false
                        
                        self.thumanilImage = UIImage(data: data)
                        self.imgThumnail.image = self.thumanilImage
                    }
                }
            }.resume()
        }
    }
    
    private func scribingAndPositioning(show : Bool) {
        
        let trackRec = self.sliderSeekbar.trackRect(forBounds: self.sliderSeekbar.bounds)
        let thumbRect = self.sliderSeekbar.thumbRect(forBounds: self.sliderSeekbar.bounds, trackRect: trackRec, value: self.sliderSeekbar.value)
        if show == true {
            self.imgThumnail.isHidden = false
            
            let x = thumbRect.origin.x + self.sliderSeekbar.frame.origin.x + 30
            let y = self.lowerBottonPlayerOptions.frame.origin.y - 45
            self.imgThumnail.center = CGPoint(x: x, y: y)
        } else {
            self.imgThumnail.isHidden = true
        }
    }
    
    private func setThumnailToImage() {
        DispatchQueue.main.async {
            if let duration = self.player?.currentItem?.duration {
                let value = Float64(self.sliderSeekbar.value)
                //                * CMTimeGetSeconds(duration)
                self.setSpriteImage(position: value * 1000)
            }
        }
    }
    
    private var isThumbSeek : Bool = false
    
    
    private func setSpriteImage(position : Double)  {
        if let thumanilImage = thumanilImage {
            let interval = 5 * 1000
            // let row = 29
            let coulmn = 10
            let height = 127
            let width = 224
            
            var x = 0
            var y = 0
            
            
            let square = Int(position) / interval
            y = square / coulmn  // 0  //6
            x = square % coulmn //0    // 0
            
            UIGraphicsBeginImageContext(CGSize(width: width, height: height))
            let xCrop = CGFloat(x) * CGFloat(width) * thumanilImage.scale
            let yCrop = CGFloat(y) * CGFloat(height) * thumanilImage.scale
            
            let wCrop = CGFloat(width) * thumanilImage.scale
            let hCrop = CGFloat(height) * thumanilImage.scale
            
            if let croppedImage = self.thumanilImage?.cgImage?.cropping(to: CGRect.init(x: xCrop, y: yCrop, width: wCrop, height: hCrop)) {
                let newImage  = UIImage.init(cgImage: croppedImage)
                self.imgThumnail.image = newImage
            }
            UIGraphicsEndImageContext()
        }
    }
    
    
    
}

//extension VideoPlayer : IMAAdsLoaderDelegate, IMAAdsManagerDelegate {
//    func adsLoader(_ loader: IMAAdsLoader, adsLoadedWith adsLoadedData: IMAAdsLoadedData) {
//        // Grab the instance of the IMAAdsManager and set ourselves as the delegate.
//        adsManager = adsLoadedData.adsManager
//        adsManager!.delegate = self
//        // Create ads rendering settings to tell the SDK to use the in-app browser.
//        let adsRenderingSettings = IMAAdsRenderingSettings()
//        adsRenderingSettings.linkOpenerPresentingController = self.viewController
//        // Initialize the ads manager.
//        adsManager!.initialize(with: adsRenderingSettings)
//
//        self.middlePlayerOption.isHidden = true
//        self.bottomPlayerOptions.isHidden = true
//        self.lowerBottonPlayerOptions.isHidden = true
//
//        //        self.sliderSeekbar.isHidden = true
//        //        self.forwardButton.isHidden = true
//        //        self.backwardButton.isHidden = true
//        //        self.playButton.isHidden = true
//    }
//
////    func adsLoader(_ loader: IMAAdsLoader, failedWith adErrorData: IMAAdLoadingErrorData) {
////        // Something went wrong loading ads. Log the error and play the content.
////        print("Error loading ads: \(String(describing: adErrorData.adError.message))")
////        isAdPlayback = false
////        self.middlePlayerOption.isHidden = false
////        self.bottomPlayerOptions.isHidden = false
////        self.lowerBottonPlayerOptions.isHidden = false
////        //        self.sliderSeekbar.isHidden = false
////        //        self.forwardButton.isHidden = false
////        //        self.backwardButton.isHidden = false
////        //        self.playButton.isHidden = false
////        playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
////        self.player!.play()
////    }
//
//    // MARK: AdsManager Delegates
//
////    func adsManager(_ adsManager: IMAAdsManager, didReceive event: IMAAdEvent) {
////        print("AdsManager event \(event.typeString)")
////        switch event.type {
////        case IMAAdEventType.LOADED:
////
////            if pipController == nil
////                || !pipController!.isPictureInPictureActive
////            {
////                adsManager.start()
////            }
////            break
////        case IMAAdEventType.PAUSE:
////            playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
////            break
////        case IMAAdEventType.RESUME:
////            playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
////
////            break
////        case IMAAdEventType.TAPPED:
////            //          self.fullScreenVideo(button: nil)
////            self.adsManager!.resume()
////            self.player?.isMuted = false
////
////            if ( optionsBg.isHidden ) {
////                showItems()
////            }
////            else {
////                hideItems()
////            }
////            break
////        case IMAAdEventType.COMPLETE:
////            self.middlePlayerOption.isHidden = false
////            self.bottomPlayerOptions.isHidden = false
////            self.lowerBottonPlayerOptions.isHidden = false
////
////            //          self.sliderSeekbar.isHidden = false
////            //          self.forwardButton.isHidden = false
////            //          self.backwardButton.isHidden = false
////            //          self.playButton.isHidden = false
////
////            if UIApplication.shared.statusBarOrientation.isPortrait {
////                self.sliderSeekbar.isHidden = true
////                self.sliderVolume.isHidden = true
////                self.speakerButton.isHidden = true
////
////            } else {
////                self.sliderSeekbar.isHidden = false
////                self.sliderVolume.isHidden = false
////                self.speakerButton.isHidden = false
////            }
////
////            break
////        case IMAAdEventType.STARTED:
////            self.middlePlayerOption.isHidden = true
////            self.bottomPlayerOptions.isHidden = true
////            self.lowerBottonPlayerOptions.isHidden = true
////
////            //          self.sliderSeekbar.isHidden = true
////            //          self.forwardButton.isHidden = true
////            //          self.backwardButton.isHidden = true
////            //          self.playButton.isHidden = true
////            break
////        default:
////            break
////        }
////    }
//    //    func adsManager(_ adsManager: IMAAdsManager!, didReceive error: IMAAdError!) {
//
////    func adsManager(_ adsManager: IMAAdsManager, didReceive error: IMAAdError) {
////        // Something went wrong with the ads manager after ads were loaded. Log the error and play the
////        // content.
////        print("AdsManager error: \(String(describing: error.message))")
////        isAdPlayback = false
////        playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
////        self.player!.play()
////    }
//
////    func adsManagerDidRequestContentPause(_ adsManager: IMAAdsManager) {
////        // The SDK is going to play ads, so pause the content.
////        isAdPlayback = true
////        playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
////        self.player!.pause()
////
////        playerControlsExceptBack.forEach { view in
////            view.alpha = 0
////        }
////    }
//
////    func adsManagerDidRequestContentResume(_ adsManager: IMAAdsManager) {
////        // The SDK is done playing ads (at least for now), so resume the content.
////        isAdPlayback = false
////        playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
////        self.player!.play()
////        self.player?.isMuted = true
////        speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
////        speakerButtonSmall.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
////        delegate?.hideButton(isHide: true)
////
////        playerControlsExceptBack.forEach { view in
////            view.alpha = 1
////        }
////    }
//
//}

extension VideoPlayer : UIGestureRecognizerDelegate {
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive event: UIEvent) -> Bool {
        print("shouldReceive event - \(event)")
        return true
    }
}

extension VideoPlayer: CustomSegmentedControlDelegate {
    
    func change(to index: Int) {
        print("change - \(index)")
        selectedSetting = index
        if !seasionSelectorView.isHidden {
            DispatchQueue.main.async {
                if let detail = self.sessionDetail {
                    if let season = detail.child?[index] {
                        self.getEpisodesforSeason(id: season.id)
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "seasonChanged"), object: nil, userInfo: ["value": season.id, "index": index])
                        
                        //seasonChanged
                    }
                }
                self.seasionCollectionView.reloadData()
                self.seasionCollectionView.reloadSections(IndexSet(integer: 0))
            }
        } else {
            DispatchQueue.main.async {
                self.playerSettingsTableView.reloadData()
                self.playerSettingsTableView.reloadSections(IndexSet(integer: 0), with: .automatic)
            }
        }
    }
    
    func getStreamURL(cat_id: String, completion: @escaping (String?)->()) {
        HomeRequest().getStreamData(catId: cat_id) { objResponses in
            guard let objResponse = objResponses else { return }
            if let res = objResponse as? ModelStreamResult {
                completion(res.url)
            }
        }
    }
}

extension VideoPlayer : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        self.getPayerSettingPrefrence()
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch selectedSetting {
        case 0:
            return playerSettingOptions.video.count
        case 1:
            return playbacklSpeed.count
            
        case 2:
            return playerSettingOptions.audio.count // playerSettingOptions.text.count
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if let cell = tableView.dequeueReusableCell(withIdentifier: "PlayerSettingsCell", for: indexPath) as? PlayerSettingsCell {
            //            cell.bgView.backgroundColor = .clear
            //            cell.btnSelectedItem.isHidden = true
            cell.selectedSetting = selectedSetting
            
            
            var item : PlayerSettingOption.PlayerSettingOptionItem?
            switch selectedSetting {
            case 0:
                item = playerSettingOptions.video[indexPath.row]
                
                if selectedVideoData.contains(indexPath){
                    // cell.backgroundColor = .red
                    cell.bgView.backgroundColor = .gray
                    cell.btnSelectedItem.isHidden = false
                }else{
                    // cell.backgroundColor = .clear
                    cell.bgView.backgroundColor = .clear
                    cell.btnSelectedItem.isHidden = true
                }
                //                case 1:
                //                    item = playerSettingOptions.audio[indexPath.row]
                
            case 2:
                //item = playerSettingOptions.text[indexPath.row]
                item = playerSettingOptions.audio[indexPath.row]
                if selectedAudioData.contains(indexPath){
                    cell.bgView.backgroundColor = .gray
                    cell.btnSelectedItem.isHidden = false
                }else{
                    // cell.backgroundColor = .clear
                    cell.bgView.backgroundColor = .clear
                    cell.btnSelectedItem.isHidden = true
                }
                
                
            default:
                item = nil
            }
            print("item",item)
            if selectedSetting == 1{
                
                cell.labelName.text = playbacklSpeed[indexPath.row]
                if selectedSpeedData.contains(indexPath){
                    cell.bgView.backgroundColor = .gray
                    cell.btnSelectedItem.isHidden = false
                }else{
                    // cell.backgroundColor = .clear
                    cell.bgView.backgroundColor = .clear
                    cell.btnSelectedItem.isHidden = true
                }
                
                
            } else{
                if let i = item {
                    
                    cell.labelName.text = i.name
                    print("Globals.selectedVideoQuality?.0",Globals.selectedVideoQuality?.0 )
                    print("indexPath.row",indexPath.row)
                    if selectedSetting == 0 {
                        //                        if indexPath.row == Globals.selectedVideoQuality?.0 {
                        //                            cell.button.setImage(UIImage(systemName: "circle.fill"), for: .normal)
                        //                            cell.bgView.backgroundColor = .gray
                        //                            cell.btnSelectedItem.isHidden = false
                        //                        } else {
                        //                                cell.button.setImage(UIImage(systemName: "circle"), for: .normal)
                        //                                cell.contentView.backgroundColor = .clear
                        //                                cell.bgView.backgroundColor = .clear
                        //                                cell.btnSelectedItem.isHidden = true
                        //                            }
                    }
                } else if selectedSetting == 2 {
                    //                        if indexPath.row == Globals.selectedAudio?.0 {
                    //                            cell.button.setImage(UIImage(systemName: "circle.fill"), for: .normal)
                    //                            cell.bgView.backgroundColor = .gray
                    //                            cell.btnSelectedItem.isHidden = false
                    //                        } else {
                    //                                cell.button.setImage(UIImage(systemName: "circle"), for: .normal)
                    //                                cell.contentView.backgroundColor = .clear
                    //                                cell.bgView.backgroundColor = .clear
                    //                                cell.btnSelectedItem.isHidden = true
                    //                        }
                }
            }
            
            
            let bgColorView = UIView()
            bgColorView.backgroundColor = UIColor.clear
            cell.selectedBackgroundView = bgColorView
            return cell
        }
        return UITableViewCell(style: .default, reuseIdentifier: nil)
    }
    
    
    
    //    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
    //        let cell = tableView.dequeueReusableCell(withIdentifier: "PlayerSettingsCell", for: indexPath) as? PlayerSettingsCell
    //
    //        if let videoQualityData = UserDefaults.standard.data(forKey: "playerVideoSetting") {
    //            let decoder = JSONDecoder()
    //            if let decodedVideoStruct = try? decoder.decode(playerVideoSetting.self, from: videoQualityData) {
    //                // Use the decoded struct
    //                print(decodedVideoStruct)
    //                if selectedSetting == 0 {
    //                    if indexPath.row == decodedVideoStruct.v_quality_index {
    //                        cell?.backgroundColor = UIColor.red
    //                    }else{
    //                        cell?.backgroundColor = UIColor.clear
    //
    //                    }
    //
    //                }
    //            }
    //        }
    //
    //        if let speedData = UserDefaults.standard.data(forKey: "playerSpeedSetting") {
    //            let decoder = JSONDecoder()
    //            if let decodedSpeedStruct = try? decoder.decode(playerSpeedSetting.self, from: speedData) {
    //                // Use the decoded struct
    //                print(decodedSpeedStruct)
    //                if selectedSetting == 1 {
    //                    if indexPath.row == decodedSpeedStruct.v_speed_index {
    //                        cell?.backgroundColor = UIColor.red
    //                    }else{
    //                        cell?.backgroundColor = UIColor.clear
    //
    //                    }
    //                }
    //
    //            }
    //        }
    //
    //        if let audioData = UserDefaults.standard.data(forKey: "playerAudioSetting") {
    //            let decoder = JSONDecoder()
    //            if let decodedAudioStruct = try? decoder.decode(playerAudioSetting.self, from: audioData) {
    //                // Use the decoded struct
    //                print(decodedAudioStruct)
    //                if selectedSetting == 2 {
    //                    if indexPath.row == decodedAudioStruct.a_index {
    //                        cell?.backgroundColor = UIColor.red
    //                    }else{
    //                        cell?.backgroundColor = UIColor.clear
    //
    //                    }
    //                }
    //            }
    //        }
    //
    //
    //
    ////        if VideoPlayer.coloredIndexPaths.contains(indexPath) {
    ////           // cell?.backgroundColor = UIColor.red // Set the desired color
    ////         //   cell?.bgView.backgroundColor = .gray
    ////            cell?.btnSelectedItem.isHidden = false
    ////        } else {
    ////           // cell?.bgView.backgroundColor = .clear
    ////            cell?.btnSelectedItem.isHidden = true
    ////
    ////        }
    //    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PlayerSettingsCell", for: indexPath) as? PlayerSettingsCell
        
        
        var item : PlayerSettingOption.PlayerSettingOptionItem?
        switch selectedSetting {
        case 0:
            item = playerSettingOptions.video[indexPath.row]
            let newArr = item?.name.components(separatedBy:",")
            Globals.selectedVideoQuality = (indexPath.row, item?.value, "true")
            let selectedVideo = playerVideoSetting(v_quality_index: indexPath.row, v_quality_value: item?.value ?? "")
            let encoder = JSONEncoder()
            if let encodedData = try? encoder.encode(selectedVideo) {
                UserDefaults.standard.set(encodedData, forKey: "playerVideoSetting")
            }
            
            
        case 2:
            item = playerSettingOptions.audio[indexPath.row]
            Globals.selectedAudio = (indexPath.row, item?.name, "true")
            
            let selectedAudio = playerAudioSetting(a_index: indexPath.row, a_value: item?.name ?? "")
            let encoder = JSONEncoder()
            if let encodedData = try? encoder.encode(selectedAudio) {
                UserDefaults.standard.set(encodedData, forKey: "playerAudioSetting")
            }
            
            
        default:
            item = nil
        }
        
        
        if selectedSetting == 1{
            
            let playbakSped = playbacklSpeed[indexPath.row]
            let updatedSpeed = playbakSped.replacingOccurrences(of: "x", with: "")
            let speed = Float(updatedSpeed)
            print("speed",speed)
            Globals.selectedVideoSpeed = (indexPath.row, "\(String(describing: speed ?? 0.0))", "true")
            
            let selectedVideoSpeed = playerSpeedSetting(v_speed_index: indexPath.row, v_speed_value: item?.name ?? "")
            let encoder = JSONEncoder()
            if let encodedData = try? encoder.encode(selectedVideoSpeed) {
                UserDefaults.standard.set(encodedData, forKey: "playerSpeedSetting")
            }
            
        }
        
        //self.playerSettingsView.isHidden = true
        self.restartOptionsTimer()
        tableView.reloadData()
        //self.tapGestre.isEnabled = true
    }
}

extension VideoPlayer {
    func setUpLiveCount() {
        liveUserStackView.isHidden = false
        liveEyeImageView.image = liveEyeImageView.image?.withRenderingMode(.alwaysTemplate)
        liveEyeImageView.tintColor = UIColor(hex: 0xFFFFFF, alpha: 0.3)
        
        liveUserCountLabel.text = "3L"
        liveUserCountLabel.font = UIFont(name: "GothamHTF-Medium", size: 10)
        liveUserCountLabel.textColor = UIColor(hex: 0xFFFFFF, alpha: 0.3)
        
        liveTextPaddingLabel.text = "Live"
        liveTextPaddingLabel.textColor = UIColor(hex: 0xFFFFFF)
        liveTextPaddingLabel.font = UIFont(name: "GothamHTF-Medium", size: 10)
        liveTextPaddingLabel.backgroundColor = UIColor(hex: 0xFB333D)
    }
}


extension VideoPlayer : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.seasonEpisodesFiltered.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SeasionSelectorCell", for: indexPath) as? SeasionSelectorCell
        
        //        @IBOutlet weak var imagePremium : UIImageView!
        //        @IBOutlet weak var imagePremiumFree: UIImageView!
        //        @IBOutlet weak var labelDuration : UILabel!
        //        @IBOutlet weak var labelDescription : UILabel!
        
        
        //  cell.viewController = self.viewController
        let episode = self.seasonEpisodesFiltered[indexPath.row]
        cell?.lableTitle.text = "\(episode.episode_number): \(episode.title)"
        cell?.labelDescription.text = episode.des
        cell?.labelDuration.text = episode.duration
        if Network.reachability?.status == .unreachable{
            print("Hello")
        }else{
            //            if Globals.isSubscribe != true {
            if ( episode.access_type == "paid" ) {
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
                                cell?.imagePremium.image = uiImage
                            }
                        }
                    }
                    
                    // Resume the task
                    task.resume()
                }
                cell?.imagePremiumFree.isHidden = true
                cell?.imagePremium.isHidden = false
            }
            else {
                cell?.imagePremium.isHidden = true
                cell?.imagePremiumFree.isHidden = false
                cell?.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
            }
            //            }else{
            //                cell?.imagePremium.isHidden = true
            //                cell?.imagePremiumFree.isHidden = true
            //            }
        }
        //        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
        //            cell?.checkWatchlistStatus()
        //        }
        
        if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: episode.layout_thumbs, layout: "rectangle_16x9") {
            
            cell?.imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
        }
        else {
            print("NO imagepath")
        }
        
        return cell ?? UICollectionViewCell()
        
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        if !Globals.isloggedIn && self.seasonEpisodesFiltered[indexPath.row].access_type.lowercased() == "paid" {
            self.stopPlayer()
            self.fullScreenVideo(button: nil)
            self.hideSeasonSelectionView()
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "isFromFullScreen"), object: nil, userInfo: ["isFullScreenVisible": isFullScreen])
            
            // Add a delay of 0.2 seconds before executing the following code
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                let _ = Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
            }
        }else if Globals.isloggedIn && self.seasonEpisodesFiltered[indexPath.row].access_type.lowercased() == "paid" && !Globals.isSubscribe{
            self.stopPlayer()
            self.fullScreenVideo(button: nil)
            self.hideSeasonSelectionView()
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "isFromFullScreen"), object: nil, userInfo: ["isFullScreenVisible": isFullScreen])
            
            // Add a delay of 0.2 seconds before executing the following code
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                let _ = Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
            }
        }else{
            
            if let content =  self.seasonEpisodesFiltered[safe: indexPath.row] {
                if let controller = self.viewController as? ContentDetailViewController {
                    hideSeasonSelectionView()
                    // Assuming self.contentId is of type String
                    let contentId = content.id  // content.id is not optional
                    if let lastEpisode = newSeasonEpisodesFiltered.last, lastEpisode.id == contentId {
                        // Matched and the last object
                        DispatchQueue.main.async {
                            self.nextButton.isHidden = true
                        }
                    } else {
                        DispatchQueue.main.async {
                            self.nextButton.isHidden = false
                        }
                    }
                    if content.is_ad == "1" {
                        guard let ad_Url = URL(string:content.ad_url) else {
                            return
                        }
                        UIApplication.shared.open(ad_Url, options: [:], completionHandler: nil)
                        return
                    }
                    
                    controller.episodeSelected(episode: content)
                }
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        
        print("willDisplay HomeViewController - \(indexPath)")
        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellWidth: CGFloat = 250
        let cellHeight: CGFloat = collectionView.bounds.height
        //        if isPad{
        //            seasionHeight.constant = 350
        //            cellWidth = 350
        //            cellHeight = 400
        //        }else{
        //            cellWidth = 170
        //            cellHeight = 230
        //        }
        
        return CGSize(width: cellWidth, height: cellHeight)
    }
}

