//
//  CollectionCellHomeHorizontalRectPlayer.swift
//  altb
//
//  Created by Raju Panwar on 04/02/22.
//

import Foundation
import UIKit
import AVKit
import YouboraLib

class CollectionCellHomeHorizontalRectPlayer : UICollectionViewCell, AdultContentViewControllerDelegate, ParentalLockValidatorDelegate {
    
    func playContentValidate(validate: Bool) {
        if validate == true {
            
            if let content = self.content {
                //                self.playButton.isHidden = true
                self.videoPlayer.viewController = self.viewController
                //print(self.bounds)
                //                self.videoPlayer.bounds = self.bounds
                if content.is_ad != "1"{
                    if content.trailer_url == "" {
                        self.playButton.isHidden = false
                        self.videoPlayer.playVideoWithFileName(content.url ?? "", ctntId: content.id, replay: self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: false, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: "1")
                    }
                    else {
                        self.playButton.isHidden = validate
                        self.videoPlayer.playVideoWithFileName(content.trailer_url ?? "", ctntId: content.id, replay: self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: "1")
                    }
                }
                DispatchQueue.main.async {
                    if content.trailer_url == "" {
                        self.videoPlayer.isHidden = content.url!.isEmpty
                    }
                    else {
                        self.videoPlayer.isHidden = content.trailer_url!.isEmpty
                    }
                }
            }
        }
        else {
            self.playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
            self.playButton.isHidden = false
            self.bringSubviewToFront(self.playButton)
        }
    }
    
    
    @IBOutlet weak var mastiiLogoRight: UIImageView!
    @IBOutlet weak var imageThumb : UIImageView!
    @IBOutlet weak var imagePremium : UIImageView!
    @IBOutlet weak var labelFreeEp : UILabel!
    @IBOutlet weak var labelGenre : UILabel!
    @IBOutlet weak var playDuration : UIProgressView!
    @IBOutlet weak var videoPlayer : VideoPlayerCell!
    @IBOutlet weak var premiumTop : NSLayoutConstraint!
    @IBOutlet weak var playButton : UIButton!
    
    @IBOutlet weak var ageRatingsLbl: UILabel!
    var content: ModelHomeCategoryContent?
    var viewController: UIViewController?
    var replay : Bool = false
    var categoryFromPreviousObj: ModelHomeCategory?
    
    var season_title : String = ""
    var series_title : String = ""
    var title : String = ""
    var categoryName: String = ""
    
    override func awakeFromNib() {
        super.awakeFromNib()
       // mastiiLogoRight.isHidden = false
       // self.playButton.isHidden = false
        self.ageRatingsLbl.isHidden = false
        self.ageRatingsLbl.layer.cornerRadius = 5
        self.ageRatingsLbl.layer.borderWidth = 1
        self.ageRatingsLbl.layer.borderColor = UIColor.white.cgColor
        self.imageThumb.layer.cornerRadius = 5.0
        self.videoPlayer.isHidden = true
        self.videoPlayer.playerStopped = { () in
            if self.replay == true {
                self.videoPlayer.playButton.setImage(UIImage(named: "ic_replay"), for: .normal)
            }
            else if Globals.isSubscribe == false {
                DispatchQueue.main.async {
                    if let subscribeOption = self.videoPlayer.subscribeOption {
                        subscribeOption.isHidden = false
                    } else {
                        //print("subscribeOption is nil")
                    }
                    Globals.cellAutoPlaying?.hidePlayVideoButton()
                    self.videoPlayer.optionsBg?.isHidden = true
                }
            }else{
                self.videoPlayer.isHidden = true
                self.stopPayers()
                self.playButton.isHidden = false
                self.videoPlayer.playButton.setImage(UIImage(named: "ic_replay"), for: .normal)
                self.videoPlayer.contentType = self.content?.access_type ?? ""
                self.playButton.setImage(UIImage(named: "ic_replay"), for: .normal)
            }
            
        }
        self.videoPlayer.onNoTrailer = { () in
            self.videoPlayer.isHidden = true
            self.stopPayers()
            self.playButton.isHidden = true
           // self.ageRatingsLbl.isHidden = false
        }
//        if let playButtonVideo = self.playButton {
//            playButtonVideo.setImage(UIImage(named: "ic_play_1"), for: .normal)
//        }
        //print(self.imageThumb.frame)
    }
    
    func setTitleAge(){
        self.videoPlayer.ageRating = content?.age_group ?? ""
        self.videoPlayer.agegroup_player_title = content?.agegroup_player_title ?? ""
        
        if content?.is_group == "1" {
            self.videoPlayer.titleStr = "\(series_title) \(season_title)"
            
        }else{
            self.videoPlayer.ageRating = title
            self.videoPlayer.titleStr = title
        }
        
        if let meta = content?.genre, meta.count > 0 {
            self.videoPlayer.genre = "\(meta[0].genre_name )"
            
        }
    }
    
    override func prepareForReuse() {
        self.imageThumb.image = UIImage(named: "mast-placeholder (1)")
        self.imageThumb.contentMode = .scaleAspectFit
        self.labelGenre.text = ""
        //imagePremium.isHidden = true
        self.videoPlayer.isHidden = true
        
        self.playDuration.isHidden = true
        self.playDuration.progress = 0.0
        self.imageThumb.layer.cornerRadius = 5.0
        self.premiumTop.constant = 15
    }
    
    func downloadShowImage(imagePath : String) {
        videoPlayer.downloadShowImage(imagePath: imagePath)
        imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
        
    }
    
    func cellRemoved() {
        if let timer = Globals.timerAutoPlaying {
            if timer.isValid {
                timer.invalidate()
                Globals.timerAutoPlaying = nil
            }
        }
        self.videoPlayer.stopPlayer()
        self.videoPlayer.isHidden = true
        Globals.cellAutoPlaying = nil
        Globals.indexPathAutoPlaying = nil
    }
    
    func endPlaying() {
        self.videoPlayer.contentType = content?.access_type ?? ""
        self.videoPlayer.playerEndPlay()
    }
    
    func stopPayers(){
        self.ageRatingsLbl.isHidden = true
        //print("Player ends playing video")
        let time2 = CMTimeMake(value: Int64(0), timescale: 1000)
        self.videoPlayer.player?.seek(to: time2)
        if let playButton = videoPlayer?.playButton {
            playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
        }
        
        if self.videoPlayer.reply == true {
            self.videoPlayer.playButton.setImage(UIImage(named: "ic_replay"), for: .normal)
        }
        else{
            playButton.isHidden = true
        }
        self.videoPlayer.contentType = content?.access_type ?? ""
        self.videoPlayer.stopPlayer()
    }
    
    func pauseAutoPlay() {
        self.videoPlayer.pauseVideo()
        DispatchQueue.main.async {
            if let optinBG = self.videoPlayer.optionsBg{
                if optinBG.isHidden == true{
                    self.playButton.isHidden = false
                }else{
                    self.playButton.isHidden = true
                }
                
                //            self.videoPlayer.isHidden = false
            }else{
                self.playButton.isHidden = false
            }
        }
        
        
    }
    
    func resumeAutoPlay() {
        // self.videoPlayer.playVideo()
        
        if self.videoPlayer.isPlaying(){
            self.videoPlayer.showItems()
        }
        else{
            self.videoPlayer.hideItems()
        }
        
    }
    
    @IBAction func playButtonPressed(_ button : UIButton) {
        if let pipController = pipController{
            if !pipController.isPictureInPictureActive{
                self.playVideo()
            }
        }
        else{
            self.playVideo()
        }
    }
    
    func showPlayVideoButton() {
        
        DispatchQueue.main.async {
            if self.content?.is_ad == "1"{
                self.playButton.isHidden = true
                self.ageRatingsLbl.isHidden = true
            }else{
                self.playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
                //self.playButton.isHidden = false
                
                if (self.videoPlayer.isPlaying()) {
                    print("Video is in playing state")
                    self.playButton.isHidden = true
                }
                else{
                    if self.videoPlayer.isHidden{
                        self.playButton.isHidden = false
                        print("Video isn't in playing state")
                    }
                    else{
//                        self.playButton.isHidden = true
                        if self.videoPlayer.isPlaying(){
                            self.playButton.isHidden = true
                        }else{
                            if self.videoPlayer.optionsBg.isHidden == true{
                                self.playButton.isHidden = false
                            }else{
                                self.playButton.isHidden = false
                                self.videoPlayer.optionsBg.isHidden = true
                            }
                            //self.playButton.isHidden = false
                        }
                    }
                }
                
                self.ageRatingsLbl.isHidden = true
            }
            self.bringSubviewToFront(self.playButton)
        }
    }
    
    func hidePlaybutton() {
        if let playButton = self.playButton {
            playButton.isHidden = true
            self.ageRatingsLbl.isHidden = false
        }
    }
    func hidePlayVideoButton() {
        
        self.videoPlayer.contentType = self.content?.access_type ?? ""
        self.videoPlayer.stopPlayer()
        
        self.videoPlayer.setState()
        DispatchQueue.main.async {
            if let playButton = self.playButton {
                playButton.isHidden = false
                self.ageRatingsLbl.isHidden = true
            }
            if self.content?.access_type == "paid" {
                if Globals.isSubscribe == true {
                    DispatchQueue.main.async {
                        if let playButton = self.playButton {
                            playButton.isHidden = false
                        }
                        //                        self.videoPlayer.subscribeOption.removeFromSuperview()
                        
                        //                        self.videoPlayer.subscribeView.isHidden = true
                        if let playButtonVideo = self.videoPlayer.playButton {
                            playButtonVideo.isHidden = false
                        }
                        //                        self.videoPlayer.subscribeOption.isHidden = true
                        self.playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
                        //                        self.videoPlayer.subscribeOption.removeFromSuperview()
                    }
                }
                else {
                    DispatchQueue.main.async {
                        if let playButton = self.playButton {
                            playButton.isHidden = true
                            self.ageRatingsLbl.isHidden = false
                          //  self.mastiiLogoRight.isHidden = false
                        }
                        if let videoPlayer = self.videoPlayer.playButton {
                            videoPlayer.isHidden = true
                            self.ageRatingsLbl.isHidden = false
                         //   self.mastiiLogoRight.isHidden = false
                        } else {
                        }
                        if let subscribeView = self.videoPlayer.subscribeView {
                            let currentViewController = self.parentViewController().navigationController?.visibleViewController
                            if let currentViewController = currentViewController {
                                if currentViewController is HomeViewController {
                                    subscribeView.isHidden = false
                                    self.ageRatingsLbl.isHidden = true
                                }
                                else if currentViewController is ContentDetailViewController {
                                    subscribeView.isHidden = true
                                }
                                else {
                                    subscribeView.isHidden = false
                                    self.ageRatingsLbl.isHidden = true
                                }
                            } else {
                                // Handle the case when currentViewController is nil
                                subscribeView.isHidden = false
                                self.ageRatingsLbl.isHidden = true
                                
                            }
                        } else {
                            // Handle the case when subscribeView is nil, e.g., show an error message or take appropriate action.
                        }
                        if let subscribeOption = self.videoPlayer.subscribeOption {
                            subscribeOption.isHidden = false
                        } else {
                            // Handle the case when subscribeOption is nil, e.g., show an error message or take appropriate action.
                        }
                        self.playButton?.setImage(UIImage(named: "ic_replay"), for: .normal)
                    }
                }
            }
            else if self.content?.access_type == "free" {
                DispatchQueue.main.async {
                    if let playButton = self.playButton {
                        if self.replay == false {
                            if self.categoryName.lowercased() == "music videos"{
                                playButton.isHidden = false
                                //                                self.videoPlayer.subscribeOption.removeFromSuperview()
                                self.videoPlayer.subscribeView.isHidden = true
                                self.videoPlayer.subscribeOption.isHidden = true
                                
                            }
                            else{
                                playButton.isHidden = true
                                self.ageRatingsLbl.isHidden = false
                            //    self.mastiiLogoRight.isHidden = false
                            }
                        }
                        else{
                            playButton.isHidden = false
                        }
                    }
                    //                    self.videoPlayer.subscribeOption.removeFromSuperview()
                    //                    self.videoPlayer.subscribeView.isHidden = true
                    //                    self.videoPlayer.subscribeOption.isHidden = true
                    if let playButtonVideo = self.videoPlayer.playButton {
                        playButtonVideo.isHidden = false
                    }
                    self.playButton?.setImage(UIImage(named: "ic_replay"), for: .normal)
                }
            }
        }
        
    }
    
    func playVideo() {
//        mastiiLogoRight.isHidden = false
        if let content = self.content {
            self.ageRatingsLbl.isHidden = false
            if let published = content.content_publish, let country = Globals.locationModel {
                let userCountryCode = country.countryCode?.uppercased() ?? ""
                let filtered = published.filter { item in
                    return (item.country_code.uppercased() == userCountryCode || item.country_code.uppercased() == "A" || (item.country_code.uppercased() == "ROW" && userCountryCode != "IN"))
                }
                if filtered.count > 0 || published.count == 0 {
                    DispatchQueue.main.async {
//                        self.playButton.isHidden = true
                        self.bringSubviewToFront(self.playButton)
                        let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
                        print ("User Age : \(isAgeGroup18) \n Content age group : \(content.age_group)")
                        print ("Globals.loggedInUser?.restriction_level : \(Globals.loggedInUser?.restriction_level ?? 0)")
                        
                        let age = content.age_group
                        if (age == "18" || age == "-1" || age == "") && isAgeGroup18 == false && (Globals.isSubscribe == false)
                        {
                            
                            //MARK: Added because of crash if else condition
                            
                            if content.trailer_url == "" {
                                print("trailer_url is nil")
                                
                            }else{
                                Utils.showAgeConsultPage(from: self.viewController!, controller: self)
                            }
                            
                            
                            //                    Utils.showAgeConsultPage(from: self.viewController!, controller: self)
                        }
                        else {
                            // && Globals.loggedInUser?.restriction_level != 999
                            if Globals.isSubscribe && Globals.isParentalLockEnabled {
                                
                                if Globals.loggedInUser?.restriction_level == -1 {
                                    Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                                }
                                else if Globals.loggedInUser?.restriction_level == 999 {
                                    if content.is_ad != "1"{
                                        self.playVod(content: content)
                                    }
                                }
                                else if (Globals.loggedInUser?.restriction_level ?? 0) < 999
                                {
                                    if Int(content.age_group ?? "") == 999 {
                                        if content.is_ad != "1"{
                                            self.playVod(content: content)
                                        }
                                    }
                                    else if Int(content.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content.age_group ?? "") == -1
                                    {
                                        Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                                        
                                    }
                                    else{
                                        if content.is_ad != "1"{
                                            self.playVod(content: content)
                                        }
                                    }
                                }
                            }
                            else {
                                if content.is_ad != "1"{
                                    self.playVod(content: content)
                                }else{
                                    self.playButton.isHidden = true
                                    self.ageRatingsLbl.isHidden = false
                                    //                            self.mastiiLogoRight.isHidden = false
                                }
                            }
                        }
                    }
                }
                else {
                    self.playButton.isHidden = false
                    self.bringSubviewToFront(self.playButton)
                    Utils.showMessagePop(message: (Globals.appConfigPopups?.PopupList.first?.countryRestriction.description?.text) ?? "Sorry, this content is not available at your current location.", type: 1)
                }
            }
            
            else{
                DispatchQueue.main.async {
                    self.playButton.isHidden = true
                    self.bringSubviewToFront(self.playButton)
                    let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
                    print ("User Age : \(isAgeGroup18) \n Content age group : \(content.age_group)")
                    print ("Globals.loggedInUser?.restriction_level : \(Globals.loggedInUser?.restriction_level ?? 0)")
                    
                    let age = content.age_group
                    if (age == "18" || age == "-1" || age == "") && isAgeGroup18 == false && (Globals.isSubscribe == false)
                    {
                        
                        //MARK: Added because of crash if else condition
                        
                        if content.trailer_url == "" {
                            print("trailer_url is nil")
                            
                        }else{
                            Utils.showAgeConsultPage(from: self.viewController!, controller: self)
                        }
                        
                        
                        //                    Utils.showAgeConsultPage(from: self.viewController!, controller: self)
                    }
                    else {
                        // && Globals.loggedInUser?.restriction_level != 999
                        if Globals.isSubscribe && Globals.isParentalLockEnabled {
                            
                            if Globals.loggedInUser?.restriction_level == -1 {
                                Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                            }
                            else if Globals.loggedInUser?.restriction_level == 999 {
                                if content.is_ad != "1"{
                                    self.playVod(content: content)
                                }
                            }
                            else if (Globals.loggedInUser?.restriction_level ?? 0) < 999
                            {
                                if Int(content.age_group ?? "") == 999 {
                                    if content.is_ad != "1"{
                                        self.playVod(content: content)
                                    }
                                }
                                else if Int(content.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content.age_group ?? "") == -1
                                {
                                    Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                                    
                                }
                                else{
                                    if content.is_ad != "1"{
                                        self.playVod(content: content)
                                    }
                                }
                            }
                        }
                        else {
                            if content.is_ad != "1"{
                                self.playVod(content: content)
                            }else{
                                self.playButton.isHidden = true
                                self.ageRatingsLbl.isHidden = false
                                //                            self.mastiiLogoRight.isHidden = false
                            }
                        }
                    }
                }
            }
        }
    }
    
    func playVod (content: ModelHomeCategoryContent) {
        DispatchQueue.main.async { [self] in
            self.videoPlayer.contentFromPrevious = content
            self.playButton.isHidden = true
            self.ageRatingsLbl.isHidden = false
//            mastiiLogoRight.isHidden = false
            
            self.videoPlayer.viewController = self.viewController
            if self.replay == false {
                if categoryName.lowercased() != "music videos"{
                    if content.trailer_url == "" {
                        self.playButton.isHidden = true
                        self.videoPlayer.playVideoWithFileName(content.url ?? "", ctntId: content.id, replay:self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: "1")
                    }
                    else {
                        self.playButton.isHidden = true
                        self.videoPlayer.playVideoWithFileName(content.trailer_url ?? "", ctntId: content.id, replay:self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: "1")
                    }
                    DispatchQueue.main.async {
                        if content.trailer_url == "" {
                            self.videoPlayer.isHidden = content.url!.isEmpty
                        }
                        else {
                            self.videoPlayer.isHidden = content.trailer_url!.isEmpty
                        }
                    }
                }else{
                    self.playButton.isHidden = true
                    self.videoPlayer.playVideoWithFileName(content.hls_url ?? "", ctntId: content.id, replay:self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: false, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: categoryFromPreviousObj?.auto_play ?? "1")
                    DispatchQueue.main.async {
                        self.videoPlayer.isHidden = false
                    }
                }
            }
            else {
                self.playButton.isHidden = true
                self.videoPlayer.playVideoWithFileName(content.hls_url ?? "", ctntId: content.id, replay:self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: false, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: categoryFromPreviousObj?.auto_play ?? "1")
                
                DispatchQueue.main.async {
                    self.videoPlayer.isHidden = false
                }
                
            }
            
            
            //        self.videoPlayer.forAudoPlayMode()
        }
    }
    
    func acceptContent(accept: Bool) {
        
        if accept == true {
            if let content = self.content {
                self.videoPlayer.contentFromPrevious = content
                
                self.videoPlayer.viewController = self.viewController
                //print(self.bounds)
                if content.is_ad != "1"{
                    self.playButton.isHidden = true
                    if content.trailer_url == "" {
                        self.playButton.isHidden = true
                        self.videoPlayer.playVideoWithFileName(content.url ?? "", ctntId: content.id, replay: self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: false, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: "1")
                       
                    }
                    else {
                        self.playButton.isHidden = true
                        self.videoPlayer.playVideoWithFileName(content.trailer_url ?? "", ctntId: content.id, replay: self.replay, cat_id: content.category_ids?.first ?? "", isTrailer: true, spriteUrl: content.sprite_url?.web ?? "", categoryAutoPlayType: "1")
                        
                    }
                }
                
                DispatchQueue.main.async {
                    if content.trailer_url == "" {
                        self.videoPlayer.isHidden = content.url!.isEmpty
                    }
                    else {
                        self.videoPlayer.isHidden = content.trailer_url!.isEmpty
                    }
                }
            }
        }else {
            self.playButton.isHidden = true
        }
    }
    
    func registerClick() {
        self.playButton.isHidden = false
        
        let story = UIStoryboard(name: "Login", bundle: nil)
        let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
        let navigationController = UINavigationController(rootViewController: vc)
        navigationController.modalPresentationStyle = .fullScreen
        UIApplication.topViewController()?.present(navigationController, animated: true)
    }
}
