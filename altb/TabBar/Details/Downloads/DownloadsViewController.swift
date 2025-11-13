//
//  DownloadsViewController.swift
//  DemoIOS
//
//  Created by Rajeev Sharma on 27/09/22.
//

import UIKit
import SVGKit
//import RealmSwift
import CoreData
import FirebaseAnalytics
import AVFoundation
import AVKit

class DownloadsViewController: UIViewController {
    static var shared: DownloadsViewController?
    
    @IBOutlet weak var topMenuBG: UIView!
    @IBOutlet weak var viewSelectAll : UIView!
    @IBOutlet weak var buttonSelectAll : UIButton!
    @IBOutlet weak var selectAllLabel : UILabel!
    
    @IBOutlet weak var tableView : UITableView!
    @IBOutlet weak var buttonDelete : UIButton!
    
    @IBOutlet weak var videoViewStack : UIStackView!
    @IBOutlet weak var recommendedView : UIView!
    @IBOutlet weak var label : UILabel!
    @IBOutlet weak var collectionView : UICollectionView!
    
    let codeSegmented = CustomSegmentedControl()
    //	var downloads : ModelDownloads?
    var downloads : [DownloadContentModel]?
    var shows : [DownloadContentModel]?
    var movies : [DownloadContentModel]?
    var comedy : [DownloadContentModel]?
    var selectedTab = 0
    var layout = "vertical_9x16"
    var layout1 = "rectangle_16x9"
    var recommendedList : ModelRecommended?
    var videoView: VideoPlayer = VideoPlayer()
    
    var selectedIndicies : [Int] = []
    @IBOutlet weak var indictaor : UIActivityIndicatorView!
    var player : AVPlayer!
    let playerController = AVPlayerViewController()
    var label1: PaddedLabel!
    var label2: UILabel!
    var label3: UILabel!
    var adView: UIView!
    var adView2: UIView!
    var hideLabelTimer: Timer?
    var timeControlStatusObserver: NSKeyValueObservation?
    var customTabbarController : UITabBarController?
    var isfromPush : Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()
        DownloadsViewController.shared = self
        tableView.showsVerticalScrollIndicator = false
        tableView.showsHorizontalScrollIndicator = false
        
        viewSelectAll.isHidden = true
        buttonDelete.isHidden = true
        self.setSelectButton(bSelected: false)
        
        self.selectAllLabel.font = UIFont(name: "GothamHTF-Book", size: 16)!
        
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "Downloads")
        buttonDelete.layer.cornerRadius = 7;
        
        let cell = UINib(nibName: "VideoTableCell", bundle: nil)
        tableView.register(cell, forCellReuseIdentifier: "VideoTableCell")
        
        let collectionCell = UINib(nibName: "VideoCollectionCell", bundle: nil)
        collectionView.register(collectionCell, forCellWithReuseIdentifier: "VideoCollectionCell")
        
        let nib = UINib(nibName: "CollectionCellHomeHorizontalRect", bundle: nil)
        collectionView.register(nib, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRect")
        
        collectionView.isHidden = false
        codeSegmented.backgroundColor = .clear
        codeSegmented.delegate = self
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.0, execute: {
            self.topMenuBG.addSubview(self.codeSegmented)
            
        })
        
        Utils.appsFlyerLogging(name: "Downloadspage", values: Utils.appsFlyerPageLogging(title: "downloads"))
        
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
    }
    
    @objc func networkReceived(_ notification: NSNotification) {
        
        DispatchQueue.main.async {
            self.showDownloads()
        }
    }
    
    func setSelectButton(bSelected : Bool) {
        if bSelected == true {
            self.selectAllLabel.text = "Unselect All"
            self.buttonSelectAll.setImage(UIImage.init(named: "d_select"), for: .normal)
            
        }
        else {
            self.selectAllLabel.text = "Select All"
            self.buttonSelectAll.setImage(UIImage.init(named: "d_unselect"), for: .normal)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Globals.isFromDownload = true
        self.topMenuBG.isHidden = true
        self.showDownloads()
        changeTab(to: selectedTab)
        AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
        
    }
    override func viewWillDisappear(_ animated: Bool) {

    }
    
    
    
    func showDownloads() {
        if Utils.checkUserVaildity() {
            self.downloads = [DownloadContentModel]()
            CoreDataHandler().fetchDownloadedUrl("DownloadContentModel") { [weak self] data in
                guard let self = self else { return }
                
                print("fetchData", data.count)
                print("fetchData", data)

                var seenContentIds = Set<String>()
                if data.count > 0 {
                    for content in data {
                        if let contentId = content.value(forKey: "contentId") as? String, !seenContentIds.contains(contentId) {
                            seenContentIds.insert(contentId)
                            self.downloads?.append(content)
                        }
                    }
                }
                
                self.organizeDownloads()
                DispatchQueue.main.async {
                    self.updateViewVisibility()
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    func formatDuration(_ duration: String) -> String {
        let components = duration.split(separator: ":").map { Int($0) ?? 0 }
        guard components.count == 3 else { return duration }
        
        let hours = components[0]
        let minutes = components[1]
        let seconds = components[2]
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "\(seconds)s"
        }
    }
    
    private func organizeDownloads() {
        self.shows = []
        self.movies = []
        self.comedy = []

        if let downloads = self.downloads, downloads.count > 0 {
            for download in downloads {
                if let type = download.value(forKey: "is_group") as? String {
                    switch type {
                    case "1":
                        self.shows?.append(download)
                    case "0":
                        self.movies?.append(download)
                    case "comedy":
                        self.comedy?.append(download)
                    default:
                        break
                    }
                }
            }
        }
    }
    
    private func updateViewVisibility() {
        var itemCount = 0

        switch selectedTab {
        case 0:
            itemCount = self.shows?.count ?? 0
        case 1:
            itemCount = self.movies?.count ?? 0
        case 2:
            itemCount = self.comedy?.count ?? 0
        default:
            break
        }

        if itemCount > 0 {
            self.recommendedView.isHidden = true
            self.videoViewStack.isHidden = false
        } else {
            self.getContentRecommended()
            self.videoViewStack.isHidden = true
            self.recommendedView.isHidden = false
        }
    }
//    func showDownloads () {
//        if Utils.checkUserVaildity() {
//            self.downloads = [DownloadContentModel]()
//            //            let realm = try! Realm()
//            //            let resultData = realm.objects(DownloadModel.self)
//            //            let data = resultData.toArray()
//            let data = CoreDataHandler().fetchDownloadedUrl("DownloadContentModel")
//            print(data)
//            if data.count > 0{
//                for i in 0..<data.count{
//                    self.downloads?.append(data[i])
//                }
//            }
//            
//            print(self.downloads)
//            self.shows = [DownloadContentModel]()
//            
//            if self.downloads?.count ?? 0 > 0{
//                for download in self.downloads!{
//                    if download.value(forKey: "type") as? String ?? "" == "shows"{
//                        print(download.value(forKey: "type") as? String ?? "")
//                        self.shows?.append(download)
//                    }else if download.value(forKey: "type") as? String ?? "" == "movies"{
//                        self.movies?.append(download)
//                    }else if download.value(forKey: "type") as? String ?? "" == "comedy"{
//                        self.comedy?.append(download)
//                    }
//                }
//            }
//            
//                        DownloadController().getDownloadedContent()
//            DispatchQueue.main.async {
//                self.tableView.reloadData()
//            }
//            
//            if let down = self.downloads {
//                var item = 0
//                switch selectedTab {
//                case 0:
//                    item = self.shows?.count ?? 0
//                    
//                    if self.downloads != nil {
//                        if (item > 0 ) {
//                            videoViewStack.isHidden = false
//                            recommendedView.isHidden = true
//                        }
//                        else {
//                            self.getContentRecommended()
//                            
//                            videoViewStack.isHidden = true
//                            recommendedView.isHidden = false
//                        }
//                    }
//                    else {
//                        self.getContentRecommended()
//                        videoViewStack.isHidden = true
//                        recommendedView.isHidden = false
//                    }
//                    
//                    
//                case 1:
//                    item = self.movies?.count ?? 0
//                    if self.downloads != nil {
//                        if (item > 0 ) {
//                            videoViewStack.isHidden = false
//                            recommendedView.isHidden = true
//                        }
//                        else {
//                            self.getContentRecommended()
//                            
//                            videoViewStack.isHidden = true
//                            recommendedView.isHidden = false
//                        }
//                    }
//                    else {
//                        self.getContentRecommended()
//                        videoViewStack.isHidden = true
//                        recommendedView.isHidden = false
//                    }
//                    
//                case 2:
//                    item = self.comedy?.count ?? 0
//                    if self.downloads != nil {
//                        if (item > 0 ) {
//                            videoViewStack.isHidden = false
//                            recommendedView.isHidden = true
//                        }
//                        else {
//                            self.getContentRecommended()
//                            
//                            videoViewStack.isHidden = true
//                            recommendedView.isHidden = false
//                        }
//                    }
//                    else {
//                        self.getContentRecommended()
//                        videoViewStack.isHidden = true
//                        recommendedView.isHidden = false
//                    }
//                    
//                default:
//                    print("no item...")
//                }
//                
//            }
//            
//            
//            //            if let downLoadData = self.downloads {
//            //                if (( downLoadData.comedy.count + downLoadData.shows.count + downLoadData.movie.count) > 0 ) {
//            //                    videoViewStack.isHidden = false
//            //                    recommendedView.isHidden = true
//            //                }
//            //                else {
//            //                    self.getContentRecommended()
//            //
//            //                    videoViewStack.isHidden = true
//            //                    recommendedView.isHidden = false
//            //                }
//            //            }
//            //            else {
//            //                self.getContentRecommended()
//            //                videoViewStack.isHidden = true
//            //                recommendedView.isHidden = false
//            //            }
//        }
//        //        else {
//        //            Globals.leftMenuSelectedIndex = IndexPath(row: 0, section: 0)
//        //            (self.tabBarController as? CustomTabBarController)!.selectHome()
//        //        }
//    }
    
    @IBAction func backButtonPressed(_ button : UIBarButtonItem) {
        Globals.isFromDownload = false
        Globals.leftMenuSelectedIndex = IndexPath(row: 0, section: 0)
        (self.tabBarController as? CustomTabBarController)!.selectHome()
    }
    
    @IBAction func selectAllItems(_ button : UIButton) {
        
        //selectedIndicies.removeAll()
        if downloads != nil {
            var count = 0
            switch selectedTab {
            case 0:
                count = self.shows?.count ?? 0
                
            case 1:
                count = self.movies?.count ?? 0
            case 2:
                count = self.comedy?.count ?? 0
            default:
                count = 0
            }
            if selectedIndicies.count == count
            {
//                self.selectAllLabel.text = "Unselect All"
//                self.buttonSelectAll.setImage(UIImage.init(named: "d_select"), for: .normal)
                selectedIndicies.removeAll()
                self.buttonDelete.isHidden = true
                self.viewSelectAll.isHidden = true
                tableView.allowsSelection = true
                self.buttonDelete.setTitle("Delete selected", for: .normal)
                self.setSelectButton(bSelected: true)
                tableView.reloadData()
                
            }
            else {
                self.setSelectButton(bSelected: false)
                self.selectAllLabel.text = "Unselect All"
                self.buttonSelectAll.setImage(UIImage.init(named: "d_select"), for: .normal)
                
                selectedIndicies.removeAll()
                for i in 0...(count - 1) {
                    selectedIndicies.append(i)
                }
                
                print("selectedIndicies - \(selectedIndicies)")
                self.buttonDelete.setTitle("Delete selected (\(selectedIndicies.count))", for: .normal)
                tableView.reloadData()
            }
        }
        
    }
    
    @IBAction func deleteSelectedItems(_ button : UIButton) {
        if let down = downloads {
            switch selectedTab {
            case 0:
                var lastIndex: Int? = nil
                
                for index in self.selectedIndicies.sorted(by: >) {
                    guard lastIndex != index else {
                        continue
                    }
                                        CoreDataHandler().deleteDownloadedData("DownloadContentModel", objc: self.shows?[index] ?? DownloadContentModel())
                    self.shows?.remove(at: index)
                    lastIndex = index
                }
                
            case 1:
                var lastIndex: Int? = nil
                
                for index in self.selectedIndicies.sorted(by: >) {
                    guard lastIndex != index else {
                        continue
                    }
                                    CoreDataHandler().deleteDownloadedData("DownloadContentModel", objc: self.movies?[index] ?? DownloadContentModel())
                    self.movies?.remove(at: index)
                    lastIndex = index
                }
            case 2:
                var lastIndex: Int? = nil
                
                for index in self.selectedIndicies.sorted(by: >) {
                    guard lastIndex != index else {
                        continue
                    }
                                        CoreDataHandler().deleteDownloadedData("DownloadContentModel", objc: self.shows?[index] ?? DownloadContentModel())
                    self.comedy?.remove(at: index)
                    lastIndex = index
                }
                
            default: break
            }
            //            DownloadController().replaceDownloadData(downloads: down)
            
            print("selectedIndicies - \(selectedIndicies)")
            
            selectedIndicies.removeAll()
            self.buttonDelete.isHidden = true
            self.viewSelectAll.isHidden = true
            tableView.allowsSelection = true
            self.buttonDelete.setTitle("Delete selected", for: .normal)
            self.setSelectButton(bSelected: false)
            self.showDownloads()
            tableView.reloadData()
        }
    }
    
    
//    
//    
//    func deleteItemsFromCoreData(_ items: [DownloadContentModel]?) {
//           guard let items = items else { return }
//           let coreDataHandler = CoreDataHandler() // Instantiate your CoreDataHandler
//           
//           for item in items {
//               coreDataHandler.removeAllDownloadedVideo()// Call the deleteManagedObject method
//           }
//       }
//    
//    
//    
//    
//    
//    
//    
//    
    
    func getContentRecommended() {
        DispatchQueue.main.async {
            
            self.indictaor.startAnimating()
        }
        DispatchQueue.global().async {
            HomeRequest().getContentRecommended(userId: nil) { (response, error) in
                
                print("Detail getContentRecommended - \( response)")
                if let res = response as? ModelRecommended {
                    
                    self.recommendedList = res
                    print("Detail getContentRecommended - \( self.recommendedList?.content.count ?? 0)")
                    
                    DispatchQueue.main.async {
                        self.indictaor.stopAnimating()
                        
                        self.collectionView.delegate = self
                        self.collectionView.dataSource = self
                        self.collectionView.reloadData()
                    }
                }
            }
        }
    }
    
}


extension DownloadsViewController : CustomSegmentedControlDelegate,DownloadCarbonkitDelegate {
    
    func backButton() {
        if isfromPush{
            // If currently in seasons view, reset and go back to Home tab on CustomTabBarController
            Globals.isFromDownload = false
            Globals.leftMenuSelectedIndex = IndexPath(row: 0, section: 0)
            
            self.navigationController?.popViewController(animated: true)
        }
        else{
            if let customTabBarController = self.customTabbarController as? CustomTabBarController {
                customTabBarController.selectHome()
            }
        }
        
      
    }
    
    
    
    func changeTab(to index: Int) {
        print("Next index is - \(index)")
        
        if index == 0 {
            Utils.appsFlyerLogging(name: "Downloadspage", values: Utils.appsFlyerPageLogging(title: "shows"))
        }
        else if index == 1 {
            Utils.appsFlyerLogging(name: "Downloadspage", values: Utils.appsFlyerPageLogging(title: "movies"))
        }
        else if index == 2 {
            Utils.appsFlyerLogging(name: "Downloadspage", values: Utils.appsFlyerPageLogging(title: "comedy"))
        }
        
        selectedTab = index
        selectedIndicies.removeAll()
        self.buttonDelete.isHidden = true
        self.viewSelectAll.isHidden = true
        tableView.allowsSelection = true
        self.buttonDelete.setTitle("Delete selected", for: .normal)
        self.setSelectButton(bSelected: false)
        
        DispatchQueue.main.async {
            self.tableView.reloadData()
        }
    }
    
    func change(to index: Int) {
        //		print("Next index is - \(index)")
        //
        //        if index == 0 {
        //            Utils.appsFlyerLogging(name: "Downloadspage", values: Utils.appsFlyerPageLogging(title: "shows"))
        //        }
        //        else if index == 1 {
        //            Utils.appsFlyerLogging(name: "Downloadspage", values: Utils.appsFlyerPageLogging(title: "movies"))
        //        }
        //        else if index == 2 {
        //            Utils.appsFlyerLogging(name: "Downloadspage", values: Utils.appsFlyerPageLogging(title: "comedy"))
        //        }
        //
        //		selectedTab = index
        //		selectedIndicies.removeAll()
        //		self.buttonDelete.isHidden = true
        //		self.viewSelectAll.isHidden = true
        //		tableView.allowsSelection = true
        //		self.buttonDelete.setTitle("Delete selected", for: .normal)
        //        self.setSelectButton(bSelected: false)
        //
        //		DispatchQueue.main.async {
        //			self.tableView.reloadData()
        //		}
    }
}

//extension DownloadsViewController : UITableViewDelegate, UITableViewDataSource {
//    
//    func numberOfSections(in tableView: UITableView) -> Int {
//        return 1
//    }
//    
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        
//        switch selectedTab {
//        case 0:
//            return self.shows?.count ?? 0
//        case 1:
//            return self.movies?.count ?? 0
//        case 2:
//            return self.comedy?.count ?? 0
//        default:
//            return 0
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
//        if let tableCell = cell as? VideoTableCell {
//            
//            if ( self.selectedIndicies.contains(indexPath.row)) {
//                cell.isSelected = true
//                tableCell.buttonSelect.setImage(UIImage(named: "fill-tick"), for: .normal)
//            }
//            else {
//                cell.isSelected = false
//                tableCell.buttonSelect.setImage(UIImage(named: "outline-gray"), for: .normal)
//            }
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        
//        if let cell = tableView.dequeueReusableCell(withIdentifier: "VideoTableCell", for: indexPath) as? VideoTableCell {
//            cell.viewController = self
//            
//            if let down = self.downloads {
//                var item : DownloadContentModel?
//                switch selectedTab {
//                case 0:
//                    item = self.shows?[indexPath.row]
//                case 1:
//                    item = self.movies?[indexPath.row]
//                case 2:
//                    item = self.comedy?[indexPath.row]
//                default:
//                    print("no item...")
//                }
//                
//                if let i = item {
//                    cell.labelTitle.text = (i.value(forKey: "seasonTitle") as? String ?? "") + "-" + (i.value(forKey: "seriesTitle") as? String ?? "")
//                    cell.labelDetail.text = i.value(forKey: "title") as? String ?? ""
//                    //                    if let meta = i.meta
//                    //                    {
//                    //                        cell.labelCategory.text = meta.genre
//                    //                    }
//                    //                    else {
//                    //                        cell.labelCategory.text = ""
//                    //                    }
//                    cell.labelDuration.text = i.value(forKey: "mediaDuration") as? String ?? ""
//                    DispatchQueue.main.async {
//                        //                        let path = DownloadController().documentDirPath(type: "thumbs", name: i.id)
//                        print(i.value(forKey: "mediaThumb") as? String ?? "")
//                        let image = i.value(forKey: "mediaThumb") as? String ?? ""
//                        cell.imageThumb.setImageWithURLAlamofire(image, placeholderImageName: "masti-placeholder1 (1)")
//                        
//                    }
//                    //                    if Network.reachability?.status == .unreachable{
//                    //                        print("Hello")
//                    //                    }else{
//                    //                        if Globals.isSubscribe != true {
//                    //                            if ( i.access_type == "paid" ) {
//                    //                                let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "")!
//                    //                                let data = try? Data(contentsOf: svg)
//                    //                                let receivedimage: SVGKImage = SVGKImage(data: data)
//                    //                                cell.imagePremium.image = receivedimage.uiImage
//                    //                                cell.imagePremium.isHidden = false
//                    //                                cell.imagePremiumFree.isHidden = true
//                    //                            }
//                    //                            else {
//                    //                                cell.imagePremiumFree.isHidden = false
//                    //                                cell.imagePremium.isHidden = true
//                    //                                cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
//                    //                            }
//                    //                        }else{
//                    //                            cell.imagePremium.isHidden = true
//                    //                            cell.imagePremiumFree.isHidden = true
//                    //                        }
//                    //                    }
//                    //                    if let layout_thumbs = i.thumbs {
//                    //                        if let imagePath = layout_thumbs.first?.thumb.medium{
//                    //                            cell.downloadShowImage(imagePath: imagePath)
//                    //                        }
//                    //                        else {
//                    //                            print("NO imagepath")
//                    //                        }
//                    //                    }
//                }
//            }
//            return cell
//        }
//        else {
//            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
//            cell.backgroundColor = UIColor.clear
//            return cell
//        }
//        tableView.reloadData()
//    }
//    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 98.0
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        print("didSelectRowAt - \(indexPath.row)")
//        tableView.deselectRow(at: indexPath, animated: true)
//        
//        
//        var download = self.downloads![indexPath.row]
//        
//        let item = download
//        
//        
//        if let down = self.downloads {
//            var item : DownloadContentModel?
//            switch selectedTab {
//            case 0:
//                item = self.shows?[indexPath.row]
//            case 1:
//                item = self.movies?[indexPath.row]
//            case 2:
//                item = self.comedy?[indexPath.row]
//            default:
//                print("no item...")
//            }
//            
//            DispatchQueue.main.async {
////                if let contentDetail = self.storyboard?.instantiateViewController(identifier: "NewVideoVC") as? NewVideoVC {
//                if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
//                    
//                    let dicModelContentDetails =   CoreDataHandler().decodeModelContentDetailDictionary(fileName: item?.value(forKey: "modelContentDetail") as? String ?? "")
//                    let dicModelSeasonEpisode =   CoreDataHandler().decodeModelModelSeasonEpisodeDictionary(fileName: item?.value(forKey: "modelSeasonEpisode") as? String ?? "")
//                    
//                    
//                    contentDetail.isFromDownload = true
//                    contentDetail.contentId = item?.value(forKey: "contentId") as? String ?? ""
//                    //                    contentDetail.contentDetail?.content = (item?.contentDetails)!
//                    contentDetail.contentDetail?.content.age_group = item?.value(forKey: "ageRated") as? String ?? ""
//                    contentDetail.contentDetail?.content.des = item?.value(forKey: "desc") as? String ?? ""
//                    contentDetail.contentDetail?.content.duration = item?.value(forKey: "mediaDuration") as? String ?? ""
//                    contentDetail.contentDetail?.content.id = item?.value(forKey: "contentId") as? String ?? ""
//                    contentDetail.contentDetail?.content.is_group = item?.value(forKey: "is_group") as? String ?? ""
//                    contentDetail.contentDetail?.content.season_id = item?.value(forKey: "seasonId") as? String ?? ""
//                    contentDetail.contentDetail?.content.season_title = item?.value(forKey: "seasonTitle") as? String ?? ""
//                    //                    contentDetail.contentDetail?.content.season_id = item?.seasonId ?? ""
//                    contentDetail.contentDetail?.content.series_title = item?.value(forKey: "seriesTitle") as? String ?? ""
//                    contentDetail.contentDetail?.content.episode_number = item?.value(forKey: "episodeNumber") as? String ?? ""
////                    contentDetail.playVideoOffline(url: item?.value(forKey: "url") as? String ?? "", contentId: item?.value(forKey: "contentId") as? String ?? "",content: item?.value(forKey: "contentDetails") as? ModelContentDetail ?? ModelContentDetail(), episode: item?.value(forKey: "episodeData") as? ModelSeasonEpisode ?? ModelSeasonEpisode())
//                    
//                    contentDetail.playVideoOffline(url: item?.value(forKey: "url") as? String ?? "", contentId: item?.value(forKey: "contentId") as? String ?? "",content: dicModelContentDetails!, episode: dicModelSeasonEpisode!)
//                    
//                    print(self.navigationController)
//                    
////                    self.present(contentDetail, animated: true)
//                    Analytics.logEvent("DOWNLOAD_ITEM_VIEWED", parameters: [
//                                            "user-Id": Globals.LookUpuserId as NSObject,
//                                            "Device": "ios" as NSObject
//                                        ])
//                    self.navigationController?.pushViewController(contentDetail, animated: true)
//                }
//            }
//            
//            //			if let i = item {
//            //				if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
//            //
//            //					let detail = ModelContent(content: i)
//            //                    contentDetail.isFromDownload = true
//            //					contentDetail.contentDetail = detail
//            //					contentDetail.contentId = i.id
//            //					self.navigationController?.pushViewController(contentDetail, animated: true)
//            //				}
//            //			}
//        }
//    }
//    
//    func downloadview(url: String, contentId: String, content: ModelContentDetail, episode: ModelSeasonEpisode)   {
//        
//        self.videoView.isFullScreen = false
//        self.videoView.commonInit()
//        self.videoView.isFromContinueWatching = true
//        self.videoView.fullScreenVideo(button: UIButton())
//        self.videoView.contentInfo = content
//        self.videoView.episode = episode
//        self.videoView.playVideoWithFileName(url , ctntId: contentId, offline: true)
//        self.videoView.setInfo(content: content, episode: episode, isLast: true)
//
//    }
//    
//    
//    
//    func selectionChangedAt(_ indexPath : IndexPath, selected: Bool) {
//        print("itemSelectedAt - \(indexPath), selected - \(selected)")
//        
//        if ( selected ){
//            selectedIndicies.append(indexPath.row)
//        }
//        else {
//            if let ind = selectedIndicies.firstIndex(of: indexPath.row) {
//                selectedIndicies.remove(at: ind)
//            }
//        }
//        
//        print("selectedIndicies - \(selectedIndicies)")
//        
//        if (self.selectedIndicies.count == 0) {
//            self.buttonDelete.isHidden = true
//            self.viewSelectAll.isHidden = true
//            tableView.allowsSelection = true
//            self.buttonDelete.setTitle("Delete selected", for: .normal)
//            self.setSelectButton(bSelected: false)
//            
//            
//        }
//        else {
//            if let down = downloads {
//                var count = 0
//                switch selectedTab {
//                case 0:
//                    count = self.shows?.count ?? 0
//                    
//                case 1:
//                    count = self.movies?.count ?? 0
//                case 2:
//                    count = self.comedy?.count ?? 0
//                default:
//                    count = 0
//                }
//                if selectedIndicies.count == count
//                {
//                    self.setSelectButton(bSelected: true)
//                    
//                }
//                else {
//                    self.setSelectButton(bSelected: false)
//                    
//                }
//            }
//            self.buttonDelete.isHidden = false
//            self.viewSelectAll.isHidden = false
//            tableView.allowsSelection = false
//            self.buttonDelete.setTitle("Delete selected (\(selectedIndicies.count))", for: .normal)
//        }
//    }
//}
extension DownloadsViewController : UITableViewDelegate, UITableViewDataSource 
{
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        switch selectedTab {
        case 0:
            return self.shows?.count ?? 0
        case 1:
            return self.movies?.count ?? 0
//        case 2:
//            return self.comedy?.count ?? 0
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if let tableCell = cell as? VideoTableCell {
            
            if ( self.selectedIndicies.contains(indexPath.row)) {
                cell.isSelected = true
                tableCell.buttonSelect.setImage(UIImage(named: "fill-tick"), for: .normal)
            }
            else {
                cell.isSelected = false
                tableCell.buttonSelect.setImage(UIImage(named: "outline-gray"), for: .normal)
            }
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if let cell = tableView.dequeueReusableCell(withIdentifier: "VideoTableCell", for: indexPath) as? VideoTableCell {
            cell.viewController = self
//            cell.imageRent.isHidden = true
            cell.imagePremium.isHidden = true
            cell.imagePremiumFree.isHidden = true
            if self.downloads != nil {
                var item : DownloadContentModel?
                switch selectedTab {
                case 0:
                    item = self.shows?[indexPath.row]
                    cell.labelTitle.text = (item!.value(forKey: "seasonTitle") as? String ?? "") + "-" + (item!.value(forKey: "seriesTitle") as? String ?? "")
                case 1:
                    item = self.movies?[indexPath.row]
                    cell.labelTitle.text = (item!.value(forKey: "title") as? String ?? "")
//                case 2:
//                    item = self.comedy?[indexPath.row]
                default:
                    print("no item...")
                }
            
                
                
                
                
                if let i = item {
//                    cell.labelTitle.text = (i.value(forKey: "seasonTitle") as? String ?? "") + "-" + (i.value(forKey: "seriesTitle") as? String ?? "")
                    cell.labelDetail.text = i.value(forKey: "title") as? String ?? ""
                    print(i.value(forKey: "seasonName") as? String ?? "")
                    print(i.value(forKey: "seasonId") as? String ?? "")
                    
                    
                    let duration = i.value(forKey: "mediaDuration") as? String ?? ""
                    cell.labelDuration.text = formatDuration(duration)
//                    cell.imageRent.isHidden = true
                    DispatchQueue.main.async {
                        //                        let path = DownloadController().documentDirPath(type: "thumbs", name: i.id)
                        print(i.value(forKey: "mediaThumb") as? String ?? "")
                        let image = i.value(forKey: "mediaThumb") as? String ?? ""
//                        cell.imageThumb.setImageWithURLKingfisher(image, placeholderImageName: "masti-placeholder1 (1)")
                        if let imageData = Data(base64Encoded: image) {
                                    // Convert Data to UIImage
                                    let image2 = UIImage(data: imageData)
                                    
                                    // Assign UIImage to UIImageView
                                    DispatchQueue.main.async {
                                        cell.imageThumb.image = image2
                                    }
                                }
                        
                    }
                    
                }
            }
            return cell
        }
        else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.backgroundColor = UIColor.clear
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 98.0
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("didSelectRowAt - \(indexPath.row)")
        tableView.deselectRow(at: indexPath, animated: true)
        
        if self.downloads != nil {
            var item : DownloadContentModel?
            switch selectedTab {
            case 0:
                item = self.shows?[indexPath.row]
            case 1:
                item = self.movies?[indexPath.row]
//            case 2:
//                item = self.comedy?[indexPath.row]
            default:
                print("no item...")
            }
            
            DispatchQueue.main.async {
                if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                    
                    let dicModelContentDetails =   CoreDataHandler().decodeModelContentDetailDictionary(fileName: item?.value(forKey: "modelContentDetail") as? String ?? "")
                    let dicModelSeasonEpisode =   CoreDataHandler().decodeModelModelSeasonEpisodeDictionary(fileName: item?.value(forKey: "modelSeasonEpisode") as? String ?? "")
                    
                    
                    contentDetail.isFromDownload = true
                    contentDetail.contentId = item?.value(forKey: "contentId") as? String ?? ""
                    //                    contentDetail.contentDetail?.content = (item?.contentDetails)!
                    contentDetail.contentDetail?.content.age_group = item?.value(forKey: "ageRated") as? String ?? ""
                    contentDetail.contentDetail?.content.des = item?.value(forKey: "desc") as? String ?? ""
                    contentDetail.contentDetail?.content.duration = item?.value(forKey: "mediaDuration") as? String ?? ""
                    contentDetail.contentDetail?.content.id = item?.value(forKey: "contentId") as? String ?? ""
                    contentDetail.contentDetail?.content.is_group = item?.value(forKey: "is_group") as? String ?? ""
                    contentDetail.contentDetail?.content.season_id = item?.value(forKey: "seasonId") as? String ?? ""
                    contentDetail.contentDetail?.content.season_title = item?.value(forKey: "seasonTitle") as? String ?? ""
                    //                    contentDetail.contentDetail?.content.season_id = item?.seasonId ?? ""
                    contentDetail.contentDetail?.content.series_title = item?.value(forKey: "seriesTitle") as? String ?? ""
                    contentDetail.contentDetail?.content.episode_number = item?.value(forKey: "episodeNumber") as? String ?? ""
//                    contentDetail.playVideoOffline(url: item?.value(forKey: "url") as? String ?? "", contentId: item?.value(forKey: "contentId") as? String ?? "",content: item?.value(forKey: "contentDetails") as? ModelContentDetail ?? ModelContentDetail(), episode: item?.value(forKey: "episodeData") as? ModelSeasonEpisode ?? ModelSeasonEpisode())
                    
                    self.playVideoOffline(url: item?.value(forKey: "url") as? String ?? "", contentId: item?.value(forKey: "contentId") as? String ?? "",content: dicModelContentDetails!, episode: dicModelSeasonEpisode!)
//                    self.navigationController?.pushViewController(contentDetail, animated: true)
                }
            }
            
            //            if let i = item {
            //                if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
            //
            //                    let detail = ModelContent(content: i)
            //                    contentDetail.isFromDownload = true
            //                    contentDetail.contentDetail = detail
            //                    contentDetail.contentId = i.id
            //                    self.navigationController?.pushViewController(contentDetail, animated: true)
            //                }
            //            }
        }
    }
    func playVideoOffline(url: String, contentId: String, content: ModelContentDetail, episode: ModelSeasonEpisode) {
        
        //        //        print("Playing video offline...")
        //        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [self] in
        //
        //            //            if ( self.screenDisappeared == false) {
        //            //            if let downloadPath = self.contentDetail?.content.download_path {
        //
        //            self.videoView.isFullScreen = false
        //            self.videoView.commonInit()
        //            self.videoView.isFromContinueWatching = true
        //            self.videoView.fullScreenVideo(button: UIButton())
        //            self.videoView.contentInfo = content
        //            self.videoView.episode = episode
        //            self.videoView.playVideoWithFileName(url , ctntId: contentId, offline: true)
        //            self.videoView.setInfo(content: content, episode: episode, isLast: true)
        //            ////            }
        //            //        }
        //        }
        
        adView = {
            let view = UIView()
            view.backgroundColor = .clear
            view.layer.cornerRadius = 5
            return view
        }()
        //    let label1: UILabel = {
        //        let label = UILabel()
        //        label.text = "Age Ratings"
        //        label.textColor = .white
        //        label.textAlignment = .center
        //        label.layer.borderWidth = 0.5
        //        label.layer.borderColor = UIColor.white.cgColor
        //        label.layer.cornerRadius = 5
        //        label.font = UIFont.boldSystemFont(ofSize: 16)
        //        return label
        //    }()
        adView2 = {
            let view2 = UIView()
            view2.backgroundColor = .clear
            view2.layer.cornerRadius = 5
            return view2
        }()
        label1 = {
            let label = PaddedLabel()
            if content.agegroup_description == ""{
                if content.age_group == "999"
                {
                    label.text = " U "
                }
                else if content.age_group == "-1"
                {
                    label.text = " Rated A "
                }
                else if content.age_group == "16"
                {
                    label.text = " U/A 16+ "
                }
                else if content.age_group == "18"
                {
                    label.text = " U/A 18+ "
                }
                else if content.age_group == "13"
                {
                    label.text = " U/A 13+ "
                }
                else
                {
                    label.text = ""
                }
            }else{
                label.text = " " + "\(content.agegroup_description)" + " "
            }
            label.textColor = .white
            label.textAlignment = .center
            label.font = UIFont.boldSystemFont(ofSize: 16)
            label.textInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10) // Padding
            label.layer.borderColor = UIColor.white.cgColor
            label.layer.borderWidth = 2
            label.layer.cornerRadius = 8
            label.layer.masksToBounds = true
            return label
        }()
        label2 = {
            let label = UILabel()
            label.text = content.meta?.genre
            label.textColor = .white
            label.textAlignment = .center
            label.font = UIFont.boldSystemFont(ofSize: 16)
            return label
        }()
        label3 = {
            let label = UILabel()
            label.text = content.title
            label.textColor = .white
            label.textAlignment = .center
            label.font = UIFont.boldSystemFont(ofSize: 16)
            return label
        }()
        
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
//        self.addChild(playerController)
        
        
        //        self.videoView.playVideoWithFileName(url , ctntId: contentId, offline: true)
        //        self.videoView.setInfo(content: content, episode: episode, isLast: true)
     //   self.view.addSubview(playerController.view)
        
        
        
        
        
        NotificationCenter.default.addObserver(self,
                                                  selector: #selector(playerDidFinishPlaying),
                                                  name: .AVPlayerItemDidPlayToEndTime,
                                                  object: player?.currentItem)
        playerController.view.frame = self.view.frame
        playerController.exitsFullScreenWhenPlaybackEnds = true
        playerController.contentOverlayView?.addSubview(adView)
        adView.translatesAutoresizingMaskIntoConstraints = false
        adView.heightAnchor.constraint(equalToConstant: 60).isActive = true
        //                       adView.bottomAnchor.constraint(equalTo: adView.superview!.bottomAnchor, constant: -20).isActive = true
        adView.topAnchor.constraint(equalTo: adView.superview!.topAnchor, constant: 65).isActive = true
        adView.leadingAnchor.constraint(equalTo: adView.superview!.leadingAnchor, constant: 30).isActive = true
        //adView.trailingAnchor.constraint(equalTo: adView.superview!.trailingAnchor, constant: -1200).isActive = true
        adView.widthAnchor.constraint(equalToConstant: 200).isActive = true
        
        
        playerController.contentOverlayView?.addSubview(adView2)
        adView2.translatesAutoresizingMaskIntoConstraints = false
        adView2.heightAnchor.constraint(equalToConstant: 60).isActive = true
        adView2.topAnchor.constraint(equalTo: adView2.superview!.topAnchor, constant: 50).isActive = true//MARK: Title label top adjustment
        adView2.centerXAnchor.constraint(equalTo: adView2.superview!.centerXAnchor, constant: 20).isActive = true
//        adView2.centerYAnchor.constraint(equalTo: adView2.superview!.centerYAnchor, constant: -20).isActive = true
        adView2.widthAnchor.constraint(equalToConstant: 200).isActive = true

        adView2.addSubview(label3)
        label3.translatesAutoresizingMaskIntoConstraints = false

        
        
        adView.addSubview(label1)
        label1.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label1.topAnchor.constraint(equalTo: adView.topAnchor, constant: 8),
            label1.centerXAnchor.constraint(equalTo: adView.centerXAnchor),
            label1.leadingAnchor.constraint(greaterThanOrEqualTo: adView.leadingAnchor, constant: 8),
            label1.trailingAnchor.constraint(lessThanOrEqualTo: adView.trailingAnchor, constant: -8)
        ])
        
        // Add second label to adView and configure its constraints
        adView.addSubview(label2)
        label2.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label2.topAnchor.constraint(equalTo: label1.bottomAnchor, constant: 2),
            label2.centerXAnchor.constraint(equalTo: adView.centerXAnchor),
            label2.leadingAnchor.constraint(greaterThanOrEqualTo: adView.leadingAnchor, constant: 8),
            label2.trailingAnchor.constraint(lessThanOrEqualTo: adView.trailingAnchor, constant: -8),
            label2.bottomAnchor.constraint(equalTo: adView.bottomAnchor, constant: -8)
        ])
        
//        if let contentOverlayView = playerController.contentOverlayView {
//                   let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(handleTap))
//                   tapGestureRecognizer.numberOfTapsRequired = 1
//                   contentOverlayView.addGestureRecognizer(tapGestureRecognizer)
//               }
        timeControlStatusObserver = player?.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self] player, change in
                   self?.handleTimeControlStatusChange(status: player.timeControlStatus)
               }
//        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(handleTap))
//        playerController.contentOverlayView!.addGestureRecognizer(tapGestureRecognizer)

        
        
        
        player.play()
        AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.landscape, andRotateTo: UIInterfaceOrientation.landscapeRight)
        self.hideLabelAfter7Seconds()
        
        self.navigationController?.pushViewController(playerController, animated: true)
    }
    @objc func handleTap() {
           showLabel()
           hideLabelAfter7Seconds()
       }
    func hideLabelAfter7Seconds() {
           // Invalidate any existing timer
           hideLabelTimer?.invalidate()
           
           // Create a new timer
           hideLabelTimer = Timer.scheduledTimer(timeInterval: 7.0, target: self, selector: #selector(hideLabel), userInfo: nil, repeats: false)
       }
    @objc func playerDidFinishPlaying(notification: Notification) {
        print("Video finished playing, restarting...")
        player?.seek(to: .zero)
//        player?.play()
    }

    @objc func hideLabel() {
           adView.isHidden = true
       }
       
       func showLabel() {
           adView.isHidden = false
       }
    func handleTimeControlStatusChange(status: AVPlayer.TimeControlStatus) {
          switch status {
          case .playing:
              print("AVPlayer is playing")
            handleTap()
              // Handle play event here
          case .paused:
              print("AVPlayer is paused")
              handleTap()              // Handle pause event here
          case .waitingToPlayAtSpecifiedRate:
              print("AVPlayer is waiting to play at specified rate")
              // Handle waiting event here if needed
          @unknown default:
              fatalError("Unknown AVPlayer.TimeControlStatus")
          }
      }
    
    func selectionChangedAt(_ indexPath : IndexPath, selected: Bool) {
        print("itemSelectedAt - \(indexPath), selected - \(selected)")
        
        if ( selected ){
            selectedIndicies.append(indexPath.row)
        }
        else {
            if let ind = selectedIndicies.firstIndex(of: indexPath.row) {
                selectedIndicies.remove(at: ind)
            }
        }
        
        print("selectedIndicies - \(selectedIndicies)")
        
        if (self.selectedIndicies.count == 0) {
            self.buttonDelete.isHidden = true
            self.viewSelectAll.isHidden = true
            tableView.allowsSelection = true
            self.buttonDelete.setTitle("Delete selected", for: .normal)
            self.setSelectButton(bSelected: false)
            
            
        }
        else {
            if downloads != nil {
                var count = 0
                switch selectedTab {
                case 0:
                    count = self.shows?.count ?? 0
                    
                case 1:
                    count = self.movies?.count ?? 0
                case 2:
                    count = self.comedy?.count ?? 0
                default:
                    count = 0
                }
                if selectedIndicies.count == count
                {
                    self.setSelectButton(bSelected: true)
                    
                }
                else {
                    self.setSelectButton(bSelected: false)
                    
                }
            }
            self.buttonDelete.isHidden = false
            self.viewSelectAll.isHidden = false
            tableView.allowsSelection = false
            self.buttonDelete.setTitle("Delete selected (\(selectedIndicies.count))", for: .normal)
        }
    }
}
/*
{
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        switch selectedTab {
        case 0:
            return self.shows?.count ?? 0
        case 1:
            return self.movies?.count ?? 0
        case 2:
            return self.comedy?.count ?? 0
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if let tableCell = cell as? VideoTableCell {
            
            if ( self.selectedIndicies.contains(indexPath.row)) {
                cell.isSelected = true
                tableCell.buttonSelect.setImage(UIImage(named: "fill-tick"), for: .normal)
            }
            else {
                cell.isSelected = false
                tableCell.buttonSelect.setImage(UIImage(named: "outline-gray"), for: .normal)
            }
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if let cell = tableView.dequeueReusableCell(withIdentifier: "VideoTableCell", for: indexPath) as? VideoTableCell {
            cell.viewController = self
//            cell.imageRent.isHidden = true
            cell.imagePremium.isHidden = true
            cell.imagePremiumFree.isHidden = true
            if self.downloads != nil {
                var item : DownloadContentModel?
                switch selectedTab {
                case 0:
                    item = self.shows?[indexPath.row]
                case 1:
                    item = self.movies?[indexPath.row]
                case 2:
                    item = self.comedy?[indexPath.row]
                default:
                    print("no item...")
                }
            
                
                
                
                
                if let i = item {
                    cell.labelTitle.text = (i.value(forKey: "seasonTitle") as? String ?? "") + "-" + (i.value(forKey: "seriesTitle") as? String ?? "")
                    cell.labelDetail.text = i.value(forKey: "title") as? String ?? ""
                    print(i.value(forKey: "seasonName") as? String ?? "")
                    print(i.value(forKey: "seasonId") as? String ?? "")
                    cell.labelDuration.text = i.value(forKey: "mediaDuration") as? String ?? ""
//                    cell.imageRent.isHidden = true
                    DispatchQueue.main.async {
                        //                        let path = DownloadController().documentDirPath(type: "thumbs", name: i.id)
                        print(i.value(forKey: "mediaThumb") as? String ?? "")
                        let image = i.value(forKey: "mediaThumb") as? String ?? ""
//                        cell.imageThumb.setImageWithURLKingfisher(image, placeholderImageName: "masti-placeholder1 (1)")
                        if let imageData = Data(base64Encoded: image) {
                                    // Convert Data to UIImage
                                    let image2 = UIImage(data: imageData)
                                    
                                    // Assign UIImage to UIImageView
                                    DispatchQueue.main.async {
                                        cell.imageThumb.image = image2
                                    }
                                }
                        
                    }
                    
                }
            }
            return cell
        }
        else {
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.backgroundColor = UIColor.clear
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 98.0
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("didSelectRowAt - \(indexPath.row)")
        tableView.deselectRow(at: indexPath, animated: true)
        
        if self.downloads != nil {
            var item : DownloadContentModel?
            switch selectedTab {
            case 0:
                item = self.shows?[indexPath.row]
            case 1:
                item = self.movies?[indexPath.row]
            case 2:
                item = self.comedy?[indexPath.row]
            default:
                print("no item...")
            }
            
            DispatchQueue.main.async {
                if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                    
                    let dicModelContentDetails =   CoreDataHandler().decodeModelContentDetailDictionary(fileName: item?.value(forKey: "modelContentDetail") as? String ?? "")
                    let dicModelSeasonEpisode =   CoreDataHandler().decodeModelModelSeasonEpisodeDictionary(fileName: item?.value(forKey: "modelSeasonEpisode") as? String ?? "")
                    
                    
                    contentDetail.isFromDownload = true
                    contentDetail.contentId = item?.value(forKey: "contentId") as? String ?? ""
                    //                    contentDetail.contentDetail?.content = (item?.contentDetails)!
                    contentDetail.contentDetail?.content.age_group = item?.value(forKey: "ageRated") as? String ?? ""
                    contentDetail.contentDetail?.content.des = item?.value(forKey: "desc") as? String ?? ""
                    contentDetail.contentDetail?.content.duration = item?.value(forKey: "mediaDuration") as? String ?? ""
                    contentDetail.contentDetail?.content.id = item?.value(forKey: "contentId") as? String ?? ""
                    contentDetail.contentDetail?.content.is_group = item?.value(forKey: "is_group") as? String ?? ""
                    contentDetail.contentDetail?.content.season_id = item?.value(forKey: "seasonId") as? String ?? ""
                    contentDetail.contentDetail?.content.season_title = item?.value(forKey: "seasonTitle") as? String ?? ""
                    //                    contentDetail.contentDetail?.content.season_id = item?.seasonId ?? ""
                    contentDetail.contentDetail?.content.series_title = item?.value(forKey: "seriesTitle") as? String ?? ""
                    contentDetail.contentDetail?.content.episode_number = item?.value(forKey: "episodeNumber") as? String ?? ""
//                    contentDetail.playVideoOffline(url: item?.value(forKey: "url") as? String ?? "", contentId: item?.value(forKey: "contentId") as? String ?? "",content: item?.value(forKey: "contentDetails") as? ModelContentDetail ?? ModelContentDetail(), episode: item?.value(forKey: "episodeData") as? ModelSeasonEpisode ?? ModelSeasonEpisode())
                    
                    self.playVideoOffline(url: item?.value(forKey: "url") as? String ?? "", contentId: item?.value(forKey: "contentId") as? String ?? "",content: dicModelContentDetails!, episode: dicModelSeasonEpisode!)
//                    self.navigationController?.pushViewController(contentDetail, animated: true)
                }
            }
            
            //            if let i = item {
            //                if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
            //
            //                    let detail = ModelContent(content: i)
            //                    contentDetail.isFromDownload = true
            //                    contentDetail.contentDetail = detail
            //                    contentDetail.contentId = i.id
            //                    self.navigationController?.pushViewController(contentDetail, animated: true)
            //                }
            //            }
        }
    }
    func playVideoOffline(url: String, contentId: String, content: ModelContentDetail, episode: ModelSeasonEpisode) {
        
        //        //        print("Playing video offline...")
        //        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [self] in
        //
        //            //            if ( self.screenDisappeared == false) {
        //            //            if let downloadPath = self.contentDetail?.content.download_path {
        //
        //            self.videoView.isFullScreen = false
        //            self.videoView.commonInit()
        //            self.videoView.isFromContinueWatching = true
        //            self.videoView.fullScreenVideo(button: UIButton())
        //            self.videoView.contentInfo = content
        //            self.videoView.episode = episode
        //            self.videoView.playVideoWithFileName(url , ctntId: contentId, offline: true)
        //            self.videoView.setInfo(content: content, episode: episode, isLast: true)
        //            ////            }
        //            //        }
        //        }
        
        adView = {
            let view = UIView()
            view.backgroundColor = .clear
            view.layer.cornerRadius = 5
            return view
        }()
        //    let label1: UILabel = {
        //        let label = UILabel()
        //        label.text = "Age Ratings"
        //        label.textColor = .white
        //        label.textAlignment = .center
        //        label.layer.borderWidth = 0.5
        //        label.layer.borderColor = UIColor.white.cgColor
        //        label.layer.cornerRadius = 5
        //        label.font = UIFont.boldSystemFont(ofSize: 16)
        //        return label
        //    }()
        adView2 = {
            let view2 = UIView()
            view2.backgroundColor = .clear
            view2.layer.cornerRadius = 5
            return view2
        }()
        label1 = {
            let label = PaddedLabel()
            
            if content.age_group == "999"
            {
                label.text = " U "
            }
            else if content.age_group == "-1"
            {
                label.text = " Rated A "
            }
            else if content.age_group == "16"
            {
                label.text = " U/A 16+ "
            }
            else if content.age_group == "18"
            {
                label.text = " U/A 18+ "
            }
            else if content.age_group == "13"
            {
                label.text = " U/A 13+ "
            }
            else
            {
                label.text = ""
            }
            label.textColor = .white
            label.textAlignment = .center
            label.font = UIFont.boldSystemFont(ofSize: 16)
            label.textInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10) // Padding
            label.layer.borderColor = UIColor.white.cgColor
            label.layer.borderWidth = 2
            label.layer.cornerRadius = 8
            label.layer.masksToBounds = true
            return label
        }()
        label2 = {
            let label = UILabel()
            label.text = content.meta?.genre
            label.textColor = .white
            label.textAlignment = .center
            label.font = UIFont.boldSystemFont(ofSize: 16)
            return label
        }()
        label3 = {
            let label = UILabel()
            label.text = content.title
            label.textColor = .white
            label.textAlignment = .center
            label.font = UIFont.boldSystemFont(ofSize: 16)
            return label
        }()
        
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
//        self.addChild(playerController)
        
        
        //        self.videoView.playVideoWithFileName(url , ctntId: contentId, offline: true)
        //        self.videoView.setInfo(content: content, episode: episode, isLast: true)
     //   self.view.addSubview(playerController.view)
        playerController.view.frame = self.view.frame
        playerController.exitsFullScreenWhenPlaybackEnds = true
        playerController.contentOverlayView?.addSubview(adView)
        adView.translatesAutoresizingMaskIntoConstraints = false
        adView.heightAnchor.constraint(equalToConstant: 60).isActive = true
        //                       adView.bottomAnchor.constraint(equalTo: adView.superview!.bottomAnchor, constant: -20).isActive = true
        adView.topAnchor.constraint(equalTo: adView.superview!.topAnchor, constant: 65).isActive = true
        adView.leadingAnchor.constraint(equalTo: adView.superview!.leadingAnchor, constant: 30).isActive = true
        //adView.trailingAnchor.constraint(equalTo: adView.superview!.trailingAnchor, constant: -1200).isActive = true
        adView.widthAnchor.constraint(equalToConstant: 200).isActive = true
        
        
        playerController.contentOverlayView?.addSubview(adView2)
        adView2.translatesAutoresizingMaskIntoConstraints = false
        adView2.heightAnchor.constraint(equalToConstant: 60).isActive = true
        adView2.topAnchor.constraint(equalTo: adView2.superview!.topAnchor, constant: 100).isActive = true
        adView2.centerXAnchor.constraint(equalTo: adView2.superview!.centerXAnchor, constant: 20).isActive = true
//        adView2.centerYAnchor.constraint(equalTo: adView2.superview!.centerYAnchor, constant: -20).isActive = true
        adView2.widthAnchor.constraint(equalToConstant: 200).isActive = true

        adView2.addSubview(label3)
        label3.translatesAutoresizingMaskIntoConstraints = false

        
        
        adView.addSubview(label1)
        label1.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label1.topAnchor.constraint(equalTo: adView.topAnchor, constant: 8),
            label1.centerXAnchor.constraint(equalTo: adView.centerXAnchor),
            label1.leadingAnchor.constraint(greaterThanOrEqualTo: adView.leadingAnchor, constant: 8),
            label1.trailingAnchor.constraint(lessThanOrEqualTo: adView.trailingAnchor, constant: -8)
        ])
        
        // Add second label to adView and configure its constraints
        adView.addSubview(label2)
        label2.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label2.topAnchor.constraint(equalTo: label1.bottomAnchor, constant: 2),
            label2.centerXAnchor.constraint(equalTo: adView.centerXAnchor),
            label2.leadingAnchor.constraint(greaterThanOrEqualTo: adView.leadingAnchor, constant: 8),
            label2.trailingAnchor.constraint(lessThanOrEqualTo: adView.trailingAnchor, constant: -8),
            label2.bottomAnchor.constraint(equalTo: adView.bottomAnchor, constant: -8)
        ])
        
//        if let contentOverlayView = playerController.contentOverlayView {
//                   let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(handleTap))
//                   tapGestureRecognizer.numberOfTapsRequired = 1
//                   contentOverlayView.addGestureRecognizer(tapGestureRecognizer)
//               }
        timeControlStatusObserver = player?.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self] player, change in
                   self?.handleTimeControlStatusChange(status: player.timeControlStatus)
               }
//        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(handleTap))
//        playerController.contentOverlayView!.addGestureRecognizer(tapGestureRecognizer)

        
        
        
        player.play()
        AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.landscape, andRotateTo: UIInterfaceOrientation.landscapeRight)
        self.hideLabelAfter7Seconds()
        
        self.navigationController?.pushViewController(playerController, animated: true)
    }
    @objc func handleTap() {
           showLabel()
           hideLabelAfter7Seconds()
       }
    func hideLabelAfter7Seconds() {
           // Invalidate any existing timer
           hideLabelTimer?.invalidate()
           
           // Create a new timer
           hideLabelTimer = Timer.scheduledTimer(timeInterval: 7.0, target: self, selector: #selector(hideLabel), userInfo: nil, repeats: false)
       }
    @objc func hideLabel() {
           adView.isHidden = true
       }
       
       func showLabel() {
           adView.isHidden = false
       }
    func handleTimeControlStatusChange(status: AVPlayer.TimeControlStatus) {
          switch status {
          case .playing:
              print("AVPlayer is playing")
            handleTap()
              // Handle play event here
          case .paused:
              print("AVPlayer is paused")
              handleTap()              // Handle pause event here
          case .waitingToPlayAtSpecifiedRate:
              print("AVPlayer is waiting to play at specified rate")
              // Handle waiting event here if needed
          @unknown default:
              fatalError("Unknown AVPlayer.TimeControlStatus")
          }
      }
    
    func selectionChangedAt(_ indexPath : IndexPath, selected: Bool) {
        print("itemSelectedAt - \(indexPath), selected - \(selected)")
        
        if ( selected ){
            selectedIndicies.append(indexPath.row)
        }
        else {
            if let ind = selectedIndicies.firstIndex(of: indexPath.row) {
                selectedIndicies.remove(at: ind)
            }
        }
        
        print("selectedIndicies - \(selectedIndicies)")
        
        if (self.selectedIndicies.count == 0) {
            self.buttonDelete.isHidden = true
            self.viewSelectAll.isHidden = true
            tableView.allowsSelection = true
            self.buttonDelete.setTitle("Delete selected", for: .normal)
            self.setSelectButton(bSelected: false)
            
            
        }
        else {
            if downloads != nil {
                var count = 0
                switch selectedTab {
                case 0:
                    count = self.shows?.count ?? 0
                    
                case 1:
                    count = self.movies?.count ?? 0
                case 2:
                    count = self.comedy?.count ?? 0
                default:
                    count = 0
                }
                if selectedIndicies.count == count
                {
                    self.setSelectButton(bSelected: true)
                    
                }
                else {
                    self.setSelectButton(bSelected: false)
                    
                }
            }
            self.buttonDelete.isHidden = false
            self.viewSelectAll.isHidden = false
            tableView.allowsSelection = false
            self.buttonDelete.setTitle("Delete selected (\(selectedIndicies.count))", for: .normal)
        }
    }
}*/


/*
extension DownloadsViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        return (self.recommendedList != nil) ? self.recommendedList!.content.count : 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        
        return CGSize(width: collectionView.frame.size.width, height: 1)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let sizeTemp = ThumbLayoutHelper().getItemSize(layouts: [], containerView: collectionView)
        print("ViewAll sizeForItemAt -\(sizeTemp)")
        return sizeTemp
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell: CollectionCellHomeHorizontalRect = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRect", for: indexPath) as! CollectionCellHomeHorizontalRect
        cell.imageThumb.image = UIImage(named: "masti-placeholder2 (1)")
        let cont = self.recommendedList!.content[indexPath.row]
        if Network.reachability?.status == .unreachable{
            print("Hello")
        }else{
            //            if Globals.isSubscribe != true {
            if ( cont.access_type == "paid" ) {
                cell.imagePremium.isHidden = false
                cell.imagePremiumFree.isHidden = true
//                let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "")!
                if let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? ""){
//                    let data = try? Data(contentsOf: svg)
//                    let receivedimage: SVGKImage = SVGKImage(data: data)
                    cell.imagePremium.setImageWithURLAlamofire(svg, placeholderImageName: "")
                }
//                let data = try? Data(contentsOf: svg)
//                let receivedimage: SVGKImage = SVGKImage(data: data)
//                cell.imagePremium.image = receivedimage.uiImage
                
            }
            else {
                cell.imagePremium.isHidden = true
                cell.imagePremiumFree.isHidden = false
                cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
            }
            //            }else{
            //                cell.imagePremiumFree.isHidden = true
            //                cell.imagePremium.isHidden = true
            //            }
        }
        
        if cont.is_group == "0" {
            if let layout_thumbs = cont.layout_thumbs {
                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                    
                    if (layout == "circle") {
                        DispatchQueue.main.async {
                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                        }
                    }
                    cell.downloadShowImage(imagePath: imagePath)
                }
                else {
                    print("NO imagepath")
                }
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
                        print("NO imagepath")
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
                        print("NO imagepath")
                    }
                }
            }
        }
        
        //        if let layout_thumbs = cont.layout_thumbs {
        //            let (layout, _) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: [])
        //
        //            if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
        //
        //                if (layout == "circle") {
        //                    DispatchQueue.main.async {
        //                        cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
        //                    }
        //                }
        //                cell.downloadShowImage(imagePath: imagePath)
        //            }
        //        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        collectionView.deselectItem(at: indexPath, animated: true)
        
        if let cont = self.recommendedList?.content[indexPath.item] {
            print("contentSelected - \(cont)")
            if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                
                contentDetail.contentId = cont.id
                
                self.navigationController?.pushViewController(contentDetail, animated: true)
            }
        }
    }
    
    func viewAllClickedAt(_ index : Int) {
        
        print("viewAllClickedAt - \(index)")
    }
}

//extension Results {
//    func toArray() -> [Element] {
//        return compactMap {
//            $0
//        }
//    }
//}
*/
extension DownloadsViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        return (self.recommendedList != nil) ? self.recommendedList!.content.count : 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        
        return CGSize(width: collectionView.frame.size.width, height: 1)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let sizeTemp = ThumbLayoutHelper().getItemSize(layouts: [], containerView: collectionView)
        print("ViewAll sizeForItemAt -\(sizeTemp)")
        return sizeTemp
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell: CollectionCellHomeHorizontalRect = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRect", for: indexPath) as! CollectionCellHomeHorizontalRect
        cell.imageThumb.image = UIImage(named: "masti-placeholder1 (1)")
        let cont = self.recommendedList!.content[indexPath.row]
        
        
        if Network.reachability?.status == .unreachable{
            print("Hello")
        }else{
            //            if Globals.isSubscribe != true {
            if ( cont.access_type == "paid" ) {
//                cell.imagePremium.isHidden = false
//                cell.imagePremiumFree.isHidden = true
//                let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "")!
//                let data = try? Data(contentsOf: svg)
//                let receivedimage: SVGKImage = SVGKImage(data: data)
//                cell.imagePremium.setImageWithURLAlamofire(svg, placeholderImageName: "masti-placeholder1 (1)")
                
                
                
//                if let urlString = Globals.appConfig?.App.first?.crown_logo{
//
//                    cell.imagePremium.setImageWithURLKingfisher(urlString, placeholderImageName: "")
//                }
//                cell.imagePremium.isHidden = false
//                cell.imagePremiumFree.isHidden = true
//                cell.imageRent.isHidden = true
                
                
                
//                let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "")!
//                let data = try? Data(contentsOf: svg)
//                let receivedimage: SVGKImage = SVGKImage(data: data)
//                cell.imagePremium.image = receivedimage.uiImage
//                cell.imagePremium.isHidden = false
//                cell.imagePremiumFree.isHidden = true
//                cell.imageRent.isHidden = true
            }
            else {
                cell.imagePremium.isHidden = true
                cell.imagePremiumFree.isHidden = false
                cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
            }
            //            }else{
            //                cell.imagePremiumFree.isHidden = true
            //                cell.imagePremium.isHidden = true
            //            }
        }
        
        if cont.is_group == "0" {
            if let layout_thumbs = cont.layout_thumbs {
                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                    
                    if (layout == "circle") {
                        DispatchQueue.main.async {
                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                        }
                    }
                    cell.downloadShowImage(imagePath: imagePath)
                }
                else {
                    print("NO imagepath")
                }
            }
        }
        else {
//            if let groupInfo = cont.groupInfo {
//                if let layout_thumbs = cont.layout_thumbs{
//                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
//                        
//                        if (layout == "circle") {
//                            DispatchQueue.main.async {
//                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
//                            }
//                        }
//                        cell.downloadShowImage(imagePath: imagePath)
//                    }
//                    else {
//                        print("NO imagepath")
//                    }
//                }
//                else if let layout_thumbs = groupInfo.global_thumb {
//                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
//                        
//                        if (layout == "circle") {
//                            DispatchQueue.main.async {
//                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
//                            }
//                        }
//                        cell.downloadShowImage(imagePath: imagePath)
//                    }
//                    else {
//                        print("NO imagepath")
//                    }
//                }
//            }
            if let groupInfo = cont.groupInfo {
                if let layout_thumbs = groupInfo.global_thumb {
                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                        
                        if (layout == "circle") {
                            DispatchQueue.main.async {
                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                            }
                        }
                        cell.downloadShowImage(imagePath: imagePath)
                    }
                    else {
                        print("NO imagepath")
                    }
                }
            }
        }
        
       
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        collectionView.deselectItem(at: indexPath, animated: true)
        
        if let cont = self.recommendedList?.content[indexPath.item] {
            print("contentSelected - \(cont)")
            if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                
                contentDetail.contentId = cont.id
                
                self.navigationController?.pushViewController(contentDetail, animated: true)
            }
        }
    }
    
    func viewAllClickedAt(_ index : Int) {
        
        print("viewAllClickedAt - \(index)")
    }
}

//extension Results {
//    func toArray() -> [Element] {
//        return compactMap {
//            $0
//        }
//    }
//}


