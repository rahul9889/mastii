//
//  ViewAllViewController.swift
//  altb
//
//  Created by Raju Panwar on 10/10/22.
//

import Foundation
import UIKit
import SVGKit

class ViewAllViewController : UIViewController, CustomSegmentedControlDelegate {
    
    @IBOutlet weak var collectionView : UICollectionView!
    @IBOutlet weak var activityIndicator : UIActivityIndicatorView!
    
    var category : ModelHomeCategory?
    var data : ModelSearchData?
    var layout = "vertical_9x16"
    
    var OffSetCount = 0
    var prevCount = 0
    var MaxCount = 15
    var isLoading = false
    
    var genreId : String?
    var genreName : String?

    var selectedTab = 0
    var recommendedList : ModelRecommended?
    var categoryList : [ModelWatchListCategory]?
    var selectedCategoryIndex = 0
    var contentList : [ModelContentRecommended]?
    var config: GenreConfigurations? // Declare config as a global variable
//    var status: String?
//    let animations = AnimationType.allCases

    @IBOutlet weak var viewMenuMain: UIView!
    @IBOutlet weak var heightMenuView: NSLayoutConstraint!
    var isFromLanguage : Bool = false
    var homeLanguageData : ModalHomeLanguageData?
    var viewController: UIViewController?
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let language = category {
            if language.category_type == "language" {
                self.isFromLanguage = true
            }else{
                self.isFromLanguage = false
            }
        }

        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "Originals")
        if let cat = category {
            
            self.navigationItem.titleView = Utils.navigationTitle(title: cat.cat_name)
        }
        else if genreId?.count ?? 0 > 0 {
            self.navigationItem.titleView = Utils.navigationTitle(title: genreName ?? "")
        }
        
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 15, bottom: 0, right: 15)
        let nib = UINib(nibName: "CollectionCellHomeHorizontalRect", bundle: nil)
        collectionView.register(nib, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRect")
        

        self.getGenreData(catID: genreId ?? "")
        
        
        
        let codeSegmented = CustomSegmentedControl()
        codeSegmented.backgroundColor = .clear
        codeSegmented.delegate = self
        viewMenuMain.addSubview(codeSegmented)
        DispatchQueue.main.async {
            if self.genreId?.count ?? 0 > 0 {
                DispatchQueue.main.async {
                    codeSegmented.frame = CGRect(x: 0, y: 0, width: self.viewMenuMain.frame.width, height: self.viewMenuMain.frame.height - 2)
                    if let url = URL(string: ServerEndPoints.APP_GET_GENRE_DATA) {
                        do {
                            let data = try Data(contentsOf: url)
                            do {
                                self.config = try JSONDecoder().decode(GenreConfigurations.self, from: data)
                                print("Genre JSONDecoder - \(self.config)")

                                // Extract titles from config and set button titles
                                DispatchQueue.main.async {
                                    if let buttonTitles = self.config?.result.category.map({ $0.title }) {
                                        codeSegmented.setButtonTitles(buttonTitles: buttonTitles)

                                        // Call getGenreData with the first category's ID as an example
                                        if let firstCategoryID = self.config?.result.category.first?.id {
                                            self.getGenreData(catID: firstCategoryID)
                                        }
                                    }
                                }

                            } catch {
                                print("Genre JSONDecoder error - \(error)")
                            }
                        } catch {
                            print("Error in getAppConfigs - \(error)")
                        }
                    }

                }

//                self.getGenreData()
            }
            else {
                    self.getVODData()
                self.heightMenuView.constant = 0.0
            }
        }
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "view_all")
    }
    
    func change(to index: Int) {
        guard let config = config else {
            return // Ensure config is not nil
        }
        
        if index >= 0 && index < config.result.category.count {
            let selectedCategory = config.result.category[index]
            print("Selected category title: \(selectedCategory.title)")
            print("Selected category id: \(selectedCategory.id)")
            // Now you can perform actions based on the selected category
            self.getGenreData(catID: selectedCategory.id)
        }
    }


    func getGenreData(catID: String) {
        if Network.reachability?.status == .unreachable {
            self.loadNetworkMessageViewController()
        }
        activityIndicator.startAnimating()
//        ProgressHUD.animate(status, .activityIndicator)
        DispatchQueue.global().async {
            HomeRequest().getGenreData(reAuthorizeForExpiredToken: true, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)", genre_id: self.genreId ?? "0", catID: catID) { (response, error) in
                print("genre Data - \( response)")
                if let res = response as? ModelSearchData {
                    self.data = res
                    DispatchQueue.main.async {
                        self.collectionView.reloadData()
                    }
                }
                else {
                    self.data = nil // Set data to nil or handle the error appropriately
                    DispatchQueue.main.async {
                        self.collectionView.reloadData()
                    }
                }
                DispatchQueue.main.async {
                    self.activityIndicator.stopAnimating()
//                    ProgressHUD.dismiss()

                }
            }
        }
    }

    func getVODData() {
        
        if Network.reachability?.status == .unreachable {
            self.loadNetworkMessageViewController()
        }
        activityIndicator.startAnimating()
//        ProgressHUD.animate(status, .activityIndicator)

        DispatchQueue.global().async {
    
            HomeRequest().getVODData(reAuthorizeForExpiredToken: true, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)", content_id: self.category!.cat_id, isFromLanguage: self.isFromLanguage) { (response, error) in
                print("HOME getVODData - \( String(describing: response))")
                if let res = response as? ModelSearchData {
                    
                    if self.data == nil {
                        self.data = res
                    }else {
                        self.data?.search_content.append(contentsOf: res.search_content)
                        self.data?.offset = res.offset
                    }
                    DispatchQueue.main.async {
                        self.collectionView.reloadData()
                    }
                }
                DispatchQueue.main.async {
                    self.activityIndicator.stopAnimating()
//                    ProgressHUD.dismiss()

                }
           }
        }
        
    }

    func loadMoreData() {
        if Network.reachability?.status == .unreachable{
            self.loadNetworkMessageViewController()
        }
        if !self.isLoading {
//            self.isLoading = true
            let count = data?.search_content.count ?? 0
            if data?.totalCount ?? 0 > count {
                self.OffSetCount = data?.offset ?? 0
                self.getVODData()
            }
        }
        
    }


}

extension ViewAllViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {


    func numberOfSections(in collectionView: UICollectionView) -> Int {
        
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        print(data?.search_content)
        return (data != nil) ? data!.search_content.count : 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        
        return CGSize(width: collectionView.frame.size.width, height: 1)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        if let data = self.data{
            Constants.isFromViewAll = true
            if let layouts = data.search_content[indexPath.item].multiple_layout {
                
                let sizeTemp = ThumbLayoutHelper().getItemSizeForCategory(multipleLayout: layouts, containerWidth: collectionView.frame.size.width - 30)
                print("ViewAll sizeForItemAt -\(sizeTemp)")
                return sizeTemp
            }
            else {
                var width = ((Int(collectionView.frame.size.width) - 30 - (itemsPerRow-1)*10) / itemsPerRow)
                let sizeTemp = CGSize(width: width, height:  width * 16 / 9)
                
                
                return sizeTemp

            }
        }
        return CGSize()
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

		let cell: CollectionCellHomeHorizontalRect = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRect", for: indexPath) as! CollectionCellHomeHorizontalRect
		
		let cont = self.data?.search_content[indexPath.row]
        if Network.reachability?.status == .unreachable{
            print("Hello")
        }else{
//            if Globals.isSubscribe != true {
                if ( cont!.access_type == "paid" ) {
                    if cont?.is_ad != "1"{
                        cell.imagePremium.isHidden = false
                        cell.imagePremiumFree.isHidden = true
                        
                        if let svg =  URL(string: Globals.appConfig?.App.first?.crown_logo ?? ""){
                            
                            //let data = try? Data(contentsOf: svg)
                          //  let receivedimage: SVGKImage = SVGKImage(data: data)
                            cell.imagePremium.setImageWithURLAlamofire(svg, placeholderImageName: "")

                            
                        }
                    }else{
                        cell.imagePremium.isHidden = true
                        cell.imagePremiumFree.isHidden = true
                    }
                    
                }
                else {
                    if cont?.is_ad != "1"{
                        cell.imagePremium.isHidden = true
                        cell.imagePremiumFree.isHidden = false
                        cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
                    }else{
                        cell.imagePremium.isHidden = true
                        cell.imagePremiumFree.isHidden = true
                    }
                }
//            }else{
//                cell.imagePremium.isHidden = true
//                cell.imagePremiumFree.isHidden = true
//            }
        }
        var (layout, _) = ("vertical_9x16", 1)
        for multi in cont?.multiple_layout ?? []{
            print(multi.layout)
            if (multi.layout == "rectangle_16x9"){
                cell.imageThumb.image = UIImage(named: "mast-placeholder (1)")
            }else if (multi.layout == "vertical_9x16"){
                cell.imageThumb.image = UIImage(named: "masti-placeholder2 (1)")
            }else{
//                cell.imageThumb.image = UIImage(named: "square")
                cell.imageThumb.image = UIImage(named: "masti-placeholder1 (1)")
            }
        }
        
        if let multiple_layout = cont?.multiple_layout {
            
             (layout, _) = ThumbLayoutHelper().getiOSLayoutFromMultipleLayout(multipleLayout: multiple_layout)
        }
        print("layout",layout)
        if cont!.is_group == "0" {
            print("layout",layout)
            if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: cont?.layout_thumbs ?? [], layout: layout) {
            
                if (layout == "circle") {
                    DispatchQueue.main.async {
                        cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                        cell.imagePremium.isHidden = true
                        cell.imagePremiumFree.isHidden = true
                    }
                }
                cell.downloadShowImage(imagePath: imagePath)
            }
            else {
                print("NO imagepath")
            }
        }
        else {
            if let groupInfo = cont!.groupInfo {
                if let groupInfo = cont?.groupInfo, let layout_thumbs = groupInfo.thumbs, !layout_thumbs.isEmpty {
                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                        if layout == "circle" {
                            DispatchQueue.main.async {
                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                            }
                        }
                        cell.downloadShowImage(imagePath: imagePath)
                    } else {
                        print("NO imagepath")
                    }
                }
                else if let layout_thumbs = groupInfo.global_thumb {
                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                        
                        if (layout == "circle") {
                            DispatchQueue.main.async {
                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                cell.imagePremium.isHidden = true
                                cell.imagePremiumFree.isHidden = true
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
        if let cont = self.data?.search_content[indexPath.item] {
        print("contentSelected - \(cont)")
            if cont.is_ad != "1"{
                if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                    contentDetail.isfromViewAll = true
                    contentDetail.viewController = self
                    contentDetail.contentId = cont.id ?? ""
                    
                    self.navigationController?.pushViewController(contentDetail, animated: true)
                }
            }else{
                self.switchToUrl(url: cont.ad_url ?? "")
            }
        }
    }
    
    func switchToUrl(url: String){
        guard let ad_Url = URL(string:url) else {
                return
        }
        UIApplication.shared.open(ad_Url, options: [:], completionHandler: nil)
    }
    
    func viewAllClickedAt(_ index : Int) {
        
        print("viewAllClickedAt - \(index)")
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if self.category != nil {
            print("test index path", indexPath.section)
            if indexPath.section == 6 {
                print("tr")
            }
            print(indexPath.row)
            if indexPath.row == (data?.search_content.count ?? 0) - 1 && self.isLoading == false {
                print(data?.offset)
                self.loadMoreData()
            }
        }
    }
}
