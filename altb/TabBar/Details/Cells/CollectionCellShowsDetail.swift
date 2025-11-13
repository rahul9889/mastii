//
//  CollectionCellShowsDetail.swift
//  altb
//
//  Created by Raju Panwar on 10/10/22.
//

import Foundation
import UIKit
import SVGKit
import AlamofireImage
import AVKit
import AVFoundation
protocol CollectionCellShowsDetailDelegate: AnyObject {
    func navigateToTransactionHistory()
    func navigateToSubscriptionPage()
}
class CollectionCellShowsDetail : UICollectionViewCell {
    //MARK: This is used for get contentid of every content on the contentdetail view controller
//    weak var parentViewController: ContentDetailViewController?
//
//    // Configure method to pass the reference
//    func configure(with parent: ContentDetailViewController) {
//        self.parentViewController = parent
//    }
    
    
    weak var delegate: CollectionCellShowsDetailDelegate?
    @IBOutlet weak var tableView : UITableView!
    @IBOutlet weak var topView : UIView!
    
    @IBOutlet weak var bgViewSeason: UIView!
    @IBOutlet weak var bgViewEpisodes: UIView!
    @IBOutlet weak var bgNoContent: UIView!

    @IBOutlet weak var buttonSeason : UIButton!
    @IBOutlet weak var buttonEpisode : UIButton!
    @IBOutlet weak var showOptionsStack : UIStackView!
    @IBOutlet weak var layoutHeight : NSLayoutConstraint!
    
    @IBOutlet weak var episodeWidth : NSLayoutConstraint!
    @IBOutlet weak var activityIndicator : UIActivityIndicatorView!
    var downloadUrl: ((String)->Void)?
    let dropDown = DropDown()
    
    var videoListType = "Season"
    
    var viewController : UIViewController?
    
    var sessionDetail : ModelSessionInfo?
    var episodeFilters = Array<ModelEpisode>()
    var seasonEpisodes = Array<ModelSeasonEpisode>()
    var seasonEpisodesFiltered = Array<ModelSeasonEpisode>()
    var contentDetail : ModelContentDetail?
    let codeSegmented = CustomSegmentedControl()
    
    var downloadedContent: [DownloadContentModel] = [DownloadContentModel]()
    var downloadedCIds: [String] = [String]()
    
    var contentId :String?
    var firstEpisodeLoaded = true
    var isLoading = false
    var OffSetCount = 0
    var MaxCount = 50
    var selectedSessionIndex = -1
    var selectedEpisodeIndex = -1
    var isFromEpisode = false
//    var status: String?
//    let animations = AnimationType.allCases
    var downloadManager = DownloadManager.shared
    var downloadProgress = [URL: Float]()
    var downloadState = [URL: DownloadOperation.DownloadState]()
//    var contentIDs: [String] = [] //MARK: This is used for get contentid of every content on the contentdetail view controller
    override func awakeFromNib() {
        super.awakeFromNib()
        codeSegmented.isUserInteractionEnabled = false
//        bgViewSeason.isHidden = true
        NotificationCenter.default.addObserver(self, selector: #selector(handleAssetDownloadProgress(_:)),
                                       name: .AssetDownloadProgress, object: nil)
        
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "show_details_page_bottom")
        

//        if Globals.isSubscribe{
//            self.downloadedContent = CoreDataHandler().fetchDownloadedUrl("DownloadContentModel")
//            if self.downloadedContent.count > 0{
//                for d in self.downloadedContent{
//                    self.downloadedCIds.append(d.value(forKey: "contentId") as? String ?? "")
//                }
//            }
//        }
        bgViewSeason.layer.cornerRadius = 5
        bgViewSeason.layer.borderColor = UIColor.gray.cgColor
        bgViewSeason.layer.borderWidth = 1
        
        bgViewEpisodes.layer.cornerRadius = 5
        bgViewEpisodes.layer.borderColor = UIColor.gray.cgColor
        bgViewEpisodes.layer.borderWidth = 1
        
        self.buttonSeason.titleLabel?.numberOfLines = 2;
        self.buttonSeason.titleLabel?.adjustsFontSizeToFitWidth = true
        
        self.buttonEpisode.titleLabel?.numberOfLines = 2;
        self.buttonEpisode.titleLabel?.adjustsFontSizeToFitWidth = true
    
        let nib = UINib(nibName: "ShowsDetailTableCellSeason", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "ShowsDetailTableCellSeason")
        
        let nibExtra = UINib(nibName: "ShowsDetailTableCellExtras", bundle: nil)
        tableView.register(nibExtra, forCellReuseIdentifier: "ShowsDetailTableCellExtras")
        
        let nibReview = UINib(nibName: "ShowsDetailTableCellReviews", bundle: nil)
        tableView.register(nibReview, forCellReuseIdentifier: "ShowsDetailTableCellReviews")

        codeSegmented.backgroundColor = .clear
        codeSegmented.selectorViewColor = .gray
        codeSegmented.delegate = self
        topView.addSubview(codeSegmented)
        
        DispatchQueue.main.async {
            self.codeSegmented.frame = CGRect(x: 0, y: 0, width: self.topView.frame.width, height: self.topView.frame.height - 2)
            
            self.codeSegmented.setButtonTitles(buttonTitles: ["Season"/*,"Extras", "Reviews"*/])        //MARK: Commented as per the need By Shiva
            
            
//            self.episodeWidth.constant = (self.viewController?.view.frame.size.width)! - 40 - 125
            
            if let session = self.sessionDetail?.child {
                var item = ModelSessionChild()
                if self.selectedSessionIndex == -1{
                    for i in 0..<session.count{
                        if session[i].id == self.contentDetail?.season_id{
                            item = session[i]
                            self.selectedSessionIndex = i
                        }
                    }
                }else{
                    item = session[self.selectedSessionIndex]
                }
                    
//                if let item = session.child?.first {
                    self.buttonSeason.setTitle(item.title, for: .normal)
                    self.episodeFilters.removeAll()
                    self.episodeFilters.append(contentsOf: item.episode_arrays)
                    self.buttonEpisode.setTitle(self.episodeFilters.first?.long_title, for: .normal)
                    DispatchQueue.main.async {

                        self.seasonEpisodes.removeAll()
                        self.seasonEpisodesFiltered.removeAll()
                        self.OffSetCount = 0
                        self.MaxCount = 10
                        self.isLoading = false
                        self.getEpisodesforSeason(id: item.id)
                        
                        if let detail = self.sessionDetail {
                            if session.count == 1 && item.episode_arrays.count == 1 {
                                DispatchQueue.main.async {
                                    self.bgViewSeason.isHidden = true
                                    self.bgViewEpisodes.isHidden = true
                                    self.layoutHeight.constant = 0
                                }
                             
                            }else if session.count > 1 && item.episode_arrays.count == 1 {
                                self.bgViewEpisodes.isHidden = true
                                self.bgViewSeason.isHidden = false
                                self.layoutHeight.constant = 40

                            }else if session.count == 1 && item.episode_arrays.count > 1 {
                                self.bgViewEpisodes.isHidden = false
                                self.bgViewSeason.isHidden = true
                                self.layoutHeight.constant = 40

                            }else if session.count > 1 && item.episode_arrays.count > 1 {
                                self.bgViewEpisodes.isHidden = false
                                self.bgViewSeason.isHidden = false
                                self.layoutHeight.constant = 40

                            }else{
                                self.bgViewEpisodes.isHidden = true
                                self.bgViewSeason.isHidden = true
                                self.layoutHeight.constant = 0
                            }
                            print("ada",item.episode_arrays.count)
//                            if item.episode_arrays.count > 1 {
//                                self.bgViewEpisodes.isHidden = false
//                            }else{
//                                self.bgViewEpisodes.isHidden = true
//
//                            }
                        }
                    }
//                }
                
            }
        }
    }
    
    @objc
    func handleAssetDownloadProgress(_ notification: NSNotification) {
        DispatchQueue.main.async { [weak self] in
            guard let weakSelf = self else { return }
            guard let strContentId = notification.userInfo![Asset.Keys.strContentId] as? String else { return }
            guard let progress = notification.userInfo![Asset.Keys.percentDownloaded] as? Double else { return }
            print("Progress === 1", strContentId)
            if let index = weakSelf.seasonEpisodesFiltered.firstIndex(where: {$0.id == strContentId}) {
                weakSelf.seasonEpisodesFiltered[index].fltDownloadProgress = Float(progress)

            }
        }
    }
    
    @IBAction func selectSeason(_ button : UIButton) {
        
        self.endEditing(true)
        
        if let session = sessionDetail {
            
            if let items = session.child?.map({$0.title}) {
                displayDropDownForSeason(options: items, buttonView: buttonSeason)
            }
        }
    }
    
    @IBAction func selectEpisode(_ button : UIButton) {
        
        self.endEditing(true)
        if let itemsS = sessionDetail?.child?.map({$0.title}){
            let str = buttonSeason.title(for: .normal) ?? ""
            self.selectedSessionIndex = itemsS.firstIndex(of: str) ?? 0
        }
        
        let items = episodeFilters.map({$0.long_title})
        displayDropDownForEpisodes(options: items, buttonView: buttonEpisode)
    }
    
    func displayDropDownForSeason(options: Array<String>, buttonView : UIButton) {
        
        dropDown.dataSource = options
        dropDown.anchorView = buttonView // UIView or UIBarButtonItem
        dropDown.topOffset = CGPoint(x: 0, y:(buttonView.bounds.height))
        dropDown.bottomOffset = CGPoint(x: 0, y:(buttonView.bounds.height + 2))
        dropDown.width = buttonView.bounds.width
        dropDown.cellHeight = 35
//        dropDown.frame = CGRect(x: 0, y: 0, width: Int(buttonView.bounds.width), height: options.count * 20)
        
        
        dropDown.backgroundColor = .darkGray
        dropDown.textColor = .white
        dropDown.dimmedBackgroundColor = UIColor(white: 0, alpha: 0.3)

        
        dropDown.selectionAction = { (index: Int, item: String) in
          print("Selected Season: \(item) at index: \(index)")
            
            buttonView.setTitle(item, for: .normal)
            
            if let detail = self.sessionDetail {
                
                if let season = detail.child?[index] {
                    self.selectedSessionIndex = index
                    self.seasonEpisodes.removeAll()
                    self.seasonEpisodesFiltered.removeAll()
                    self.OffSetCount = 0
                    self.MaxCount = 10
                    self.isLoading = false
                    
                    if detail.child?.count == 1  && detail.child?[index].episode_arrays.count == 1 {
                        self.bgViewSeason.isHidden = true
                        self.bgViewEpisodes.isHidden = true
                    }
                    
                    if detail.child?[index].episode_arrays.count ?? 0 > 1 {
                        self.bgViewEpisodes.isHidden = false
                    }else{
                        self.bgViewEpisodes.isHidden = true

                    }
                    
                    self.getEpisodesforSeason(id: season.id)
                    self.firstEpisodeLoaded = false
                    self.episodeFilters.removeAll()
                    self.episodeFilters.append(contentsOf: season.episode_arrays)
                    DispatchQueue.main.async {
                        
                        self.buttonEpisode.setTitle(self.episodeFilters.first?.long_title, for: .normal)
    //                    self.tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
                    }
                }
            }
        }
        dropDown.show()
    }
    
    
    
    func displayDropDownForEpisodes(options: Array<String>, buttonView : UIButton) {
        
        dropDown.dataSource = options
        dropDown.anchorView = buttonView // UIView or UIBarButtonItem
        dropDown.topOffset = CGPoint(x: 0, y:(buttonView.bounds.height))
        dropDown.bottomOffset = CGPoint(x: 0, y:(buttonView.bounds.height + 2))
        dropDown.width = buttonView.bounds.width
        dropDown.cellHeight = 35
        
        dropDown.backgroundColor = .darkGray
        dropDown.textColor = .white
        dropDown.dimmedBackgroundColor = UIColor(white: 0, alpha: 0.3)

        dropDown.selectionAction = { (index: Int, item: String) in
          print("Selected Episodes: \(item) at index: \(index)")
            print(self.selectedSessionIndex)
            self.selectedEpisodeIndex = index
            buttonView.setTitle(item, for: .normal)
            
            let intString = item.components(separatedBy: NSCharacterSet
                                .decimalDigits
                       .inverted)
            let list = intString.filter({ !String($0).isEmpty })
            print("list - \( list)")
            if list.count > 1 {
                if let start = Int(list.first!), let end = Int(list.last!) {
                    self.isLoading = false
                    self.loadMoreDataNew()
//                        if self.seasonEpisodes.count > end {
//                        let sliced = Array(self.seasonEpisodes[start-1..<end-1])
//                        self.seasonEpisodesFiltered.removeAll()
//                        self.seasonEpisodesFiltered.append(contentsOf: sliced)
//                        DispatchQueue.main.async {
//                            self.tableView.reloadData()
//                        }
//                    }
                }
            }else{
                if let start = Int(list.first!) {
                    self.isLoading = false
                    self.loadMoreDataNew()
                }
            }
            
        }
        dropDown.show()
    }

    func getEpisodesforSeason(id : String) {
        
        if Network.reachability?.status == .unreachable
        {
            self.isLoading = false
            
            self.bgNoContent.isHidden = false
self.activityIndicator.stopAnimating()
            // ProgressHUD.dismiss()

            return
        }

        self.activityIndicator.startAnimating()
        // ProgressHUD.animate(status, .activityIndicator)

        self.tableView.reloadData()
        DispatchQueue.global().async {
            HomeRequest().getEpisodesForSeason(seasonId: id, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)") { response, error in
            
                if let res = response as? ModelSeasonEpisodes {
                    self.seasonEpisodes.removeAll()
                    self.seasonEpisodesFiltered.removeAll()

                    if (res.content.count > 0)
                    {
                        self.seasonEpisodes = res.content
                        self.seasonEpisodesFiltered = res.content
                       
//                        let isAd = self.isAd(response: res)
//                        print(isAd)
                        

                    if ( self.firstEpisodeLoaded == false ) {
                        self.firstEpisodeLoaded = true
                        DispatchQueue.main.async {
                            
                            if let controller = self.viewController as? ContentDetailViewController {
                                controller.isFrom = "DropDown"
                                controller.episodeSelected(episode: res.content.first!)
                            }
                        }
                    }
                        
                        DispatchQueue.main.async {
                            let contentHeight = self.seasonEpisodesFiltered.count
                            
                            // Multiply the content height by the factor (165 in this case)
                            let isAd = self.isAd(response: res)
                            print(isAd)
                            var newHeight = contentHeight * 190
                            
                            if isAd == true{
                                newHeight = newHeight + 400
                            }
                            
                            // Set the new height to the table view
                            self.tableView.frame.size.height = CGFloat(newHeight)
                            
                            var frame = self.tableView.frame
                            frame.size.height = CGFloat(newHeight)
                            self.tableView.frame = frame
                            
                            DispatchQueue.main.async {
                                
                                if let controller = self.viewController as? ContentDetailViewController {
                                    controller.bottomSelectedTotalEpisodes = contentHeight
                                    controller.isAd = isAd
                                    controller.collectionView.reloadData()
                                }
                            }

                        }

                        if ( res.content.count >= self.MaxCount ) {
                            self.isLoading = false
                        }
                        else {
                               self.isLoading = true
                           }

                        DispatchQueue.main.async {
                            self.bgNoContent.isHidden = true
//                            self.activityIndicator.stopAnimating()
                            // ProgressHUD.dismiss()


                            DispatchQueue.main.async {
                                self.tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
                            }
                       
                        }
                    }
                    else {
                        self.isLoading = true
                        DispatchQueue.main.async {
//                            self.activityIndicator.stopAnimating()
                            // ProgressHUD.dismiss()


                            if self.seasonEpisodes.count == 0
                            {
                                self.bgNoContent.isHidden = false
                            }
                            self.tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
                        }
                    }
                    


                    
                }
                else {
                    self.isLoading = true
                    DispatchQueue.main.async {
                        self.activityIndicator.stopAnimating()
                        // ProgressHUD.dismiss()


                        if self.seasonEpisodes.count == 0
                        {
                            self.bgNoContent.isHidden = false
                        }
                        self.tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
                    }
                }
            }
        }
    }
    
    func isAd( response:ModelSeasonEpisodes) -> Bool{
        for element in response.content{
            if element.is_ad == "1"{
                return true
            }
            
            
        }
        
        
        return false
        
    }
    
    
    func getOtherContent(type:String, contentId:String) {
        
        DispatchQueue.main.async {
            self.seasonEpisodes.removeAll()
            self.seasonEpisodesFiltered.removeAll()
            self.tableView.reloadData()
            self.OffSetCount = 0
            self.MaxCount = 10
        
            self.activityIndicator.startAnimating()
//            ProgressHUD.animate(self.status, .activityIndicator)

            
            self.isLoading = false
            self.loadScenceData(type: type, contentId: contentId)
        }
    }
    
    func loadScenceData(type:String, contentId:String) {
        if Network.reachability?.status == .unreachable
        {

            self.isLoading = false
            if self.seasonEpisodes.count == 0
            {
                self.bgNoContent.isHidden = false
            }
self.activityIndicator.stopAnimating()
            // ProgressHUD.dismiss()


//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.viewController?.present(alert, animated: true, completion: nil)
//            let storyboard = UIStoryboard(name: "Login", bundle: nil)
//            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
//            //vc.modalPresentationStyle = .fullScreen
//                self.viewController?.present(vc, animated: true)
            return
        }
        if contentId.count > 0 {
            DispatchQueue.global().async {
                
                HomeRequest().getScenceContentList(maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)", cid: contentId, type: type) { response, error in

                    if let res = response as? ModelSeasonEpisodes {

                        self.seasonEpisodes = res.content
                        self.seasonEpisodesFiltered = res.content

                        if (res.content.count > 0)
                        {
                            self.seasonEpisodes.append(contentsOf: res.content)
                            self.seasonEpisodesFiltered.append(contentsOf: self.seasonEpisodes)

                            if (res.content.count > self.MaxCount) {
                                self.isLoading = false
                            }
                            else {
                                self.isLoading = true
                            }

                            DispatchQueue.main.async {
                                self.activityIndicator.stopAnimating()
                                // ProgressHUD.dismiss()


                                self.bgNoContent.isHidden = true

                                self.tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
                            }
                        }
                        else {
                            
                            self.isLoading = true
                            DispatchQueue.main.async {
                                self.activityIndicator.stopAnimating()
                                // ProgressHUD.dismiss()


                                if self.seasonEpisodes.count == 0
                                {
                                    self.bgNoContent.isHidden = false
                                }
                            }
                        }
                    }
                    else {
                        self.isLoading = true

                        DispatchQueue.main.async {
                            self.activityIndicator.stopAnimating()
                            // ProgressHUD.dismiss()


                            if self.seasonEpisodes.count == 0
                            {
                                self.bgNoContent.isHidden = false
                            }
                            self.tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
                        }
                    }
                }
            }
        }
    }
    
    func loadMoreData() {
        
        if !self.isLoading {
            self.isLoading = true
            self.OffSetCount = self.seasonEpisodes.count
            self.activityIndicator.startAnimating()
            // // ProgressHUD.animate(status, .activityIndicator)


            if videoListType == "Extras"
            {
                self.loadScenceData(type: "extras", contentId: self.contentId ?? "")
            }
            else if videoListType == "Reviews"
            {
                self.loadScenceData(type: "review", contentId: self.contentId ?? "")
            }
            else {
                if let detail = self.sessionDetail {
                    if let child = detail.child, self.selectedSessionIndex >= 0 && self.selectedSessionIndex < child.count {
                        let season = child[self.selectedSessionIndex]
                        self.getEpisodesforSeason(id: season.id)
                    } else {
                        print("Invalid index or empty 'detail.child' array.")
                    }
                }
            }
        }
    }
    
    func loadMoreDataNew() {
        
        if !self.isLoading {
            self.isLoading = true
            self.seasonEpisodes.removeAll()
            self.seasonEpisodesFiltered.removeAll()
            self.activityIndicator.startAnimating()
            // ProgressHUD.animate(status, .activityIndicator)

            if videoListType == "Extras"
            {
                self.loadScenceData(type: "extras", contentId: self.contentId ?? "")
            }
            else if videoListType == "Reviews"
            {
                self.loadScenceData(type: "review", contentId: self.contentId ?? "")
            }
            else {
                if let detail = self.sessionDetail {
                    if self.selectedSessionIndex == -1{
                        if let season = detail.child
                        {
                            for i in 0..<season.count{
                                if season[i].id == self.contentDetail?.season_id{
                                    self.OffSetCount = (season[i].episode_arrays[self.selectedEpisodeIndex].offset as NSString).integerValue
                                    self.MaxCount = (season[i].episode_arrays[self.selectedEpisodeIndex].limit as NSString).integerValue
                                    self.getEpisodesforSeason(id: season[i].id)
                                }
                            }
                            
                        }
                    }else{
                        if let season = detail.child?[self.selectedSessionIndex]
                        {
                            self.OffSetCount = (season.episode_arrays[self.selectedEpisodeIndex].offset as NSString).integerValue
                            self.MaxCount = (season.episode_arrays[self.selectedEpisodeIndex].limit as NSString).integerValue
                            self.getEpisodesforSeason(id: season.id)
                        }
                    }
                }
            }
        }
    }
}

extension CollectionCellShowsDetail : CustomSegmentedControlDelegate {
    func change(to index: Int) {
        print("Next index is - \(index)")
        switch index {
        case 0:
            videoListType = "Season"
            bgViewSeason.isHidden = false
            bgViewEpisodes.isHidden = true
            layoutHeight.constant = 40
            
            if let session = self.sessionDetail?.child {
                var item = ModelSessionChild()
                if self.selectedSessionIndex == -1{
                    for i in 0..<session.count{
                        if session[i].id == self.contentDetail?.season_id{
                            item = session[i]
                        }
                    }
                }else{
                    item = session[self.selectedSessionIndex]
                }
                if item.episode_arrays.count ?? 0 > 1 {
                    self.bgViewEpisodes.isHidden = false
                }else{
                    self.bgViewEpisodes.isHidden = true

                }
//                if let item = session.child?.first {
                    self.getEpisodesforSeason(id: item.id)
//                }
            }

        case 1:
//            if Globals.isloggedIn == false
//            {
//                DispatchQueue.main.async {
//                    self.codeSegmented.setIndex(index: 0)
//                }
//                Utils.showMessagePop(message: "", type: 0)
//            }
//            else {
                videoListType = "Extras"
                bgViewSeason.isHidden = true
                bgViewEpisodes.isHidden = true
                layoutHeight.constant = 0
                if self.contentId != nil && self.contentId?.count ?? 0 > 0  {
                    
                    self.getOtherContent(type: "extras", contentId: self.contentId!)
                }
//            }
        case 2:
//            if Globals.isloggedIn == false
//            {
//                DispatchQueue.main.async {
//                    self.codeSegmented.setIndex(index: 0)
//                }
//                Utils.showMessagePop(message: "", type: 0)
//            }
//            else {
                videoListType = "Reviews"
                bgViewSeason.isHidden = true
                bgViewEpisodes.isHidden = true
                layoutHeight.constant = 0
                if self.contentId != nil && self.contentId?.count ?? 0 > 0  {
                    self.getOtherContent(type: "review", contentId: self.contentId!)
                }
//            }
        default:
            videoListType = ""
        }
    }
}

extension CollectionCellShowsDetail : UITableViewDelegate, UITableViewDataSource, DownloadManagerDelegate, ShowsDetailTableCellSeasonDelegate {
    func assetListTableViewCell(_ cell: ShowsDetailTableCellSeason, downloadStateDidChange newState: Asset.DownloadState) {
        print("")
    }
    
    func navigateToTransactionHistory() {
            delegate?.navigateToTransactionHistory()
        
        }
    func navigateToSubscriptionPage() {
        delegate?.navigateToSubscriptionPage()
    }
    
    
    func downloadStateChanged(url: URL, state: DownloadOperation.DownloadState) {
        downloadState[url] = state // Update download state for the URL
        
        // Reload table view if URL exists in seasonEpisodesFiltered
        let urlString = url.absoluteString
        if let index = seasonEpisodesFiltered.firstIndex(where: { $0.url == urlString }) {
            let indexPath = IndexPath(row: index, section: 0)
            DispatchQueue.main.async {
                self.tableView.reloadRows(at: [indexPath], with: .automatic)
            }
        }
    }

    func downloadProgressChanged(url: URL, progress: Float) {
        downloadProgress[url] = progress
        let urlString = url.absoluteString
        if let index = seasonEpisodesFiltered.firstIndex(where: { $0.url == urlString}) {
                   let indexPath = IndexPath(row: index, section: 0)
                   tableView.reloadRows(at: [indexPath], with: .automatic)
               }
    }
    
    
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.seasonEpisodesFiltered.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row < seasonEpisodesFiltered.count {
            let episode = seasonEpisodesFiltered[indexPath.row]

            switch videoListType {
            case "Season":
                if episode.is_ad == "1" {
                    if isPad {
                        return 320
                    } else {
                        return 200
                    }
                }
                return 165
            case "Extras":
                return 120
            case "Reviews":
                return 120
            default:
                return 120
            }
        } else {
            // Handle the case where indexPath.row is out of range
            print("Index out of range: \(indexPath.row)")
            return 120  // or provide a default value
        }
    }
    @objc func downloadButtonTapped(_ sender: UIButton) {
            let mediaData = seasonEpisodesFiltered[sender.tag]
        downloadManager.downloadM3U8(url: URL(string: mediaData.url)!) { localM3U8URL in
                // Handle completion
            }
        }
    
    func formatDuration(duration: String) -> String {
        // Split the duration string into components (hours, minutes, seconds)
        let components = duration.split(separator: ":").map { Int($0) ?? 0 }
        
        guard components.count == 3 else {
            return "Invalid Duration"
        }
        
        let hours = components[0]
        let minutes = components[1]
        
        if hours > 0 {
            // If hours exist, include hours and minutes
            return "\(hours * 60 + minutes) m"
        } else {
            // If no hours, include only minutes
            return "\(minutes)m"
        }
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        switch videoListType {
        case "Season":
            if let cell = tableView.dequeueReusableCell(withIdentifier: "ShowsDetailTableCellSeason", for: indexPath) as? ShowsDetailTableCellSeason {
                cell.delegate = self
//                cell.collectionCell = self  //MARK: This is used for get contentid of every content on the contentdetail view controller
//                cell.configure() //MARK: This is used for get contentid of every content on the contentdetail view controller
                cell.viewController = self.viewController
                let episode = self.seasonEpisodesFiltered[indexPath.row]
                
                if episode.is_new_release == "1",
                   let name = episode.new_release_name,
                   let releaseDateString = episode.new_release_date {

                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                    formatter.timeZone = TimeZone(identifier: "Asia/Kolkata") // Adjust if needed

                    if let releaseDate = formatter.date(from: releaseDateString),
                       Date() < releaseDate {
                        let paddedName = " \(name) "
                        cell.backViewForNewRelease.isHidden = false
                        cell.newReleaseLabel.text = paddedName
                        cell.newReleaseLabel.layer.cornerRadius = 3
                        cell.newReleaseLabel.clipsToBounds = true
                        cell.newReleaseLabel.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
                        cell.newReleaseLabel.clipsToBounds = true

                    } else {
                        cell.backViewForNewRelease.isHidden = true
                    }

                } else {
                    cell.backViewForNewRelease.isHidden = true
                }
                //MARK: This is used for get contentid of every content on the contentdetail view controller
//                if !contentIDs.contains(episode.id) {
//                    contentIDs.append(episode.id)
//                    
//                }
                if Globals.isSubscribe{
//                    if self.downloadedCIds.count > 0{
//                        if self.downloadedCIds.contains(episode.id){
//                            cell.buttonDownload.isEnabled = false
//                            cell.buttonDownload.setImage(UIImage(named: "check_mark"), for: UIControl.State.normal)
//                            cell.downloadTitleLabel.text = "Downloaded"
//                        }
//                    }
                }
                cell.episode = episode
                cell.content = self.contentDetail
                
                if episode.episode_number != "" {
                    cell.lableTitle.text = "\(episode.episode_number) : \(episode.title)"
                }else{
                    cell.lableTitle.text = "\(episode.title)"
                }
                
                
               // cell.lableTitle.text = "\(episode.episode_number): \(episode.title)"
                cell.lableDesc.text = episode.des
                //cell.lableDuration.text = episode.duration
                
                
                let duration = episode.duration
                let formattedDuration = formatDuration(duration: duration)
                print(formattedDuration)
                cell.lableDuration.text = formattedDuration
                cell.lableUA.text = episode.agegroup_description
                
                cell.episode = episode
                                cell.content = self.contentDetail
                                let streamName = episode.title
                                let playlistURL = episode.hls_url
                                let contentId = episode.id
                                let stream = Stream(name: streamName , playlistURL: playlistURL ,strContentId: contentId )
                                
                                
                                let urlAsset = AVURLAsset(url: URL(string: episode.hls_url )!)
                                let asset = Asset(stream: stream, urlAsset: urlAsset)
                                cell.asset = asset
                
                
                
               // cell.buttonDownload.progress = episode.fltDownloadProgress ?? 0.0
                
                //cell.buttonDownload.tag = 101+indexPath.row
//                cell.buttonDownload.addTarget(self, action: #selector(downloadButtonTapped(_:)), for: .touchUpInside)
//                cell.buttonDownload.tag = indexPath.row
//                let mediaData = seasonEpisodesFiltered[indexPath.row]
//                if let state = downloadState[URL(string: mediaData.url)!] {
//                           switch state {
//                           case .queued:
//                               cell.downloadTitleLabel.text = "Queued"
//                           case .downloading:
//                               cell.downloadTitleLabel.text = "Downloading..."
//                               if let progress = downloadProgress[URL(string: mediaData.url)!] {
//                                   cell.downloadProgressView.progress = progress
//                               }
//                           case .completed:
//                               cell.downloadTitleLabel.text = "Completed"
//                           case .failed(let error):
//                               cell.downloadTitleLabel.text = "Failed: \(error!.localizedDescription)"
//                           }
//                       } else {
//                           cell.downloadTitleLabel.text = "Not started"
//                       }
                if Network.reachability?.status == .unreachable{
                    print("Hello")
                }else{
//                    if Globals.isSubscribe != true {
                        if ( episode.access_type == "paid" ) {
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
                                cell.imagePremiumFree.isHidden = true
                                cell.imagePremium.isHidden = false
                            }
                            
                            
                        }
                        else {
                            
                            DispatchQueue.main.async {
                                cell.imagePremium.isHidden = true
                                cell.imagePremiumFree.isHidden = false
                                cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
                            }
                        }
//                    }else{
//                        cell.imagePremium.isHidden = true
//                        cell.imagePremiumFree.isHidden = true
//                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    cell.checkWatchlistStatus()
                }
                
                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: episode.layout_thumbs, layout: "rectangle_16x9") {
//                    cell.imageThumb.af.setImage(withURL: URL(string: imagePath)!, placeholderImage: UIImage(named: "masti-placeholder1 (1)"))
//                    cell.imageThumb.setImageWithURLKingfisher(imagePath, placeholderImageName: "masti-placeholder1 (1)")
                    cell.imageThumb.setImageWithURL(imagePath, placeholderImageName: "masti-placeholder1 (1)")
                    
//                    Download().getImage(path: imagePath) { data in
//
//                        if let d = data {
//
//                            DispatchQueue.main.async {
//                                if let image = UIImage(data: d) {
//                                    cell.imageThumb.image = image
//                                }
//                                else {
//                                    print("NO image")
//                                }
//                            }
//                        }
//                        else {
//                            print("NO data")
//                        }
//                    }
                }
                else {
                    print("NO imagepath")
                }
                if episode.is_ad == "1" {
                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: episode.layout_thumbs, layout: "rectangle_16x9") {
                        cell.adImage.setImageWithURL(imagePath, placeholderImageName: "masti-placeholder1 (1)")
                    }
                    else {
                        print("NO imagepath")
                    }
                    cell.adImage.isHidden = false
                    cell.imageThumb.isHidden = true
                }else {
                    cell.adImage.isHidden = true
                    cell.imageThumb.isHidden = false
                }
//                print("Array Of Id's", contentIDs)
                return cell
            }
        case "Extras":
            if let cell = tableView.dequeueReusableCell(withIdentifier: "ShowsDetailTableCellExtras", for: indexPath) as? ShowsDetailTableCellExtras {
                
                let episode = self.seasonEpisodesFiltered[indexPath.row]
                cell.lableDesc.text = episode.des
                
                
                let duration = episode.duration
                let formattedDuration = formatDuration(duration: duration)
                print(formattedDuration)
                
                cell.lableDuration.text = formattedDuration
               // cell.lableUA.text = episode.agegroup_description
                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: episode.layout_thumbs, layout: "rectangle_16x9") {
                    
                    cell.imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")

//                    Download().getImage(path: imagePath) { data in
//
//                        if let d = data {
//
//                            DispatchQueue.main.async {
//                                if let image = UIImage(data: d) {
//                                    cell.imageThumb.image = image
//                                }
//                                else {
//                                    print("NO image")
//                                }
//                            }
//                        }
//                        else {
//                            print("NO data")
//                        }
//                    }
                }
                else {
                    print("NO imagepath")
                }
                return cell
            }
        case "Reviews":
            if let cell = tableView.dequeueReusableCell(withIdentifier: "ShowsDetailTableCellReviews", for: indexPath) as? ShowsDetailTableCellReviews {
                
                let episode = self.seasonEpisodesFiltered[indexPath.row]
                cell.lableDesc.text = episode.des
                
                
                
                let duration = episode.duration
                let formattedDuration = formatDuration(duration: duration)
                print(formattedDuration)
                cell.lableDuration.text = formattedDuration
               // cell.lableUA.text = episode.agegroup_description
                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: episode.layout_thumbs, layout: "rectangle_16x9") {
                    
                    cell.imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
                }
                else {
                    print("NO imagepath")
                }
                
                return cell
            }
        default:
            return UITableViewCell(style: .default, reuseIdentifier: nil)
        }
        
        return UITableViewCell(style: .default, reuseIdentifier: nil)
    }
    
//    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
//
//        if indexPath.row == self.seasonEpisodes.count - 1 && self.isLoading == false {
//            self.loadMoreData()
//        }
//    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableView.deselectRow(at: indexPath, animated: true)
        
        
            let episode = self.seasonEpisodesFiltered[indexPath.row]
            
            DispatchQueue.main.async {
                print(self.viewController)
                if let controller = self.viewController as? ContentDetailViewController {
                    if indexPath.row == self.seasonEpisodesFiltered.count - 1 {
                        controller.isLastEpisode = true
                    }
                    if episode.is_ad == "1" {
                        // Call the switchToUrl function when episode.is_ad is "1"
                        guard let ad_Url = URL(string:episode.ad_url) else {
                                return
                        }
                        UIApplication.shared.open(ad_Url, options: [:], completionHandler: nil)

                    } else {
                        controller.episodeSelected(episode: episode)
                    }
                }
            }

        }
    }

//{
//    
//    func numberOfSections(in tableView: UITableView) -> Int {
//        return 1
//    }
//    
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        
//        return self.seasonEpisodesFiltered.count
//    }
//    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        if indexPath.row < seasonEpisodesFiltered.count {
//            let episode = seasonEpisodesFiltered[indexPath.row]
//
//            switch videoListType {
//            case "Season":
//                if episode.is_ad == "1" {
//                    if isPad {
//                        return 320
//                    } else {
//                        return 200
//                    }
//                }
//                return 165
//            case "Extras":
//                return 120
//            case "Reviews":
//                return 120
//            default:
//                return 120
//            }
//        } else {
//            // Handle the case where indexPath.row is out of range
//            print("Index out of range: \(indexPath.row)")
//            return 120  // or provide a default value
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        
//        switch videoListType {
//        case "Season":
//            if let cell = tableView.dequeueReusableCell(withIdentifier: "ShowsDetailTableCellSeason", for: indexPath) as? ShowsDetailTableCellSeason {
//                
//                cell.viewController = self.viewController
//                let episode = self.seasonEpisodesFiltered[indexPath.row]
//                if Globals.isSubscribe{
//                    if self.downloadedCIds.count > 0{
//                        if self.downloadedCIds.contains(episode.id){
////                            if let contentt = contentDetail?.download_expiry{
////                                if contentt == "0"{
////                                    cell.downloadView.isHidden = true
////                                }else{
////                                    cell.buttonDownload.isEnabled = false
////                                    cell.buttonDownload.setImage(UIImage(named: "check_mark"), for: UIControl.State.normal)
////                                    cell.downloadTitleLabel.text = "Downloaded"
////                                }
////                            }
//                            cell.buttonDownload.isEnabled = false
//                            cell.buttonDownload.setImage(UIImage(named: "check_mark"), for: UIControl.State.normal)
//                            cell.downloadTitleLabel.text = "Downloaded"
//                        }
//                    }
//                }
//                cell.episode = episode
//                cell.content = self.contentDetail
//                cell.lableTitle.text = "\(episode.episode_number): \(episode.title)"
//                cell.lableDesc.text = episode.des
//                cell.lableDuration.text = episode.duration
//              //  cell.buttonDownload.progress = episode.fltDownloadProgress ?? 0.0
////                cell.viewShare.isHidden = true
//                cell.episode = episode
//                                cell.content = self.contentDetail
//                                let streamName = episode.title
//                                let playlistURL = episode.hls_url
//                                let contentId = episode.id
//                                let stream = Stream(name: streamName , playlistURL: playlistURL ,strContentId: contentId )
//                                
//                                
//                                let urlAsset = AVURLAsset(url: URL(string: episode.hls_url )!)
//                                let asset = Asset(stream: stream, urlAsset: urlAsset)
//                                cell.asset = asset
//                
//                if Network.reachability?.status == .unreachable{
//                    print("Hello")
//                }else{
////                    if Globals.isSubscribe != true {
//                        if ( episode.access_type == "paid" ) {
//                            DispatchQueue.main.async {
//                                if let urlString = Globals.appConfig?.App.first?.crown_logo, let url = URL(string: urlString) {
//                                    let session = URLSession.shared
//                                    let task = session.dataTask(with: url) { data, response, error in
//                                        // Check for errors and data
//                                        guard let data = data, error == nil else {
//                                            // Handle error
//                                            return
//                                        }
//                                        
//                                        // Convert data to SVGKImage
//                                        if let receivedImage = SVGKImage(data: data), let uiImage = receivedImage.uiImage {
//                                            // Update UI on the main thread
//                                            DispatchQueue.main.async {
//                                                cell.imagePremium.image = uiImage
//                                            }
//                                        }
//                                    }
//                                    
//                                    // Resume the task
//                                    task.resume()
//                                }
//                                cell.imagePremiumFree.isHidden = true
//                                cell.imagePremium.isHidden = false
//                            }
//                            
//                            
//                        }
//                        else {
//                            
//                            DispatchQueue.main.async {
//                                cell.imagePremium.isHidden = true
//                                cell.imagePremiumFree.isHidden = false
//                                cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
//                            }
//                        }
////                    }else{
////                        cell.imagePremium.isHidden = true
////                        cell.imagePremiumFree.isHidden = true
////                    }
//                }
//                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
//                    cell.checkWatchlistStatus()
//                }
//                
//                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: episode.layout_thumbs, layout: "rectangle_16x9") {
////                    cell.imageThumb.af.setImage(withURL: URL(string: imagePath)!, placeholderImage: UIImage(named: "masti-placeholder1 (1)"))
////                    cell.imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
//                    cell.imageThumb.setImageWithURL(imagePath, placeholderImageName: "masti-placeholder1 (1)")
//                    
////                    Download().getImage(path: imagePath) { data in
////
////                        if let d = data {
////
////                            DispatchQueue.main.async {
////                                if let image = UIImage(data: d) {
////                                    cell.imageThumb.image = image
////                                }
////                                else {
////                                    print("NO image")
////                                }
////                            }
////                        }
////                        else {
////                            print("NO data")
////                        }
////                    }
//                }
//                else {
//                    print("NO imagepath")
//                }
////                cell.downloadComplete = { url in
////                    self.downloadUrl?(url)
////                }
//                if episode.is_ad == "1" {
//                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: episode.layout_thumbs, layout: "rectangle_16x9") {
//                        cell.adImage.setImageWithURL(imagePath, placeholderImageName: "masti-placeholder1 (1)")
//                    }
//                    else {
//                        print("NO imagepath")
//                    }
//                    cell.adImage.isHidden = false
//                    cell.imageThumb.isHidden = true
//                }else {
//                    cell.adImage.isHidden = true
//                    cell.imageThumb.isHidden = false
//                }
//                return cell
//            }
//        case "Extras":
//            if let cell = tableView.dequeueReusableCell(withIdentifier: "ShowsDetailTableCellExtras", for: indexPath) as? ShowsDetailTableCellExtras {
//                
//                let episode = self.seasonEpisodesFiltered[indexPath.row]
//                cell.lableDesc.text = episode.des
//                cell.lableDuration.text = episode.duration
//                
//                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: episode.layout_thumbs, layout: "rectangle_16x9") {
//                    
//                    cell.imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
//
////                    Download().getImage(path: imagePath) { data in
////
////                        if let d = data {
////
////                            DispatchQueue.main.async {
////                                if let image = UIImage(data: d) {
////                                    cell.imageThumb.image = image
////                                }
////                                else {
////                                    print("NO image")
////                                }
////                            }
////                        }
////                        else {
////                            print("NO data")
////                        }
////                    }
//                }
//                else {
//                    print("NO imagepath")
//                }
//                return cell
//            }
//        case "Reviews":
//            if let cell = tableView.dequeueReusableCell(withIdentifier: "ShowsDetailTableCellReviews", for: indexPath) as? ShowsDetailTableCellReviews {
//                
//                let episode = self.seasonEpisodesFiltered[indexPath.row]
//                cell.lableDesc.text = episode.des
//                cell.lableDuration.text = episode.duration
//                
//                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: episode.layout_thumbs, layout: "rectangle_16x9") {
//                    
//                    cell.imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
//                }
//                else {
//                    print("NO imagepath")
//                }
//                
//                return cell
//            }
//        default:
//            return UITableViewCell(style: .default, reuseIdentifier: nil)
//        }
//        
//        return UITableViewCell(style: .default, reuseIdentifier: nil)
//    }
//    
////    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
////        
////        if indexPath.row == self.seasonEpisodes.count - 1 && self.isLoading == false {
////            self.loadMoreData()
////        }
////    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        
//        tableView.deselectRow(at: indexPath, animated: true)
//        
//        if !Globals.isloggedIn && self.seasonEpisodesFiltered[indexPath.row].access_type.lowercased() == "paid"{
//            let _ = Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
//        }else if Globals.isloggedIn && self.seasonEpisodesFiltered[indexPath.row].access_type.lowercased() == "paid" && !Globals.isSubscribe{
//            Utils.checkUserSubscribeVaildityPush(viewController: viewController!)
//        }else{
//            let episode = self.seasonEpisodesFiltered[indexPath.row]
//            
//            DispatchQueue.main.async {
//                print(self.viewController)
//                if let controller = self.viewController as? ContentDetailViewController {
//                    if indexPath.row == self.seasonEpisodesFiltered.count - 1 {
//                        controller.isLastEpisode = true
//                    }
//                    if episode.is_ad == "1" {
//                        // Call the switchToUrl function when episode.is_ad is "1"
//                        guard let ad_Url = URL(string:episode.ad_url) else {
//                                return
//                        }
//                        UIApplication.shared.open(ad_Url, options: [:], completionHandler: nil)
//
//                    } else {
//                        controller.episodeSelected(episode: episode)
//                    }
//                }
//            }
//
//        }
//    }
//}
