//
//  NewVideoVC.swift
//  altb
//
//  Created by Sandeep Kumar on 10/05/24.
//





//MARK: this is for offline video
import Foundation
import UIKit
//import GoogleCast
import GCDWebServer
import SVGKit
import AVKit
import mobileffmpeg

class NewVideoVC: UIViewController,VideoPlayerDelegate {
    func hideButton(isHide: Bool) {
        backButton.isHidden = isHide
        if self.cat_type == "continue_watching" {
            //            playButton.isHidden = true
            
            if Globals.isSubscribe && Globals.isParentalLockEnabled {
                
                if Globals.loggedInUser?.restriction_level == -1 {                  // All content restrict = -1
                    //                    playButton.isHidden = isHide    
                    if Globals.loggedInUser?.restriction_level == -1 {                  // All content restrict = -1
                            }
                    else if Globals.loggedInUser?.restriction_level == 999 {            // No restrictions = 999
                        print("Hi")
                    }
                    else if (Globals.loggedInUser?.restriction_level ?? 0) < 999            //999 se small ->
                    {
                        if Int(content?.age_group ?? "") == 999 || Int(self.contentDetail?.content.age_group ?? "") == 999{                           // content age group == 999 -> No retriction
                            
                        }
                        else if Int(content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content?.age_group ?? "") == -1 || Int(self.contentDetail?.content.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.contentDetail?.content.age_group ?? "") == -1                      //
                        {
                            //                        playButton.isHidden = isHide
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
    }
    
    func backButtonCalled(isHide: Bool) {
        self.isBackFromFullScreen = isHide
        if self.cat_type == "continue_watching" {
            if isHide {
//                playButton.isHidden = isHide
            }
            else {
//                playButton.isHidden = !isHide
            }
        }
    }
    
    @IBOutlet weak var videoView: VideoPlayer!
    @IBOutlet weak var imageViewThumb : UIImageView!
    @IBOutlet weak var backButton : UIButton!
    var isFrom:String = ""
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
    
    
    @IBOutlet weak var videoTop: NSLayoutConstraint!
    
    @IBOutlet weak var videoBottom: NSLayoutConstraint!
    
    @IBOutlet weak var backLeading: NSLayoutConstraint!
    
    @IBOutlet weak var backTop: NSLayoutConstraint!
    
    
    
    
    
    
    
    
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    

    func playVideoOffline(url: String, contentId: String, content: ModelContentDetail, episode: ModelSeasonEpisode) {
        
        //        print("Playing video offline...")
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [self] in
        
                                if ( self.screenDisappeared == false) {
        
                    //self.videoView.isFullScreen = false
                    self.videoView.commonInit()
                    self.videoView.isFromContinueWatching = true
                    self.videoView.fullScreenVideo(button: UIButton())
                    self.videoView.contentInfo = content
                    self.videoView.episode = episode
                    self.videoView.playVideoWithFileName(url , ctntId: "")
                    self.videoView.setInfo(content: content, episode: episode, isLast: true)
        
                            }
                }
//        self.videoView.isFullScreen = true
//        self.videoView.fullScreenVideo(button: UIButton())
//        self.videoView.playVideoWithFileName(url, ctntId: "")
//        self.videoView.player?.play()
//        let playerUrlAsset = url
//        print(url)
//        let urlAsset = URL(string: playerUrlAsset)
//
//        let asssst = AVAsset(url: urlAsset!)
//        print("ContentDetailViewController      -    \(asssst)")
//        let strongSelf = AVPlayerItem(asset: asssst)
//        // strongSelf.player.replaceCurrentItem(with: strongSelf.playerItem)
//
//
//       player = AVPlayer(playerItem: strongSelf)
////        let playerController = AVPlayerViewController()
//        playerController.player = player
//        self.addChild(playerController)
//
//
////        self.videoView.playVideoWithFileName(url , ctntId: contentId, offline: true)
////        self.videoView.setInfo(content: content, episode: episode, isLast: true)
//        self.view.addSubview(playerController.view)
//        playerController.view.frame = self.view.frame
//        playerController.exitsFullScreenWhenPlaybackEnds = true
//        player.play()
        
        
    }

    @IBAction func backButtonAction(_ sender: Any) {
        print("Back Button tapped but no action is performed")
        
        
    }
}

