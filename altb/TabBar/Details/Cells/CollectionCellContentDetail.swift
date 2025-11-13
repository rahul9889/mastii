//
//  CollectionCellContentDetail.swift
//  altb
//
//  Created by Raju Panwar on 05/10/22.
//

import Foundation
import UIKit
import WLM3U
import FirebaseAnalytics
import AVFoundation


protocol CollectionCellContentDetailDelegate : AnyObject{
	func videoDownloaded(path: String)
    func ShareOptionClicked(object: UIActivityViewController)
    func didTapSubscribeButton(for content: ModelContentDetail?)
    func navigateToSubscriptionPage()
    func pauseVideoOnNavigate()
}

class CollectionCellContentDetail : UICollectionViewCell, PopUpViewControllerDelegate, AdultContentViewControllerDelegate, ParentalLockValidatorDelegate {
    func playContentValidate(validate: Bool) {
        if validate == true {
            if let url = self.content?.trailer_url {
                if let controller = self.viewController as? ContentDetailViewController {
                    
                    controller.startVideo(url: url, id: self.content!.id, isTrailer: true)
                }
            }
        }
        else {
            
        }
    }
    
    func acceptContent(accept: Bool) {
        if accept ==  true {
            if let url = self.content?.trailer_url {
                if let controller = self.viewController as? ContentDetailViewController {
                    
                    controller.startVideo(url: url, id: self.content!.id, isTrailer: true)
                }
            }
        }
        else {
            
        }
    }
    
    func addContentToWatchList(confirm: Bool) {
        self.addToWatchList()
    }
    
    func removeContentToWatchList(confirm: Bool) {
        self.removeInWatchList()
    }
    
    func deleteContinueWatching(confirm: Bool) {
        
    }
    
    @IBOutlet weak var subscribeButton: UIButton!
    //	@IBOutlet weak var imageThumb : UIImageView!
	@IBOutlet weak var lableSynopsis : UILabel!
	@IBOutlet weak var synopsisWidth : NSLayoutConstraint!
	@IBOutlet weak var buttonMoreSynopsis : UIButton!
	@IBOutlet weak var buttonWatchList : UIButton!
	@IBOutlet weak var buttonTrailer : UIButton!
	@IBOutlet weak var buttonDownload : MyCircularProgressButton2!
	@IBOutlet weak var buttonShare : UIButton!
	@IBOutlet weak var lableDownload : UILabel!
	@IBOutlet weak var lableWatchlist : UILabel!
	@IBOutlet weak var lableLanguageNames : UILabel!
	@IBOutlet weak var lableTags : UILabel!
	@IBOutlet weak var lableUA : UILabel!
	@IBOutlet weak var lableDirector : UILabel!
	@IBOutlet weak var stackDirector : UIStackView!
    @IBOutlet weak var stackContext: UIStackView!
    @IBOutlet weak var stackTheme: UIStackView!
    @IBOutlet weak var lablePlot : UILabel!
	@IBOutlet weak var stackPlot : UIStackView!
    @IBOutlet weak var stackAudiance: UIStackView!
    @IBOutlet weak var labelContext: UILabel!
    @IBOutlet weak var labelTheme: UILabel!
    @IBOutlet weak var stackTone: UIStackView!
    @IBOutlet weak var labelTone: UILabel!
    @IBOutlet weak var labelAudiance: UILabel!
    @IBOutlet weak var downloadProgressView : UIProgressView!
    
    @IBOutlet weak var languagesLabel: UILabel!
    @IBOutlet weak var moreView: UIView!
    
    
    @IBOutlet weak var stackSubscribeBtn: UIStackView!
    
    @IBOutlet weak var viewSubscribeBtn: UIView!
    
    
    
    var dropArray = ["Pause", "Cancel", "Download"]
    let dropDown = DropDown()
    var isDownloadComplete = false
    var contentId : String = ""
    var isdownloadComplete = false

    var moreSelected = false {
        didSet{
            if (moreSelected == false){
                buttonMoreSynopsis.setTitle("More", for: .normal)
            }else{
                buttonMoreSynopsis.setTitle("Less", for: .normal)
            }
        }
    }
    var asset: Asset?{
        didSet{
            restoreDownloadState()
            addObservers()
            }
    }


	var viewController : UIViewController?
	var content : ModelContentDetail?
    var delegate: CollectionCellContentDetailDelegate?
    var userBehaviour : ModelUserBehaviour?
    var newContentDetail : NewContentDetailModal?
    var DownloadDelegate : ContentDetailDownloadDelegate?

    var episode: ModelSeasonEpisode?
    var OffSetCount = 0
    var MaxCount = 50
    var isFirstTime = Bool()
    
    @IBOutlet weak var lblcontentTitle: UILabel!
    @IBOutlet weak var viewWatchList : UIView!
    @IBOutlet weak var viewTrailer : UIView!
    @IBOutlet weak var viewDownload : UIView!
    @IBOutlet weak var viewShare : UIView!
    @IBOutlet weak var stackOptions : UIStackView!

    
	override func awakeFromNib() {
		super.awakeFromNib()
        subscribeButton.layer.cornerRadius = 5
        if let user_id = Globals.loggedInUser?.id {
//            if self.content != nil {
                let package = Globals.activeSubscribe?.packages_list
                print(package)
                if package?.count ?? 0 >= 1{
                    subscribeButton.isHidden = true
                }
                else{
                    subscribeButton.isHidden = false
                }
//            }
        }
		lableDirector.isHidden = true
        lablePlot.isHidden = true
        labelContext.isHidden = true
        labelTheme.isHidden = true
        labelTone.isHidden = true
        labelAudiance.isHidden = true
        
		DispatchQueue.main.async {
			
			let centre = self.center
			self.frame.size.width = UIScreen.main.bounds.size.width
			
			self.center = centre
			self.layoutIfNeeded()
		}
	}
	
	override func layoutSubviews() {
			self.layoutIfNeeded()
		}
    @objc private func handleAssetDownloadProgress(_ notification: NSNotification) {
            guard let assetStreamContentId = notification.userInfo?[Asset.Keys.strContentId] as? String,
                  let asset = asset, asset.stream.strContentId == assetStreamContentId else { return }
            guard let progress = notification.userInfo?[Asset.Keys.percentDownloaded] as? Double else { return }
            if asset.stream.strContentId == self.content?.id {
                
                DispatchQueue.main.async { [self] in
                    self.buttonDownload.progress = Float(progress)
                   // print(asset.urlAsset)
                    //print(String(progress) + "  contentID  " + asset.stream.strContentId)
                }
            }
        else{
            self.buttonDownload.progress = 0.0
        }
        }
	func setContents(content : ModelContentDetail) {
        //        self.getEpisodesforSeason(id: content.groupInfo?.child?.first?.id ?? "")
               
                self.content = content
                
                setSynopsis(content: content)
                
                print("isLive: [\(content.is_live ?? .zero)] \(content.title) || \(content.url)")
                self.stackOptions.removeArrangedSubview(viewWatchList)
                self.stackOptions.removeArrangedSubview(viewTrailer)
                self.stackOptions.removeArrangedSubview(viewDownload)
                self.stackOptions.removeArrangedSubview(viewShare)

                self.viewWatchList.isHidden = true
                self.viewTrailer.isHidden = true
//                self.viewDownload.isHidden = true
                self.viewShare.isHidden = true
                
                if let contentt = self.content {
                    
                    if contentt.is_watchlist == "1"
                    {
                        self.stackOptions.addArrangedSubview(self.viewWatchList)
                        self.viewWatchList.isHidden = false
                    }
                    
                    if let trailerUrl = contentt.trailer_url
                    {
                        if trailerUrl.count > 0  && contentt.replay == "0" {
                            self.stackOptions.addArrangedSubview(self.viewTrailer)
                            self.viewTrailer.isHidden = false
                        }
                    }
                    
                    if contentt.download_expiry.count > 0 && contentt.download_expiry != "0"
                    {
                        self.stackOptions.addArrangedSubview(self.viewDownload)
                        if content.categories == "Movies"{
                            print("movies")
                            self.viewDownload.isHidden = false
                        }
                        else if content.categories == "Shows"{
                            self.viewDownload.isHidden = true
                        }
                        else{
                            self.viewDownload.isHidden = false
                        }
        //                self.viewDownload.isHidden = true
                    }
                    if contentt.download_expiry == "0"{
                        self.viewDownload.isHidden = true

                    }
                    
                    self.stackOptions.addArrangedSubview(self.viewShare)
                    self.viewShare.isHidden = false
                    
                    if contentt.agegroup_description == ""{
                        if contentt.age_group == "999"
                        {
                            self.lableUA.text = " U "
                        }
                        else if contentt.age_group == "-1"
                        {
                            self.lableUA.text = " A "
                        }
                        else if contentt.age_group == "16"
                        {
                            self.lableUA.text = " U/A 16+ "
                        }
                        else if contentt.age_group == "18"
                        {
                            self.lableUA.text = " U/A 18+ "
                        }
                        else if contentt.age_group == "13"
                        {
                            self.lableUA.text = " U/A 13+ "
                        }
                        else
                        {
                            self.lableUA.text = ""
                        }
                    }else{
                        self.lableUA.text = " " + "\(contentt.agegroup_description)" + " "
                    }
                    self.lableUA.layer.cornerRadius = 4
                    self.lableUA.layer.borderColor = UIColor.gray.cgColor
                    self.lableUA.layer.borderWidth = 1.0
                    if let meta = content.meta {
                        self.lableLanguageNames.text = meta.language
                        if meta.language == "" {
                            self.languagesLabel.isHidden = true
                        }else{
                            self.languagesLabel.isHidden = false
                        }
                        let director = "Director: " + meta.director
                        let myMutableStringD = NSMutableAttributedString(string: director)
                        
                        if let r1 = myMutableStringD.string.range(of: "Director: ", options: .caseInsensitive, range: nil, locale: nil) {
                            
                            print("p1 = \(r1)")
                            let range = NSRange(r1, in: myMutableStringD.string)
                            myMutableStringD.addAttribute(.foregroundColor, value: UIColor.white, range: range)
                            myMutableStringD.addAttribute(.font, value: UIFont(name: "GothamHTF-Bold", size: 14) as Any, range: range)
                        }
                        lableDirector.attributedText = myMutableStringD
                    }
                    else {
                        self.lableLanguageNames.text = ""
                        lableDirector.attributedText = NSMutableAttributedString(string: "")
                    }
                    
                    let plot = "Content advisory: " + contentt.content_advisory
                    let myMutableStringP = NSMutableAttributedString(string: plot)
                    
                    if let r1 = myMutableStringP.string.range(of: "Content advisory: ", options: .caseInsensitive, range: nil, locale: nil) {
                        
                        print("p1 = \(r1)")
                        let range = NSRange(r1, in: myMutableStringP.string)
                        myMutableStringP.addAttribute(.foregroundColor, value: UIColor.white, range: range)
                        myMutableStringP.addAttribute(.font, value: UIFont(name: "GothamHTF-Bold", size: 14) as Any, range: range)
                    }
                    lablePlot.attributedText = myMutableStringP
                    
                    let dot = NSMutableAttributedString(string: " • ")
                    dot.addAttribute(.foregroundColor, value: UIColor.red, range: NSMakeRange(0, dot.length))
                    dot.addAttribute(.font, value: UIFont(name: "GothamHTF-Medium", size: 15) as Any, range: NSMakeRange(0, dot.length))
                    
//                    if let meta = content.meta {
//                        let tags = NSMutableAttributedString()
//                        if ( !meta.year.isEmpty) {
//                            tags.append(dot)
//                            tags.append(NSAttributedString(string: meta.year))
//                        }
//                        if ( !meta.production.isEmpty) {
//                            tags.append(dot)
//                            tags.append(NSAttributedString(string: meta.production))
//                        }
//                        if ( !meta.genre.isEmpty) {
//                            tags.append(dot)
//                            tags.append(NSAttributedString(string: meta.genre))
//                        }
//                        self.lableTags.attributedText = tags
//                    }
//                    else {
//                        self.lableTags.attributedText = NSMutableAttributedString(string: "")
//                    }
                    if let meta = content.meta {
                        let tags = NSMutableAttributedString()
                        if !meta.year.isEmpty {
                            tags.append(dot)
                            tags.append(NSAttributedString(string: meta.year))
                        }
                        if !meta.production.isEmpty {
                            tags.append(dot)
                            tags.append(NSAttributedString(string: meta.production))
                        }
                        if !meta.genre.isEmpty {
                            tags.append(dot)
                            let formattedGenre = meta.genre.replacingOccurrences(of: ",", with: " | ")
                            tags.append(NSAttributedString(string: formattedGenre))
                        }
                        self.lableTags.attributedText = tags
                    } else {
                        self.lableTags.attributedText = NSMutableAttributedString(string: "")
                    }
                    
        //            if ( !DownloadController().isContentDownloaded(content: contentt).isEmpty ) {
        //                self.contentDownloaded()
        //            }
        //
        //            let isAlreadyDownloaded = !DownloadController().isContentDownloaded(content: contentt).isEmpty
        //            if ( isAlreadyDownloaded ) {
        //                self.buttonDownload.setImage(UIImage(named: "check_mark"), for: UIControl.State.normal)
        //            }
                    
                    if let userInfo = Globals.loggedInUser
                    {
                        print(userInfo)
                        if let user_id = Globals.loggedInUser?.id
                        {
                            DispatchQueue.global().async {
                                HomeRequest().getUserBehaviour(userId: "\(user_id)", contentId: contentt.id) { (response, error) in
                                    if let e = error {
                                        print("addToWatchList response - \(e)")
                                        
                                    }else {
                                        
                                        if let userBehaviour = self.userBehaviour{
                                            
                                            self.userBehaviour = response as? ModelUserBehaviour

                                            
                                        }
                                        

                                    }
                                }
                                
                            }
                        }
                    }
                    
                    // Handle for Live
                    let blackListOptionsForLiveContent = [
                        viewDownload
                    ]
                    if (content.is_live ?? .zero) == 1 {
                        blackListOptionsForLiveContent.forEach { view in
                            view?.isHidden = true
                        }
                    }
                }
                self.setWislistSign()
                hideUnhideDetailsOptions()
            }
    
    func setWislistSign(){
        DispatchQueue.main.async {
            if self.newContentDetail?.favroite_content?.totalcount != 1
            {
                self.buttonWatchList.setImage(UIImage(named: "ic_watchlist"), for: UIControl.State.normal)
                self.lableWatchlist.text = "Watchlist"
            }
            else {
                self.buttonWatchList.setImage(UIImage(named: "check_mark"), for: UIControl.State.normal)
                self.lableWatchlist.text = "Added To Watchlist"
            }
        }

    }
    
    func setSynopsis(content: ModelContentDetail){
        var plot = ""
        if content.is_group == "1"{
            if  Globals.isSubscribe == true {
                plot = "Synopsis: " + content.des
                if content.des == ""{
                    plot = "Synopsis: " + content.season_des
                }
                else{
                  
                }
            }else{
                plot = "Synopsis: " + content.season_des
            }
            
//            if isFirstTime{
//                plot = "Synopsis: " + content.season_des
////                isFirstTime = false
//            }else{
//                plot = "Synopsis: " + content.des
//            }
        }else{
            plot = "Synopsis: " + content.des
        }

      
        
        let myMutableStringP = NSMutableAttributedString(string: plot)
        
        if let r1 = myMutableStringP.string.range(of: "Synopsis: ", options: .caseInsensitive, range: nil, locale: nil) {
            
            print("p1 = \(r1)")
            let range = NSRange(r1, in: myMutableStringP.string)
            myMutableStringP.addAttribute(.foregroundColor, value: UIColor.white, range: range)
            myMutableStringP.addAttribute(.font, value: UIFont(name: "GothamHTF-Bold", size: 14) as Any, range: range)
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.lineSpacing = 2.0
            paragraphStyle.paragraphSpacing = 5.0
            myMutableStringP.addAttribute(.paragraphStyle, value:paragraphStyle, range:NSMakeRange(0, myMutableStringP.length))

        }
        lableSynopsis.attributedText = myMutableStringP
//        lableSynopsis.attributedText.col
        setContext(content: content)
    }
    
    func setContext(content: ModelContentDetail){
       
          if isFirstTime == true {
              if content.is_group == "1"{
                  self.lblcontentTitle.text = "\(content.series_title)" + " " + "\(content.season_title)"
              }else{
                  self.lblcontentTitle.text = "\(content.title)"
              }
          }else if Globals.isloggedIn == true && Globals.isSubscribe  == false {
              if content.access_type == "3" {
                  self.lblcontentTitle.text = "\(content.episode_number): \(content.title)"
              }else{
                  self.lblcontentTitle.text = "\(content.series_title)" + " " + "\(content.season_title)"
              }
          }else{
              self.lblcontentTitle.text = "\(content.episode_number): \(content.title)"
          }
          
          if Globals.isloggedIn == false{
              
              if content.access_type == "paid"{
                  
                  self.lblcontentTitle.text = "\(content.series_title)" + " " + "\(content.season_title)"
                  
                  if content.is_group == "1"{
                      
                      self.lblcontentTitle.text = "\(content.series_title)" + " " + "\(content.season_title)"

                      
                  }
                  else{
                      
                      self.lblcontentTitle.text = "\(content.title)"
                      
                  }

              }
              else{
                  
                  self.lblcontentTitle.text = "\(content.episode_number): \(content.title)"

                  
                  if content.is_group == "1"{
                      
                      self.lblcontentTitle.text = "\(content.episode_number): \(content.title)"

                      
                  }
                  else{
                      
                      self.lblcontentTitle.text = "\(content.title)"
                      
                  }
                  
              }
              
              
          }
          else if (Globals.isloggedIn == true){
              
              if content.access_type == "free"{
                  
                  self.lblcontentTitle.text = "\(content.episode_number): \(content.title)"
                  
                  if content.is_group == "1"{
                      
                      self.lblcontentTitle.text = "\(content.episode_number): \(content.title)"

                      
                  }
                  else{
                      
                      self.lblcontentTitle.text = "\(content.title)"
                      
                  }

              }
              
              if Globals.isSubscribe == true{
                  
                  self.lblcontentTitle.text = "\(content.episode_number): \(content.title)"
                  
                  if content.is_group == "1"{
                      
                      self.lblcontentTitle.text = "\(content.episode_number): \(content.title)"

                      
                  }
                  else{
                      
                      self.lblcontentTitle.text = "\(content.title)"
                      
                  }

                  
              }
          }
          
          else if Globals.isloggedIn == true && Globals.isSubscribe  == true{
              
              self.lblcontentTitle.text = "\(content.episode_number): \(content.title)"

              
          }
          
  //        self.lblcontentTitle.text = "\(content.series_title) \(content.season_title)"
          
              let plot = "Context: " + content.context
              let myMutableStringP = NSMutableAttributedString(string: plot)
              
              if let r1 = myMutableStringP.string.range(of: "Context: ", options: .caseInsensitive, range: nil, locale: nil) {
                  
                  print("p1 = \(r1)")
                  let range = NSRange(r1, in: myMutableStringP.string)
                  myMutableStringP.addAttribute(.foregroundColor, value: UIColor.white, range: range)
                  myMutableStringP.addAttribute(.font, value: UIFont(name: "GothamHTF-Bold", size: 14) as Any, range: range)
              }
              labelContext.attributedText = myMutableStringP
          setTheme(content: content)
      }
    
    func setTheme(content: ModelContentDetail){
        
        let plot = "Theme: " + content.theme
        let myMutableStringP = NSMutableAttributedString(string: plot)
        
        if let r1 = myMutableStringP.string.range(of: "Theme: ", options: .caseInsensitive, range: nil, locale: nil) {
            
            print("p1 = \(r1)")
            let range = NSRange(r1, in: myMutableStringP.string)
            myMutableStringP.addAttribute(.foregroundColor, value: UIColor.white, range: range)
            myMutableStringP.addAttribute(.font, value: UIFont(name: "GothamHTF-Bold", size: 14) as Any, range: range)
        }
        labelTheme.attributedText = myMutableStringP
        setImpact(content: content)
    }
    
    func setImpact(content: ModelContentDetail){
        let plot = "Tone and Impact: " + content.impact
        let myMutableStringP = NSMutableAttributedString(string: plot)
        
        if let r1 = myMutableStringP.string.range(of: "Tone and Impact: ", options: .caseInsensitive, range: nil, locale: nil) {
            
            print("p1 = \(r1)")
            let range = NSRange(r1, in: myMutableStringP.string)
            myMutableStringP.addAttribute(.foregroundColor, value: UIColor.white, range: range)
            myMutableStringP.addAttribute(.font, value: UIFont(name: "GothamHTF-Bold", size: 14) as Any, range: range)
        }
        labelTone.attributedText = myMutableStringP
        setAudiance(content: content)
    }
    
    func setAudiance(content: ModelContentDetail){
        let plot = "Target Audience: " + content.target_audience
        let myMutableStringP = NSMutableAttributedString(string: plot)
        
        if let r1 = myMutableStringP.string.range(of: "Target Audience: ", options: .caseInsensitive, range: nil, locale: nil) {
            
            print("p1 = \(r1)")
            let range = NSRange(r1, in: myMutableStringP.string)
            myMutableStringP.addAttribute(.foregroundColor, value: UIColor.white, range: range)
            myMutableStringP.addAttribute(.font, value: UIFont(name: "GothamHTF-Bold", size: 14) as Any, range: range)
        }
        labelAudiance.attributedText = myMutableStringP
    }
	
	func contentDownloaded() {
		self.lableDownload.text = "Downloaded"
	}
    
    func showConfirmationaPopupToAddContentWatchList()
    {
        self.addContentToWatchList(confirm: true)
        
//        let story = UIStoryboard(name: "Home", bundle: nil)
//        if let vc = story.instantiateViewController(withIdentifier: "PopUpViewController") as? PopUpViewController {
//            vc.modalPresentationStyle = .overCurrentContext
//            vc.modalTransitionStyle = .crossDissolve
//            vc.message = "Are you sure want to add content in watchlist?"
//            vc.viewType = 6
//            vc.delegate = self
//            UIApplication.topViewController()?.present(vc, animated: true, completion: {
//
//            })
//        }
    }
    
    func showConfirmationaPopupToRemoveContentWatchList()
    {
        
        self.removeContentToWatchList(confirm: true)

//        DispatchQueue.main.async {
//
//            let story = UIStoryboard(name: "Home", bundle: nil)
//            if let vc = story.instantiateViewController(withIdentifier: "PopUpViewController") as? PopUpViewController {
//                vc.modalPresentationStyle = .overCurrentContext
//                vc.modalTransitionStyle = .crossDissolve
//                vc.message = "Are you sure want to remove content in watchlist?"
//                vc.viewType = 7
//                vc.delegate = self
//                UIApplication.topViewController()?.present(vc, animated: true, completion: {
//
//                })
//            }
//        }
    }
    

    func removeInWatchList()
    {
        if let user_id = Globals.loggedInUser?.id
        {
            if let cont = content {
                
                HomeRequest().clearWatchList(userId: "\(user_id)", contentId: cont.id, completion: { response, message in
                    
                    if response == true {
                        DispatchQueue.main.async {
                            
                            self.buttonWatchList.setImage(UIImage(named: "ic_watchlist"), for: UIControl.State.normal)
                            
                            self.lableWatchlist.text = "Watchlist"
                            self.newContentDetail?.favroite_content?.totalcount = 0
                            Toast.showToast(message: "Removed from watchlist", controller: UIApplication.topViewController()!)

                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "UpdateWatchListNotification"), object: nil, userInfo: nil)

                            //Utils.showMessagePop(message: "Removed from watchlist", type: 2)
                        }
                    }
                })
            }
        }
    }
    
    func addToWatchList()
    {
        var deviceType = UIDevice.current.model
        if deviceType == "iPhone"{
            deviceType = "iPHONE"
        }
        if deviceType == "iPad"{
            deviceType = "iPAD"
        }

        let addToWatchlistAttributes: [String: Any] = [
            "type": deviceType,
            "category": self.content?.categories ?? "",
            "os": "iOS",
            "content_title": self.content?.title ?? ""
        ]
      //  AnalyticsHandler.trackMoEngageEvent(eventName: "Add_To_Watchlist", attributes: addToWatchlistAttributes)

        if let user_id = Globals.loggedInUser?.id
        {
            if let cont = content {
                HomeRequest().addToWatchList(userId: "\(user_id)", contentId: cont.id, categoryId:cont.category_ids?[0] ?? "") { (response, error) in
                    
                    DispatchQueue.main.async {
                        
                        if let e = error {
                            print("addToWatchList response - \(e)")
                            
                            Toast.show(message: "\(e)", controller: UIApplication.topViewController()!)

                            //Utils.showMessagePop(message: "\(e)", type: 1)
                        }
                        else {
                            self.newContentDetail?.favroite_content?.totalcount = 1
//                            self.userBehaviour?.behaviour?.favorite = "1"

                            self.buttonWatchList.setImage(UIImage(named: "check_mark"), for: UIControl.State.normal)
                            self.lableWatchlist.text = "Added To Watchlist"
                            
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "UpdateWatchListNotification"), object: nil, userInfo: nil)

                            Toast.showToast(message: "Added to watchlist", controller: UIApplication.topViewController()!)

                            //Utils.showMessagePop(message: "Added to watchlist", type: 2)
                        }
                    }
                }
            }
        }
    }
    
	@IBAction func addToWatchList(_ button : UIButton) {
        
//            let _ = Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
//            Utils.checkUserSubscribeVaildityPush(viewController: viewController!)

            
        if Globals.isloggedIn == false
        {
            delegate?.pauseVideoOnNavigate()
            let story = UIStoryboard(name: "Login", bundle: nil)
            let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
            let navigationController = UINavigationController(rootViewController: vc)
            navigationController.modalPresentationStyle = .fullScreen
            UIApplication.topViewController()?.present(navigationController, animated: true)
            //Utils.showMessagePop(message: "", type: 0)
        }
        else {
            if (Globals.loggedInUser?.id) != nil
            {
                if content != nil {
                    
                    DispatchQueue.main.async {
                        if self.newContentDetail?.favroite_content?.totalcount != 1
                        {
                            
                            self.showConfirmationaPopupToAddContentWatchList()

                        }
                        else {
                            self.showConfirmationaPopupToRemoveContentWatchList()
                        }
                    }
                }
                
    
                let analyticsManager = AnalyticsManager.shared
                analyticsManager.logEvent(eventId: "ADD_TO_FAVOURITES", parameters: [
                    "user-Id": "\(Globals.loggedInUser?.id ?? 0)",
                    "Device": "ios" as NSObject
                ])
                
                
            }
            else {
                Utils.showAlert(message: "Invalid user" , completion: nil)
            }
        }
	}
	
    func registerClick() {
        let story = UIStoryboard(name: "Login", bundle: nil)
        let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
        let navigationController = UINavigationController(rootViewController: vc)
        navigationController.modalPresentationStyle = .fullScreen
        UIApplication.topViewController()?.present(navigationController, animated: true)
    }
    
    
    
    @IBAction func subscribeButton(_ sender: UIButton) {
        
        sender.isEnabled = false
                   
        defer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
        sender.isEnabled = true
           }
        }
//        if let user_id = Globals.loggedInUser?.id {
//            if self.content != nil {
//                let package = Globals.activeSubscribe?.packages_list
//                print(package)
//                if package?.count ?? 0 >= 1{
//                    subscribeButton.isHidden = true
//                }
//                else{
////                    subscribeButton.isHidden = false
//                    if let vc = UIStoryboard(name: "Login", bundle: nil).instantiateViewController(withIdentifier: "SubscriptionViewController") as? SubscriptionViewController{
//                        
//                    }
//                    
//                }
////                for i in 0..<package!.count{
////                    let contId = package![i].content_id
////                    print(contId)
////                    let packageMode = package![i].package_mode
////                    print(packageMode)
////                    if contentId == contId{
////                        subscribeButton.isHidden = true
////                    }
////                    else{
////                        subscribeButton.isHidden = false
////                    }
////                }
//                
////                Globals.loadTime = Date().currentTimeMillis()
////                let story = UIStoryboard(name: "Login", bundle: nil)
////                guard let vc = story.instantiateViewController(withIdentifier: "SubscriptionViewController") as? SubscriptionViewController else {
////                    return // Make sure SubscriptionViewController is correctly set in storyboard
////                }
////                vc.contentDataPass = self.content
////                let nav = UINavigationController(rootViewController: vc)
////                nav.modalPresentationStyle = .fullScreen
////                // Set isModalInPresentation to true to prevent dismissal by swipe down
////                nav.isModalInPresentation = true
////                UIApplication.topViewController()?.present(nav, animated: true)
////                if let iosRentalPopup = Globals.appConfig?.Others {
////                    if iosRentalPopup.is_allow == 1 {
////                        Utils.showMessagePop(message: iosRentalPopup.text ?? "", type: 1)
////                    }
////                }
//
//                return
//            }
//        }
//        else {
//            let story = UIStoryboard(name: "Login", bundle: nil)
//            let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
//            let navigationController = UINavigationController(rootViewController: vc)
//            navigationController.modalPresentationStyle = .fullScreen
//            UIApplication.topViewController()?.present(navigationController, animated: true)
//            return
//        }
//
//        print("Subscribe Button Tapped")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [self] in
            delegate?.didTapSubscribeButton(for: content)
        }
    }
    
    
    
    
	@IBAction func showTrailer(_ button : UIButton) {
        UserDefaults.standard.set(false, forKey: "isAgeGroup18")

        if let url = self.content?.trailer_url {
            
            let isAgeGroup18 = UserDefaults.standard.bool(forKey: "isAgeGroup18")
            print ("User Age : \(isAgeGroup18) \n Content age group : \(self.content?.age_group ?? "")")
            
            let age = content?.age_group
            if (age == "18" || age == "-1" || age == "")  && isAgeGroup18 == false && (Globals.isSubscribe == false)
            {
                if (Globals.loggedInUser != nil) {
                    if let controller = self.viewController as? ContentDetailViewController {
                        controller.startVideo(url: url, id: self.content?.id ?? "", isTrailer: true)
                    }
                }
                else {
                    Utils.showAgeConsultPage(from: self.viewController!, controller: self)
                }
            }
            else {

                if Globals.isSubscribe && Globals.isParentalLockEnabled {
                    
                    if Globals.loggedInUser?.restriction_level == -1 {
                        Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                    }
                    else if Globals.loggedInUser?.restriction_level == 999 {
                        if let controller = self.viewController as? ContentDetailViewController {
                            
                            controller.startVideo(url: url, id: self.content?.id ?? "", isTrailer: true)
                        }
                    }
                    else if (Globals.loggedInUser?.restriction_level ?? 0) < 999
                    {
                        if Int(content?.age_group ?? "") == 999 {
                            if let controller = self.viewController as? ContentDetailViewController {
                                
                                controller.startVideo(url: url, id: self.content?.id ?? "", isTrailer: true)
                            }
                        }
                        else if Int(content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content?.age_group ?? "") == -1
                        {
                            Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                            
                        }
                        else{
                            if let controller = self.viewController as? ContentDetailViewController {
                                
                                controller.startVideo(url: url, id: self.content?.id ?? "", isTrailer: true)
                            }
                        }
                    }
                }
                else {
                    if let controller = self.viewController as? ContentDetailViewController {
                        controller.startVideo(url: url, id: self.content?.id ?? "", isTrailer: true)
                    }
                }
            }
        }
	}

    func displayDropDown(options: Array<String>, buttonView : UIButton) {
        let array =  options.filter { content in
            content.count > 0
        }
        dropDown.dataSource = array
        dropDown.anchorView = buttonView // UIView or UIBarButtonItem
        dropDown.topOffset = CGPoint(x: 0, y:(buttonView.bounds.height))
        dropDown.bottomOffset = CGPoint(x: 0, y:(buttonView.bounds.height + 2))
        dropDown.width = buttonView.bounds.width * 3
        dropDown.cellHeight = 35

        dropDown.backgroundColor = .darkGray
        dropDown.textColor = .white
        dropDown.dimmedBackgroundColor = UIColor(white: 0, alpha: 0.5)

        dropDown.selectionAction = { (index: Int, item: String) in
          print("Selected item: \(item) at index: \(index)")
            
            buttonView.setTitle(item, for: .normal)
            //self.queryType = item
            switch buttonView {
            case self.buttonDownload:
                if item == "Pause"{
                    self.buttonDownload.setImage(UIImage(named: "ic_pauseNew"), for: UIControl.State.normal)
                    self.dropArray[0] = "Resume"
                    if let cont = self.content?.id{
                        self.pauseResumeVideoDownload(strContentId: cont, isPauseDownload: true)
                    }
                }else if item == "Resume"{
                    self.buttonDownload.setImage(UIImage(named: "ic_download"), for: UIControl.State.normal)
                    self.dropArray[0] = "Pause"
                    if let cont = self.content?.id{
                        self.pauseResumeVideoDownload(strContentId: cont, isPauseDownload: false)
                    }
                }else if item == "Cancel"{
                    //self.buttonDownload.setImage(UIImage(named: "ic_download3"), for: UIControl.State.normal)
                    self.dropArray = ["Pause", "Cancel", "Download"]
                    if let cont = self.content?.id{
                        print("cancel DownloadingID ----",cont)
                        self.CancelVideoDownload(strContentId: cont)
                    }
                }
                    
                else if item == "Download"{
                    let storyboard = UIStoryboard(name: "Home", bundle: nil)
                    let downloadController = storyboard.instantiateViewController(withIdentifier: "DownloadCarbonkitViewController") as! DownloadCarbonkitViewController
                    downloadController.isformpush = true
//                    downloadController.selectedTab = 3
                    self.viewController?.navigationController?.pushViewController(downloadController, animated: true)
                }
                print("Hello: ", item)
            default:
                print("No valid options")
            }
        }
        dropDown.show()
    }
    func pauseResumeVideoDownload(strContentId : String, isPauseDownload : Bool) {
        AssetPersistenceManager.sharedManager.pauseOrResumeDownloadWithContentId(strContentId, shouldPause: isPauseDownload)
    }
    func CancelVideoDownload(strContentId : String) {
        AssetPersistenceManager.sharedManager.cancelDownloadWithContentId(strContentId)
        restoreDownloadState()
    }
    private func addObservers() {
            NotificationCenter.default.addObserver(self, selector: #selector(handleAssetDownloadStateChanged(_:)), name: .AssetDownloadStateChanged, object: nil)
            NotificationCenter.default.addObserver(self, selector: #selector(handleAssetDownloadProgress(_:)), name: .AssetDownloadProgress, object: nil)
        }
        
    private func removeObservers() {
            NotificationCenter.default.removeObserver(self, name: .AssetDownloadStateChanged, object: nil)
            NotificationCenter.default.removeObserver(self, name: .AssetDownloadProgress, object: nil)
        }
  
    public func restoreDownloadState() {
            guard let contentId = content?.id else { return }
            
            AssetPersistenceManager.sharedManager.downloadState(for: contentId) { [weak self] downloadState in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    switch downloadState {
                    case .downloaded:
//                        self.buttonDownload.isHidden = true
                        self.buttonDownload.isHidden = false
                        self.lableDownload.text = "Downloaded"
                        self.buttonDownload.progress = 0.0
                        self.buttonDownload.setImage(UIImage(named: "check_mark"), for: .normal)
                        self.buttonDownload.isUserInteractionEnabled = false
                        
                    case .downloading:
                        self.buttonDownload.isHidden = false
                        self.buttonDownload.setImage(UIImage(named: "ic_download"), for: .normal)
                        self.lableDownload.text = "Downloading"
                        self.addObservers()
                        
                    case .queued:
                        self.buttonDownload.isHidden = false
                        self.buttonDownload.progress = 0.0
                        self.buttonDownload.setImage(UIImage(named: "ic_cancel"), for: UIControl.State.normal)
                        self.buttonDownload.isUserInteractionEnabled = true
                        self.lableDownload.text = "In Queue"
                        
                    case .notDownloaded:
                        self.buttonDownload.setImage(UIImage(named: "ic_download"), for: .normal)
                        self.lableDownload.text = "Download"
                        self.buttonDownload.progress = 0.0
                        self.buttonDownload.isUserInteractionEnabled = true
                    case .Paused:
                        self.buttonDownload.setImage(UIImage(named: "ic_pauseNew"), for: .normal)
                        self.lableDownload.text = "Pause"
                        self.buttonDownload.isUserInteractionEnabled = true
                    }
                }
            }
        }
    @objc private func handleAssetDownloadStateChanged(_ notification: Notification) {
               guard let assetcontentId = notification.userInfo?[Asset.Keys.strContentId] as? String,
                     let downloadStateRawValue = notification.userInfo?[Asset.Keys.downloadState] as? String,
                     let downloadState = Asset.DownloadState(rawValue: downloadStateRawValue),
                     let asset = asset, asset.stream.strContentId ==  assetcontentId else { return }
               
               DispatchQueue.main.async {
                   switch downloadState {
                   case .downloading:
                       self.buttonDownload.isHidden = false
                       self.lableDownload.text = "Downloading"
                       self.buttonDownload.setImage(UIImage(named: "ic_download"), for: .normal)
                       if let localPath = notification.userInfo![Asset.Keys.localPath]{
                           let streams = Stream(name: "", playlistURL: (localPath as! URL).absoluteString,strContentId : assetcontentId)
                                let urlAsset = AVURLAsset(url: localPath as! URL)
                                self.asset = Asset(stream: streams, urlAsset: urlAsset)
                                       }
                   case .queued:
                       self.buttonDownload.isHidden = false
                       self.lableDownload.text = "In Queue"
                       self.buttonDownload.setImage(UIImage(named: "ic_cancel"), for: UIControl.State.normal)
                   case .downloaded:
    
                           if self.content?.is_group == "0"{
                               self.buttonDownload.isHidden = false
                               self.lableDownload.text = "Downloaded"
                               self.buttonDownload.progress = 0.0
                               DispatchQueue.main.async { [self] in
                                   let type = self.content?.categories.lowercased()
                                   let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: self.content?.layout_thumbs ?? Array<ModelHomeContentLayoutThumbs>(), layout: "rectangle_16x9")
                                   
                                   
                                   
                                   let imageUrl = imagePath
                                   convertImageUrlToBase64(imageUrl: imageUrl!) { base64String in
                                       if let base64String = base64String {
                                           print("Base64 String: \(base64String)")
                                           
                                           
                                           // Check if the content already exists in Core Data
                                           CoreDataHandler().fetchDownloadedUrl("DownloadContentModel") { [weak self] localAssets in
                                               guard let self = self else { return }
                                               
                                               // Remove existing entries for this content ID
                                               for content in localAssets {
                                                   if let strContentId = content.value(forKey: "contentId") as? String, strContentId == self.content?.id {
                                                       CoreDataHandler().deleteDownloadedUrl(by: strContentId)
                                                   }
                                               }
                                               
                                               CoreDataHandler().saveDownloadedUrl(asset.urlAsset.url.absoluteString, contentId: self.content?.id ?? "", seasonId: self.content?.season_id ?? "", seasonName: self.content?.groupInfo?.name ?? "", seasonTitle: self.content?.groupInfo?.child?.first?.title ?? "", desc: self.content?.season_des ?? "", title: self.content?.title ?? "",meta: self.content?.des ?? "", mediaThumb: base64String, mediaDuration: self.content?.duration ?? "", langId: "", lang: "", is_group: self.content?.is_group ?? "", ageRated: self.episode?.age_group ?? "",type: type ?? "", contentDetails: self.content ?? ModelContentDetail(), episodeData: self.episode ?? ModelSeasonEpisode(), seriesTitle: self.content?.series_title ?? "", episodeNumber: self.content?.episode_number ?? "")
                                           }
                                       }
                                   }
                                   self.buttonDownload.isHidden = false
                                   self.buttonDownload.progress = 0.0
                                   self.buttonDownload.setImage(UIImage(named: "check_mark"), for: .normal)
                                   self.lableDownload.text = "Downloaded"
                                   
                                   //  AssetPersistenceManager.sharedManager.handleNextInQueue()
                               }
                           
                       }
                   case .notDownloaded:
                       self.buttonDownload.isHidden = false
                       self.lableDownload.text = "Download"
                       self.buttonDownload.progress = 0.0
                   case .Paused:
                       self.buttonDownload.setImage(UIImage(named: "ic_pauseNew"), for: .normal)
                       self.lableDownload.text = "Pause"
                       self.buttonDownload.isUserInteractionEnabled = true
                   }
                   self.DownloadDelegate?.assetListTableViewCell(self, downloadStateDidChange: downloadState)
               }
           }
        
    func convertImageUrlToBase64(imageUrl: String, completion: @escaping (String?) -> Void) {
        guard let url = URL(string: imageUrl) else {
            completion(nil)
            return
        }

        // Download the image data
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let imageData = data, error == nil else {
                completion(nil)
                return
            }

            // Convert image data to Base64 string
            let base64String = imageData.base64EncodedString()
            completion(base64String)
        }.resume()
    }

	@IBAction func downloadVideo(_ button : UIButton) {
        
        if !Globals.isloggedIn {
            print("Not LoggedIn")
            
            delegate?.navigateToSubscriptionPage()
            //Utils.showMessagePop(message: "Please Login to Download", type: 1)
        } else if !Globals.isSubscribe{
//            Utils.showMessagePop(message: "Please Subscribe to Download", type: 1)
            
            delegate?.navigateToSubscriptionPage()
        }
        else{
            print("LoggedIn")
//        if let rental = content?.rental{
//            if rental > 0{
                //                Utils.showMessagePop(message: "Rental Content is not downloadable before purchase", type: 1)
                
                
                
                
                if let user_id = Globals.loggedInUser?.id {
//                    if self.content?.rental != 0 {
                        let package = Globals.activeSubscribe?.packages_list
                        print(package)
                        for i in 0..<package!.count{
                            let contId = package![i].content_id
                            print(contId)
                            let packageMode = package![i].package_mode
                            print(packageMode)
                            if content?.id == contId{
//                                btnRentOut.isHidden = true
                                
                                guard let contentId = content?.id else { return }
                                
                                AssetPersistenceManager.sharedManager.downloadState(for: contentId) { [weak self] downloadState in
                                    guard let self = self else { return }
                                    DispatchQueue.main.async {
                                        switch downloadState {
                                        case .downloaded:
                                            self.buttonDownload.isUserInteractionEnabled = false
                                            
                                        case .downloading:
                                            self.displayDropDown(options: self.dropArray, buttonView: button)
                                            
                                        case .queued:
                                            self.CancelVideoDownload(strContentId: contentId)
                                        case .notDownloaded:
                                            self.parentEnable(Button: button)
                                        case .Paused:
                                            self.displayDropDown(options: ["Resume","Cancel","Download"], buttonView: button)
                                        }
                                    }
                                }
                                
                            }
                            else{
//                                btnRentOut.isHidden = false
//                                Utils.showMessagePop(message: "Rental Content is not downloadable before purchase", type: 1)
                                print("Here on Collection Cell Content Detail")
                                guard let contentId = content?.id else { return }
                                
                                AssetPersistenceManager.sharedManager.downloadState(for: contentId) { [weak self] downloadState in
                                    guard let self = self else { return }
                                    DispatchQueue.main.async {
                                        switch downloadState {
                                        case .downloaded:
                                            self.buttonDownload.isUserInteractionEnabled = false
                                            
                                        case .downloading:
                                            self.displayDropDown(options: self.dropArray, buttonView: button)
                                            
                                        case .queued:
                                            self.CancelVideoDownload(strContentId: contentId)
                                        case .notDownloaded:
                                            self.parentEnable(Button: button)
                                        case .Paused:
                                            self.displayDropDown(options: ["Resume","Cancel","Download"], buttonView: button)
                                        }
                                    }
                                }
                                
                            }
                        }
                        
//                    }
                }
                
                
                
//            }
            else{
                guard let contentId = content?.id else { return }
                
                AssetPersistenceManager.sharedManager.downloadState(for: contentId) { [weak self] downloadState in
                    guard let self = self else { return }
                    DispatchQueue.main.async {
                        switch downloadState {
                        case .downloaded:
                            self.buttonDownload.isUserInteractionEnabled = false
                            
                        case .downloading:
                            self.displayDropDown(options: self.dropArray, buttonView: button)
                            
                        case .queued:
                            self.CancelVideoDownload(strContentId: contentId)
                        case .notDownloaded:
                            self.parentEnable(Button: button)
                        case .Paused:
                            self.displayDropDown(options: ["Resume","Cancel","Download"], buttonView: button)
                        }
                    }
                }
            }
            
//        }
    }
    }
    /*{
        if Globals.isloggedIn == false
        {
            
            self.downloadProgressView.progress = 0.0
            self.downloadProgressView.isHidden = true
            
            let story = UIStoryboard(name: "Login", bundle: nil)
            let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
            let navigationController = UINavigationController(rootViewController: vc)
            navigationController.modalPresentationStyle = .fullScreen
            UIApplication.topViewController()?.present(navigationController, animated: true)
            //Utils.showMessagePop(message: "", type: 0)
        }
        else if  Globals.isSubscribe == false {
            self.downloadProgressView.progress = 0.0
            self.downloadProgressView.isHidden = true
            if let cont = content {
                Utils.showMessagePop(message: "Please subscribe to continue download \(cont.title)", type: 3)
            }
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pauseVideoPlayerNotification"), object: nil, userInfo: nil)

        }
        else {
            if let cont = content {
                
                //let type = cont.categories.lowercased()
                let isAlreadyDownloaded = !DownloadController().isContentDownloaded(content: cont).isEmpty
                if isAlreadyDownloaded == false {
                    
                    self.buttonDownload.isEnabled = false
                    
                    let savedQuality = UserDefaults.standard.object(forKey: "DefaultDownloadQuality")
                    if savedQuality == nil
                    {
                        let story = UIStoryboard(name: "Home", bundle: nil)
                        if let vc = story.instantiateViewController(withIdentifier: "DownloadSettingPopupViewController") as? DownloadSettingPopupViewController {
                            vc.modalPresentationStyle = .overCurrentContext
                            vc.modalTransitionStyle = .crossDissolve
                            vc.delegate = self
                            UIApplication.topViewController()?.present(vc, animated: true, completion: {
                                
                            })
                        }
                    }
                    else {
                        let defaultQuality = savedQuality as! String
                        self.selectedDownloadQuality(selectedOption: defaultQuality)
                    }
                }
                else {
                    if DownloadController().removeContent(contentId: cont.cid, contentCategory: cont.categories)
                    {
                        self.buttonDownload.setImage(UIImage(named: "ic_download"), for: UIControl.State.normal)
                        self.lableDownload.text = "Download"
                    }

                }
            }
        }
		
	}*/
	
    func parentEnable(Button: UIButton){
    if Globals.isSubscribe && Globals.isParentalLockEnabled {
        
        if Globals.loggedInUser?.restriction_level == -1 {
            DispatchQueue.main.async {// All content restrict = -1
//                            self.backButton.isUserInteractionEnabled = true
                Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
            }
        }
        else if Globals.loggedInUser?.restriction_level == 999 {            // No restrictions = 999
            //                DispatchQueue.main.async {
            //                    self.activityIndicator.startAnimating()
            //                }
            self.startDownload(Button: Button)
        }
        else if (Globals.loggedInUser?.restriction_level ?? 0) < 999            //999 se small ->
        {
            if Int(content?.age_group ?? "") == 999 || Int(self.content?.age_group ?? "") == 999{
                // content age group == 999 -> No retriction
                //                    DispatchQueue.main.async {
                //                        self.activityIndicator.startAnimating()
                //                    }
                self.startDownload(Button: Button)
            }
            else if Int(content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content?.age_group ?? "") == -1  || Int(self.content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.content?.age_group ?? "") == -1                      //
            {
                DispatchQueue.main.async {// All content restrict = -1
//                                self.backButton.isUserInteractionEnabled = true
                    Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                }
                
            }
            else{
                //                    DispatchQueue.main.async {
                //                        self.activityIndicator.startAnimating()
                //                    }
                self.startDownload(Button: Button)
            }
        }
    }
        else if !Globals.isSubscribe && Globals.isParentalLockEnabled {
            
            if Globals.loggedInUser?.restriction_level == -1 {
                DispatchQueue.main.async {// All content restrict = -1
    //                            self.backButton.isUserInteractionEnabled = true
                    Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                }
            }
            else if Globals.loggedInUser?.restriction_level == 999 {            // No restrictions = 999
                //                DispatchQueue.main.async {
                //                    self.activityIndicator.startAnimating()
                //                }
                self.startDownload(Button: Button)
            }
            else if (Globals.loggedInUser?.restriction_level ?? 0) < 999            //999 se small ->
            {
                if Int(content?.age_group ?? "") == 999 || Int(self.content?.age_group ?? "") == 999{
                    // content age group == 999 -> No retriction
                    //                    DispatchQueue.main.async {
                    //                        self.activityIndicator.startAnimating()
                    //                    }
                    self.startDownload(Button: Button)
                }
                else if Int(content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(content?.age_group ?? "") == -1  || Int(self.content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.content?.age_group ?? "") == -1                      //
                {
                    DispatchQueue.main.async {// All content restrict = -1
    //                                self.backButton.isUserInteractionEnabled = true
                        Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                    }
                    
                }
                else{
                    //                    DispatchQueue.main.async {
                    //                        self.activityIndicator.startAnimating()
                    //                    }
                    self.startDownload(Button: Button)
                }
            }
            
        }else{
            self.startDownload(Button: Button)
        }
    
    }
    func startDownload(Button : UIButton){
        guard let contentId = content?.id else { return }
        
        AssetPersistenceManager.sharedManager.downloadState(for: contentId) { [weak self] downloadState in
                            guard let self = self else { return }
                            DispatchQueue.main.async { [self] in
                                switch downloadState {
                                case .downloaded:
                                    self.buttonDownload.isUserInteractionEnabled = false
        
                                case .downloading:
                                    self.displayDropDown(options: self.dropArray, buttonView: Button)
        
                                case .queued:
                                    self.CancelVideoDownload(strContentId: contentId)
                                case .notDownloaded:
                                    if Globals.isloggedIn == false
                                    {
                                        self.buttonDownload.progress = 0.0
                                        self.buttonDownload.isHidden = false
                                        Utils.showMessagePop(message: "Please subscribe to continue download", type: 0)
                                    }
//                                    else if  Globals.isSubscribe == false {
//                                        self.buttonDownload.progress = 0.0
//                                        self.buttonDownload.isHidden = false
//                                        if let cont = self.content {
//                                            Utils.showMessagePop(message: "Please subscribe to continue download \(cont.title)", type: 3)
//                                        }
//                                    }
                                    else if Globals.isParentalLockEnabled{
                                        print("Rental")
                                        if Globals.loggedInUser?.restriction_level == -1 {
                                            Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                                        }
                                        else if Globals.loggedInUser?.restriction_level == 999 {
                                            self.getDownloadData()
                                        }
                                        else if (Globals.loggedInUser?.restriction_level ?? 0) < 999
                                        {
                                            if Int(self.content?.age_group ?? "") == 999 {
                                                self.getDownloadData()
                                            }
                                            else if Int(self.content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.content?.age_group ?? "") == -1
                                            {
                                                Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
        
                                            }
                                            else{
                                                self.getDownloadData()
                                            }
                                        }
                                    }
        
                                    else {
                                        if Globals.isSubscribe && Globals.isParentalLockEnabled {
        
                                            if Globals.loggedInUser?.restriction_level == -1 {
                                                Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
                                            }
                                            else if Globals.loggedInUser?.restriction_level == 999 {
                                                self.getDownloadData()
                                            }
                                            else if (Globals.loggedInUser?.restriction_level ?? 0) < 999
                                            {
                                                if Int(self.content?.age_group ?? "") == 999 {
                                                    self.getDownloadData()
                                                }
                                                else if Int(self.content?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.content?.age_group ?? "") == -1
                                                {
                                                    Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
        
                                                }
                                                else{
                                                    self.getDownloadData()
                                                }
                                            }
                                        }
                                        else {
                                            self.getDownloadData()
                                        }
                                    }
        
                                case .Paused:
                                    self.buttonDownload.setImage(UIImage(named: "ic_pauseNew"), for: .normal)
                                    self.lableDownload.text = "Pause"
                                    self.buttonDownload.isUserInteractionEnabled = true
                                }
                            }
                        }
    }
    func getDownloadData(){
        if let cont = self.content {
            self.buttonDownload.isEnabled = true
            
            let savedQuality = UserDefaults.standard.object(forKey: "DefaultDownloadQuality")
            if savedQuality == nil
            {
                let story = UIStoryboard(name: "Home", bundle: nil)
                if let vc = story.instantiateViewController(withIdentifier: "DownloadSettingPopupViewController") as? DownloadSettingPopupViewController {
                    vc.modalPresentationStyle = .overCurrentContext
                    vc.modalTransitionStyle = .crossDissolve
                    vc.delegate = self
                    UIApplication.topViewController()?.present(vc, animated: true, completion: {
                        
                    })
                }
            }
            else {
                let defaultQuality = savedQuality as! String
                self.selectedDownloadQuality(selectedOption: defaultQuality)
            }
            
        }
    }
	@IBAction func shareVideo(_ button : UIButton) {
		
        if let contentt = self.content {
               NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pauseVideoPlayerNotification"), object: nil)

               if let shareURL = URL(string: contentt.share_url) {

                   var objectsToShare = [Any]()
                   objectsToShare.append("Mastii")
                   objectsToShare.append(contentt.title)
                   objectsToShare.append(shareURL)

                   let activityVC = UIActivityViewController(activityItems: objectsToShare, applicationActivities: nil)

                   activityVC.completionWithItemsHandler = { activityType, completed, returnedItems, error in
                       NotificationCenter.default.post(name: NSNotification.Name(rawValue: "savePlayerState"), object: nil, userInfo:nil)
                   }

                   self.delegate?.ShareOptionClicked(object: activityVC)
                   if isPad {
                       activityVC.popoverPresentationController?.sourceView = button
                   }
                   self.viewController?.present(activityVC, animated: true, completion: nil)
               } else {
                   print("share url not valid = \(contentt.share_url)")
               }
           }
	}
	
	@IBAction func showMoreSynopsis(_ button : UIButton) {
		if (moreSelected == false) {
//			lableSynopsis.numberOfLines = 0
            lableDirector.isHidden = true
            lablePlot.isHidden = true
            labelContext.isHidden = true
            labelTheme.isHidden = true
            labelTone.isHidden = true
            labelAudiance.isHidden = true
		}else {
//			lableSynopsis.numberOfLines = 0
            lableDirector.isHidden = false
            lablePlot.isHidden = false
            labelContext.isHidden = false
            labelTheme.isHidden = false
            labelTone.isHidden = false
            labelAudiance.isHidden = false
		}
        moreSelected = !moreSelected
        hideUnhideDetailsOptions()
		DispatchQueue.main.async {
			
			if let controller = self.viewController as? ContentDetailViewController {
				
                controller.synopsisExpend(expend: self.moreSelected)
			}
		}
	}
    
    func hideUnhideDetailsOptions(){
        
        if lableSynopsis.text == "Synopsis: " || lableSynopsis.text == ""{
            lableSynopsis.isHidden = true
        }else{
            lableSynopsis.isHidden = false
        }
        if lablePlot.text == "Content advisory: " || lablePlot.text == "" || moreSelected == false {
            lablePlot.isHidden = true
        }else{
            lablePlot.isHidden = false
        }
        if lableDirector.text == "Director: " || lableDirector.text == "" || moreSelected == false {
            lableDirector.isHidden = true
        }else{
            lableDirector.isHidden = false
        }
        if labelContext.text == "Context: " || labelContext.text == "" || moreSelected == false{
            labelContext.isHidden = true
        }else{
            labelContext.isHidden = false
        }
        if labelTheme.text == "Theme: " || labelTheme.text == "" || moreSelected == false {
            labelTheme.isHidden = true
        }else{
            labelTheme.isHidden = false
        }
        if labelTone.text == "Tone and Impact: " || labelTone.text == "" || moreSelected == false{
            labelTone.isHidden = true
        }else{
            labelTone.isHidden = false
        }
        if labelAudiance.text == "Target Audience: " || labelAudiance.text == "" || moreSelected == false{
            labelAudiance.isHidden = true
        }else{
            labelAudiance.isHidden = false
        }
        
    }
}

extension CollectionCellContentDetail :DownloadSettingPopupViewControllerDelegate
{
    func dismissDownloadSettingPop() {
        DispatchQueue.main.async {
//            self.downloadProgressView.progress = 0.0
//            self.downloadProgressView.isHidden = true
            self.buttonDownload.isEnabled = true

        }
    }
    
    func selectedDownloadQuality(selectedOption: String) {
        guard let cont = content else {
            buttonDownload.isEnabled = true
            return
        }

//            getStreamURL(cat_id: cont.id) { [weak self] objUrl in
//                guard let self = self else { return }
             let strUrl = cont.hls_url

            let aryURLComponents = (strUrl as String).components(separatedBy: "hls/")
            let streamName = aryURLComponents[1]
            let playlistURL = strUrl

            if AssetPersistenceManager.sharedManager.isAnyDownloadInProgress() {
                self.queueDownload(streamName: streamName, playlistURL: playlistURL, contentId: cont.id )
                DispatchQueue.main.async {
                    self.buttonDownload.isHidden = false
                    self.lableDownload.text = "In Queue"
                    self.buttonDownload.progress = 0.0
                    self.buttonDownload.setImage(UIImage(named: "ic_cancel_1"), for: UIControl.State.normal)
                    self.buttonDownload.isUserInteractionEnabled = true
                }
                print("Added to queue: \(streamName)")
            } else {
                self.startDownload(streamName: streamName, playlistURL: playlistURL, contentId: cont.id)
            }
       // }
    }
    
    
    private func startDownload(streamName: String, playlistURL: String, contentId: String) {
           let streams = Stream(name: streamName, playlistURL: playlistURL, strContentId: contentId)
           let urlAsset = AVURLAsset(url: URL(string: playlistURL)!)
           self.asset = Asset(stream: streams, urlAsset: urlAsset)
           self.isdownloadComplete = false
           AssetPersistenceManager.sharedManager.downloadStream(for: self.asset!)
       }

       private func queueDownload(streamName: String, playlistURL: String, contentId: String) {
           let streams = Stream(name: streamName, playlistURL: playlistURL, strContentId: contentId)
           let urlAsset = AVURLAsset(url: URL(string: playlistURL)!)
           let asset = Asset(stream: streams, urlAsset: urlAsset)

           AssetPersistenceManager.sharedManager.pendingDownloadsQueue.append(asset)
       }
       
       private func handleNextInQueue() {
           if let nextAsset = AssetPersistenceManager.sharedManager.pendingDownloadsQueue.first {
               AssetPersistenceManager.sharedManager.pendingDownloadsQueue.removeFirst()
               startDownload(streamName: nextAsset.stream.name, playlistURL: nextAsset.stream.playlistURL, contentId: nextAsset.stream.strContentId)
           }
       }
    
}
class MyCircularProgressButton2 : UIButton {
    var progress : Float = 0 {
        didSet {
            self.shapelayer?.strokeEnd = CGFloat(self.progress)
        }
    }
    private weak var shapelayer : CAShapeLayer?
    
    override func layoutSubviews() {
        super.layoutSubviews()
        guard shapelayer == nil else {return}
        let layer = CAShapeLayer()
        layer.frame = self.bounds
        layer.lineWidth = 3
        layer.lineCap = .round
        layer.fillColor = nil
        layer.strokeColor = UIColor.systemOrange.cgColor
        let b = UIBezierPath(ovalIn: self.bounds.insetBy(dx: 3, dy: 3))
        layer.path = b.cgPath
        layer.strokeStart = 0
        layer.strokeEnd = 0
        layer.setAffineTransform(CGAffineTransform(rotationAngle: -.pi/2.0))
        self.layer.addSublayer(layer)
        self.shapelayer = layer
    }
    
    

    // Example usage:
//    if let fileURL = Bundle.main.url(forResource: "example", withExtension: "txt") {
//        let fileName = "example.txt"
//        copyFileToDocumentsDirectory(from: fileURL, with: fileName)
//    }

}

protocol ContentDetailDownloadDelegate: class {

    func assetListTableViewCell(_ cell: CollectionCellContentDetail, downloadStateDidChange newState: Asset.DownloadState)
}
