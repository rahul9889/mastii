//
//  ShowsDetailTableCellSeason.swift
//  altb
//
//  Created by Raju Panwar on 09/10/22.
//

import Foundation
import AVKit
import UIKit
import WLM3U
import CoreData
//import RealmSwift
import FirebaseAnalytics




class ShowsDetailTableCellSeason : UITableViewCell, ParentalLockValidatorDelegate{
    //MARK: This is used for get contentid of every content on the contentdetail view controller
    
//    var collectionCell: CollectionCellShowsDetail?
//    
//       func configure() {
//           if let parentVC = collectionCell?.parentViewController {
//               let contentIDs = parentVC.contentIDs
//               print("Content IDs: \(contentIDs)")
//           }
//       }
    
    
    
    
    func playContentValidate(validate: Bool) {
//        self.getDownloadData()
        if validate{
            print("download true")
            getDownloadData()
        }else{
            print("download false")
        }
//        print("Hello")
    }
    
    var downloadManager = DownloadManager() // Make sure to implement singleton or shared instance if needed

    @IBOutlet weak var viewShare: UIView!
    
    @IBOutlet weak var downloadView: UIView!
    
    
    @IBOutlet weak var adImage : UIImageView!

    @IBOutlet weak var stackViewOptions: UIStackView!
    @IBOutlet weak var lableTitle : UILabel!
    @IBOutlet weak var lableDuration : UILabel!
    @IBOutlet weak var lableUA : UILabel!
    @IBOutlet weak var lableDesc : UILabel!
    @IBOutlet weak var imageThumb : UIImageView!
    @IBOutlet weak var imagePremiumFree: UIImageView!
    @IBOutlet weak var imagePremium : UIImageView!
    @IBOutlet weak var buttonWatchList : UIButton!
    @IBOutlet weak var buttonDownload : MyCircularProgressButton!
    @IBOutlet weak var buttonShare : UIButton!
    @IBOutlet weak var downloadProgressView : UIProgressView!
    @IBOutlet weak var downloadTitleLabel: UILabel!
    let dropDown = DropDown()
    var dropArray = ["Pause", "Cancel", "Download"]
    @IBOutlet weak var labelWatchList : UILabel!
    
    
    @IBOutlet weak var backViewForNewRelease: UIView!
    
    @IBOutlet weak var newReleaseLabel: UILabel!
    
    var episode : ModelSeasonEpisode?
    var content : ModelContentDetail?
    var viewController : UIViewController?
    var isFavourite = false
    var isDownloadComplete = false
    
    var transactionList = [ModelTransactionHistory]()
    var currentPackage: ModelTransactionHistory?
    weak var delegate: ShowsDetailTableCellSeasonDelegate?
    var isdownloadComplete = false
    var DownloadState : Asset.DownloadState?
    

    var asset: Asset?{
        didSet{
            restoreDownloadState()
            addObservers()
            }
    }
    
//    var downloadComplete: ((String)->Void)?
    
    override class func awakeFromNib() {
        super.awakeFromNib()
//        buttonDownload.progress = episode?.fltDownloadProgress ?? 0.0
        DispatchQueue.main.asyncAfter(deadline: .now()+0.2) {
        }
    }
    

    override func prepareForReuse() {
        self.imageThumb.image = nil
//        self.imagePremium.isHidden = true
        self.isFavourite = false
        
    }
    deinit {
        removeObservers()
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
            guard let contentId = episode?.id else { return }
            
            AssetPersistenceManager.sharedManager.downloadState(for: contentId) { [weak self] downloadState in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    switch downloadState {
                    case .downloaded:
//                        self.buttonDownload.isHidden = true
                        self.buttonDownload.isHidden = false
                        self.downloadTitleLabel.text = "Downloaded"
                        self.buttonDownload.progress = 0.0
                        self.buttonDownload.setImage(UIImage(named: "check_mark"), for: .normal)
                        self.buttonDownload.isUserInteractionEnabled = false
                        
                    case .downloading:
                        self.buttonDownload.isHidden = false
                        self.buttonDownload.setImage(UIImage(named: "ic_download"), for: .normal)
                        self.downloadTitleLabel.text = "Downloading"
                        self.addObservers()
                        
                    case .queued:
                        self.buttonDownload.isHidden = false
                        self.buttonDownload.progress = 0.0
                        self.buttonDownload.setImage(UIImage(named: "ic_cancel_1"), for: UIControl.State.normal)
                        self.buttonDownload.isUserInteractionEnabled = true
                        self.downloadTitleLabel.text = "In Queue"
                        
                    case .notDownloaded:
                        self.buttonDownload.setImage(UIImage(named: "ic_download"), for: .normal)
                        self.downloadTitleLabel.text = "Download"
                        self.buttonDownload.progress = 0.0
                        self.buttonDownload.isUserInteractionEnabled = true
                    case .Paused:
                        self.buttonDownload.isHidden = false
                        self.buttonDownload.setImage(UIImage(named: "ic_pauseNew"), for: .normal)
                        self.downloadTitleLabel.text = "Pause"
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
                self.downloadTitleLabel.text = "Downloading"
                self.buttonDownload.setImage(UIImage(named: "ic_download"), for: .normal)
                if let localPath = notification.userInfo![Asset.Keys.localPath]{
                    let streams = Stream(name: "", playlistURL: (localPath as! URL).absoluteString,strContentId : assetcontentId)
                         let urlAsset = AVURLAsset(url: localPath as! URL)
                         self.asset = Asset(stream: streams, urlAsset: urlAsset)
                                }
            case .queued:
                self.buttonDownload.isHidden = false
                self.downloadTitleLabel.text = "In Queue"
                self.buttonDownload.setImage(UIImage(named: "ic_cancel_1"), for: UIControl.State.normal)
            case .downloaded:
               
                    if self.content?.is_group == "1"{
                    self.buttonDownload.isHidden = false
                    self.downloadTitleLabel.text = "Downloaded"
                    self.buttonDownload.progress = 0.0
                        DispatchQueue.main.async { [self] in
                            let type = self.episode?.categories.lowercased()
                            let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: self.episode?.layout_thumbs ?? Array<ModelHomeContentLayoutThumbs>(), layout: "rectangle_16x9")
                            
                            
                            
                            let imageUrl = imagePath
                            convertImageUrlToBase64(imageUrl: imageUrl!) { base64String in
                                if let base64String = base64String {
                                    print("Base64 String: \(base64String)")
                                    
                                    
                                    CoreDataHandler().fetchDownloadedUrl("DownloadContentModel") { [weak self] localAssets in
                                        guard let self = self else { return }
                                        
                                        // Remove existing entries for this content ID
                                        for content in localAssets {
                                            if let strContentId = content.value(forKey: "contentId") as? String, strContentId == self.episode?.id {
                                                CoreDataHandler().deleteDownloadedUrl(by: strContentId)
                                            }
                                        }
                                        
                                        
                                        CoreDataHandler().saveDownloadedUrl(asset.urlAsset.url.absoluteString, contentId: self.episode?.id ?? "", seasonId: self.episode?.season_id ?? "", seasonName: self.episode?.groupInfo?.name ?? "", seasonTitle: self.episode?.groupInfo?.child?.first?.title ?? "", desc: self.episode?.season_des ?? "", title: self.episode?.title ?? "",meta: self.episode?.des ?? "", mediaThumb: base64String, mediaDuration: self.episode?.duration ?? "", langId: "", lang: "", is_group: self.episode?.is_group ?? "", ageRated: self.episode?.age_group ?? "",type: type ?? "", contentDetails: self.content ?? ModelContentDetail(), episodeData: self.episode ?? ModelSeasonEpisode(), seriesTitle: self.content?.series_title ?? "", episodeNumber: self.content?.episode_number ?? "")
                                    }
                                }
                            }
                            
                            self.buttonDownload.isHidden = false
                            self.buttonDownload.progress = 0.0
                            self.buttonDownload.setImage(UIImage(named: "check_mark"), for: .normal)
                            self.downloadTitleLabel.text = "Downloaded"
                           // self.restoreDownloadState()
                            
                        }   //  AssetPersistenceManager.sharedManager.handleNextInQueue()
                    
                }
            case .notDownloaded:
                self.buttonDownload.isHidden = false
                self.downloadTitleLabel.text = "Download"
                self.buttonDownload.progress = 0.0
            case .Paused:
                self.buttonDownload.isHidden = false
                self.buttonDownload.setImage(UIImage(named: "ic_pauseNew"), for: .normal)
                self.downloadTitleLabel.text = "Pause"
                self.buttonDownload.isUserInteractionEnabled = true
            }
            self.delegate?.assetListTableViewCell(self, downloadStateDidChange: downloadState)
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
    
    
    
    @objc private func handleAssetDownloadProgress(_ notification: NSNotification) {
            guard let assetStreamContentId = notification.userInfo?[Asset.Keys.strContentId] as? String,
                  let asset = asset, asset.stream.strContentId == assetStreamContentId else { return }
            guard let progress = notification.userInfo?[Asset.Keys.percentDownloaded] as? Double else { return }
            if asset.stream.strContentId == self.episode?.id {
                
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
    
    func checkWatchlistStatus() {
        if Globals.isloggedIn == false
        {
            //Utils.showMessagePop(message: "", type: 0)
        }
        else {
            if let user_id = Globals.loggedInUser?.id
            {
                if let cont = self.episode {
              
                    DispatchQueue.global().async {
                        HomeRequest().getUserBehaviour(userId: "\(user_id)", contentId: cont.id) { (response, error) in
                            if let e = error {
                                print("addToWatchList response - \(e)")
                                DispatchQueue.main.async {
                              
                                    Utils.showMessagePop(message: "\(e)", type: 1)

                                }
                            }
                            else {
                                if let userBehaviour = response as? ModelUserBehaviour {
                          
                                    DispatchQueue.main.async {
                                        if userBehaviour.behaviour?.favorite == "1"{
                                            self.isFavourite = true
                                            self.buttonWatchList.isSelected = true
                                            self.labelWatchList.text = "Added To Watchlist"
                                        }
                                        else {
                                            self.isFavourite = false
                                            self.buttonWatchList.isSelected = false
                                            self.labelWatchList.text = "Watchlist"

                                        }
                                    }
                                }
                            }
                        }
                  
                    }
                }
            }
            else {
                Utils.showAlert(message: "Invalid user" , completion: nil)
            }
        }
    }
    
    @IBAction func addToWatchList(_ button : UIButton) {
        if Globals.isloggedIn == false
        {
            Utils.showMessagePop(message: "", type: 0)
        }
        else {
            if let userInfo = Globals.loggedInUser
            {
                print(userInfo)
                if let user_id = Globals.loggedInUser?.id
                {
                    if let cont = self.episode {
                  
                        if self.isFavourite == false
                        {
                          
                          
                            DispatchQueue.global().async {
          
                                HomeRequest().addToWatchList(userId: "\(user_id)", contentId: cont.id, categoryId:cont.category_ids[0]) { (response, error) in
               
              
                                    DispatchQueue.main.async {
                   
                  
                                        if let e = error {
                      
                                          print("addToWatchList response - \(e)")
                       
                                          Toast.show(message: "\(e)", controller: UIApplication.topViewController()!)

                                          //Utils.showMessagePop(message: "\(e)", type: 1)
                                        }
                                        else {
                                            self.isFavourite = true
                                            self.buttonWatchList.isSelected = true
                                            self.labelWatchList.text = "Added To Watchlist"

                       
                                            Toast.showToast(message: "Added to watchlist", controller: UIApplication.topViewController()!)

                                          // Utils.showMessagePop(message: "Added to watchlist", type: 2)

                                        }
                                    }
                                }
                            }
                        }
                        else {
           
                            DispatchQueue.global().async {
                                HomeRequest().clearWatchList(userId: "\(user_id)", contentId: cont.id, completion: { response, message in
               
                                    if response == true {
                                        DispatchQueue.main.async {
                                            self.isFavourite = false
                                            self.buttonWatchList.isSelected = false
                                            self.labelWatchList.text = "Watchlist"

                                            Toast.showToast(message: "Removed from watchlist", controller: UIApplication.topViewController()!)

                                            //Utils.showMessagePop(message: "Removed from watchlist", type: 2)
                                        }
                                    }
                                })
                            }
                        }
                    }
                }
                else {
                    Utils.showAlert(message: "Invalid user" , completion: nil)
                }
            }
            else {
                Utils.showAlert(message: "Invalid user" , completion: nil)
            }
        }
    }
    
    @IBAction func downloadVideo(_ button : UIButton){
        if !Globals.isloggedIn {
            print("Not LoggedIn")
           // Utils.showMessagePop(message: "Please Login to Download", type: 1)
            
            delegate?.navigateToSubscriptionPage()
        } else if !Globals.isSubscribe{
          //  Utils.showMessagePop(message: "Please Subscribe to Download", type: 1)
//            delegate?.navigateToTransactionHistory()
            delegate?.navigateToSubscriptionPage()
        }
        else{
            print("LoggedIn")

        
        guard let contentId = episode?.id else { return }
        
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
    }else if Globals.isSubscribe {
        self.startDownload(Button: Button)
    }
        else{
            print("Here Now")
        }
    
}
    func startDownload(Button : UIButton){
                        guard let contentId = episode?.id else { return }
        
                        AssetPersistenceManager.sharedManager.downloadState(for: contentId) { [weak self] downloadState in
                            guard let self = self else { return }
                            DispatchQueue.main.async {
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
                                    else if  Globals.isSubscribe == false {
                                        self.buttonDownload.progress = 0.0
                                        self.buttonDownload.isHidden = false
                                        if let cont = self.episode {
                                            Utils.showMessagePop(message: "Please subscribe to continue download \(cont.title)", type: 3)
                                        }
                                    }
//                                    else if (self.content?.rental)! > 0 && Globals.isParentalLockEnabled{
//                                        print("Rental")
//                                        if Globals.loggedInUser?.restriction_level == -1 {
//                                            Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
//                                        }
//                                        else if Globals.loggedInUser?.restriction_level == 999 {
//                                            self.getDownloadData()
//                                        }
//                                        else if (Globals.loggedInUser?.restriction_level ?? 0) < 999
//                                        {
//                                            if Int(self.episode?.age_group ?? "") == 999 {
//                                                self.getDownloadData()
//                                            }
//                                            else if Int(self.episode?.age_group ?? "") ?? 0 >= Globals.loggedInUser?.restriction_level ?? 0 || Int(self.episode?.age_group ?? "") == -1
//                                            {
//                                                Utils.showParentalLockValidatorPopup(delegate: self, parent: self.viewController ?? UIViewController())
//        
//                                            }
//                                            else{
//                                                self.getDownloadData()
//                                            }
//                                        }
//                                    }
                                    else {
                                        self.getDownloadData()
                                    }
                                case .Paused:
                                    self.buttonDownload.isHidden = false
                                    self.buttonDownload.setImage(UIImage(named: "ic_pauseNew"), for: .normal)
                                    self.downloadTitleLabel.text = "Pause"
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
        
        if let epis = self.episode {
            var objectsToShare = Array<AnyObject>()
            objectsToShare.append("Mastii" as AnyObject)
            objectsToShare.append(epis.title as AnyObject)
            
            if let shareURL = URL(string: epis.share_url) {
                objectsToShare.append(shareURL as AnyObject)
            }

            let activityVC = UIActivityViewController(activityItems: objectsToShare as [Any], applicationActivities: nil)
            if isPad {
                activityVC.popoverPresentationController?.sourceView = button
            }
            self.viewController?.present(activityVC, animated: true, completion: nil)
        }
    }
}

extension ShowsDetailTableCellSeason :DownloadSettingPopupViewControllerDelegate
{
    
    func selectedDownloadQuality(selectedOption: String) {
        guard let cont = episode else {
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
                    self.downloadTitleLabel.text = "In Queue"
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
           AssetPersistenceManager.sharedManager.downloadStream(for: self.asset!)
       }

       private func queueDownload(streamName: String, playlistURL: String, contentId: String) {
           let streams = Stream(name: streamName, playlistURL: playlistURL, strContentId: contentId)
           let urlAsset = AVURLAsset(url: URL(string: playlistURL)!)
           let asset = Asset(stream: streams, urlAsset: urlAsset)

           AssetPersistenceManager.sharedManager.pendingDownloadsQueue.append(asset)
           self.isdownloadComplete = false
       }
       
       private func handleNextInQueue() {
           if let nextAsset = AssetPersistenceManager.sharedManager.pendingDownloadsQueue.first {
               AssetPersistenceManager.sharedManager.pendingDownloadsQueue.removeFirst()
               startDownload(streamName: nextAsset.stream.name, playlistURL: nextAsset.stream.playlistURL, contentId: nextAsset.stream.strContentId)
           }
       }

    
    func dismissDownloadSettingPop() {
        DispatchQueue.main.async {
            self.buttonDownload.progress = 0.0
            self.buttonDownload.isHidden = false
            self.buttonDownload.isEnabled = true
            
        }
    }
    
    func getStreamURL(cat_id: String, completion: @escaping (String?)->()) {
        HomeRequest().getStreamData(catId: cat_id) { response in
            if let res = response as? ModelStreamResult{
                completion(res.url)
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
                    if let cont = self.episode?.id{
                        self.pauseResumeVideoDownload(strContentId: cont, isPauseDownload: true)
                    }
                }else if item == "Resume"{
                    self.buttonDownload.setImage(UIImage(named: "ic_download"), for: UIControl.State.normal)
                    self.dropArray[0] = "Pause"
                    if let cont = self.episode?.id{
                        self.pauseResumeVideoDownload(strContentId: cont, isPauseDownload: false)
                    }
                }else if item == "Cancel"{
                    //self.buttonDownload.setImage(UIImage(named: "ic_download"), for: UIControl.State.normal)
                    self.dropArray = ["Pause", "Cancel", "Download"]
                    if let cont = self.episode?.id{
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

}

class MyCircularProgressButton : UIButton {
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

protocol ShowsDetailTableCellSeasonDelegate: class {

    func assetListTableViewCell(_ cell: ShowsDetailTableCellSeason, downloadStateDidChange newState: Asset.DownloadState)
    func navigateToTransactionHistory()
    func navigateToSubscriptionPage()

}

