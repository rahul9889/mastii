//
//  CollectionCellHomeCategory.swift
//  altb
//
//  Created by Raju Panwar on 02/10/22.
//

import Foundation
import UIKit
import SVGKit
class CollectionCellHomeCategory : UICollectionViewCell {
    
    @IBOutlet weak var collectionView : UICollectionView!
    @IBOutlet weak var viewBottomShadow : UIView!
    @IBOutlet weak var pager : UIPageControl!
    @IBOutlet weak var labelGenre : UILabel!
    
    var category: ModelHomeCategory?
    var showGenre = true;
    var itemSize = CGSize()
    var layout = "vertical_9x16"
    var slider = 1
    
    var data : ModelSearchData?
    var modelHomeCategory : ModelHomeCategory?
    var isLoading = false
    var OffSetCount = 10
    var MaxCount = 5
    var totalCount = 0
    
    var started = false
    
    var viewController : UIViewController?
    var categoryType = ""
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
            let nibBinge = UINib(nibName: "CollectionCellHomeHorizontalRectBinge", bundle: nil)
            collectionView.register(nibBinge, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRectBinge")
        let nib = UINib(nibName: "CollectionCellHomeHorizontalRect", bundle: nil)
        collectionView.register(nib, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRect")
        
        
        let c11 = UIColor.black.withAlphaComponent(0.1)
        let c12 = UIColor.black.withAlphaComponent(1.0)
        
        let l2 : Array<NSNumber> = [NSNumber(0.2)]
        DispatchQueue.main.async {
            self.configureGradientLayer(view: self.viewBottomShadow, colors: [c11.cgColor, c12.cgColor], locations: l2)
            
            if self.category?.cat_cntn.count ?? 0 > 0 {
                
                self.collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .top, animated: false)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            
            self.showGenere(index: 0)
        }
//        self.collectionView?.addObserver(self, forKeyPath: "contentSize", options: NSKeyValueObservingOptions.new, context: nil)
    }
    
    
    
    
    override func prepareForReuse() {
        viewBottomShadow.isHidden = true
        labelGenre.isHidden = true
        labelGenre.text = ""
        showGenre = true
        pager.currentPage = 0
        started = false
        slider = 1
    }
    
    func reload(){
        collectionView.reloadData()
    }
    
//    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
//        if let observedObject = object as? UICollectionView, observedObject == self.collectionView {
//            //print(("collectionViewDidLoad")
//            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
//                self.makeReadyToPlay(index: 0)
//            }
//            self.collectionView?.removeObserver(self, forKeyPath: "contentSize")
//        }
//    }
    
    func configureGradientLayer(view : UIView, colors: Array<CGColor>, locations :Array<NSNumber> ){
        
        view.backgroundColor = .clear
        let gradient = CAGradientLayer()
        gradient.colors = colors
        gradient.locations = locations
        //print(("bounds - \(view.bounds)")
        gradient.frame = view.bounds
        //print(("frame - \(gradient.frame)")
        view.layer.insertSublayer(gradient, at: 0)
    }
    
    @IBAction func pagerChanged(pager : UIPageControl) {
        
        //print(("pagerChanged - \(pager.currentPage)")
        let indexPath = IndexPath(item: pager.currentPage, section: 0)
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        
    }
    
    func showGenere(index : Int) {
        
        if ( showGenre) {
//            if let category = category {
//                
//                let cont = category.cat_cntn[index]
//                if let genre = cont.genre
//                {
//                    self.labelGenre.text = genre.map{$0.genre_name}.joined(separator: " | ")
//                }
//                else {
//                    self.labelGenre.text = ""
//                }
//                self.labelGenre.isHidden = false
//                self.viewBottomShadow.isHidden = false
//            }
        }
    }
    
    func hideGenre() {
        self.showGenre = false
        self.labelGenre.isHidden = true
        self.viewBottomShadow.isHidden = true
    }
    
    func setPageController() {
        
        DispatchQueue.main.async {
            
            if ( self.slider == 1 ) {
                self.pager.isHidden = false
                self.collectionView.isPagingEnabled = true
                self.pager.numberOfPages = self.category?.cat_cntn.count ?? 0
                self.pager.currentPage = 0
            }
            else {
                self.pager.isHidden = true
                self.collectionView.isPagingEnabled = false
                self.pager.numberOfPages = 0
            }
        }
    }
    func getVODData() {
        if Network.reachability?.status == .unreachable {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            UIApplication.topViewController()?.present(alert, animated: true, completion: nil)
//            return
        }
       // activityIndicator.startAnimating()
        DispatchQueue.global().async {
            HomeRequest().getVODData(reAuthorizeForExpiredToken: true, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)", content_id: self.category!.cat_id, isFromLanguage: false) { (response, error) in
            
            //print(("HOME getVODData - \( String(describing: response))")
            if let res = response as? ModelSearchData {

                if self.data == nil {
                    self.data = res
                }
                else {
                    self.data?.search_content.append(contentsOf: res.search_content)
                    
                }
                DispatchQueue.main.async {
                    self.collectionView.reloadData()
                  //  self.activityIndicator.stopAnimating()
                }
            }
        }
        }
    }
    
    func loadMoreHorizontalData() {
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            UIApplication.topViewController()?.present(alert, animated: true, completion: nil)
//            return
        }
        if !self.isLoading {
            self.isLoading = true
            let count = category?.cat_cntn.count ?? 0
            if count > 2{
                self.OffSetCount =  count
            }
            else {
                self.OffSetCount = 0
                self.totalCount = 0
            }
            self.getVODData()
        }
    }
}

extension CollectionCellHomeCategory : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
            
        if let category = category {
            if ( slider == 1 ) {
                return 0
            }
        }
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        
        if let category {
            if category.category_type.lowercased() == "binge_it_all" {
                return 2
            }
            if ( slider == 1 ) {
                return 0
            }
        }
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return category?.cat_cntn.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        print(category?.cat_name ?? "")
        if let categoryType = category?.category_type,
           categoryType.lowercased() == "binge_it_all" {
            let updatedItemSize = CGSize(width: (itemSize.width + 20), height: itemSize.height)
            return updatedItemSize
        }

        return itemSize
    }
    
    func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        //print(("didEndDisplaying - \(indexPath)")
//        if let cel = cell as? CollectionCellHomeHorizontalRect {
//            cel.cellRemoved()
////            activeCell = nil
//        }
//        if let timer = self.timer {
//            if timer.isValid {
//                timer.invalidate()
//                self.timer = nil
//            }
//        }
       
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        
        //print(("willDisplay - \(indexPath)")
//        if ( started == false ) {
//            started = true
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0) {
//                self.makeReadyToPlay(index: 0)
//            }
//        }
        
        if let categoryName = category?.category_type {
            
            if ( categoryType == "continue_watching" ) {
                DispatchQueue.main.async {
                    if let cont = self.category?.cat_cntn[indexPath.item] {
                        
                        if let playDuration = Float(cont.play_duration ?? ""), let c = cell as? CollectionCellHomeHorizontalRect {
                            
                            let durations = cont.duration?.split(separator: ":")
                            if durations?.count == 3 {
                                if let hours = Int(durations?[0] ?? "0"), let mins = Int(durations?[1] ?? ""), let secs = Int(durations?[2] ?? "")  {
                                    
                                    let seconds = hours * 60 * 60 + mins * 60 + secs
                                    c.playDuration.progress = Float(playDuration) / Float(seconds)
                                    c.playDuration.isHidden = false
                                }
                            }
                            
                        }
                    }
                }
            }
        }
        
        if (category?.cat_cntn.count ?? 0) - 1 == indexPath.row {
            self.loadMoreHorizontalData()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        if let categoryName = category?.category_type {
            
            if ( categoryName.lowercased() == "binge_it_all" ) {
                if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRectBinge", for: indexPath) as? CollectionCellHomeHorizontalRectBinge {
                    //print(("cell created CollectionCellHomeHorizontalRectBinge")
                    if let cont = category?.cat_cntn[indexPath.item] {
                        cell.viewController = self.viewController
                        cell.content = cont
//                        if let imageUrl = category?.bingeit_image[safe: indexPath.row] {
//                            cell.imageBinge.setImageWithURLAlamofire(imageUrl, placeholderImageName: "masti-placeholder1")
//                        } else {
//                            cell.imageBinge.image = UIImage(named: "masti-placeholder1")
//                        }
                        
                        if let imageUrl = category?.bingeit_image[safe: indexPath.row] {
                            cell.crownLogoRIght.isHidden = false
                                cell.imageBinge.kf.setImage(with: URL(string: imageUrl), placeholder: UIImage(named: "masti-placeholder1"), options: [.cacheOriginalImage]) { result in
                                    switch result {
                                    case .success(let value):
                                        print("Image successfully loaded for indexPath: \(indexPath), URL: \(imageUrl)")
                                        // Check if the cell is still the right one
                                        if collectionView.indexPathsForVisibleItems.contains(indexPath) {
                                            cell.imageBinge.image = value.image
                                            cell.crownLogoRIght.isHidden = false
                                        }
                                    case .failure(let error):
                                        print("Error loading image for indexPath: \(indexPath), URL: \(imageUrl), Error: \(error.localizedDescription)")
                                        cell.imageBinge.image = UIImage(named: "")
                                        cell.crownLogoRIght.isHidden = false
                                    }
                                }
                            } else {
                                cell.imageBinge.image = UIImage(named: "")
                                cell.crownLogoRIght.isHidden = false
                            }
            
                        
                    // cell.setBingeText(index: indexPath.item)
                        if Network.reachability?.status == .unreachable{
                            //print(("Hello")
                        }else{
//                            if Globals.isSubscribe != true {
                            if cont.access_type == "paid" {
                                if let svgURL = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "") {
                                    let session = URLSession.shared
                                    let task = session.dataTask(with: svgURL) { (data, response, error) in
                                        if let error = error {
                                            //print(("Error loading SVG: \(error)")
                                            return
                                        }
                                        if let data = data {
                                            DispatchQueue.main.async {
                                                if let receivedImage = SVGKImage(data: data) {
                                                    cell.imagePremium.image = receivedImage.uiImage
                                                    cell.imagePremium.isHidden = false
                                                    cell.imagePremiumFree.isHidden = true
                                                }
                                            }
                                        }
                                    }
                                    task.resume()
                                }
                            }
                                else{
                                    cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
                                    cell.imagePremium.isHidden = true
                                    cell.imagePremiumFree.isHidden = false
                                }
//                            }else{
//                                cell.imagePremium.isHidden = true
//                                cell.imagePremiumFree.isHidden = true
//                            }
                        }
                        
                        if cont.is_group != "1"{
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
                                    //print(("NO imagepath")
                                }
                                
                            }
                        }else{
                            DispatchQueue.main.async { [self] in
                            if let layout_thumbs = cont.groupInfo?.global_thumb {
                                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
                                    
                                    if (layout == "circle") {
                                        DispatchQueue.main.async {
                                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                        }
                                    }
                                    cell.downloadShowImage(imagePath: imagePath)
                                }
                                else {
                                    //print(("NO imagepath")
                                }
                            }
                            
                        }
                        }
                    }
                    return cell
                }
            }
        }
        if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRect", for: indexPath) as? CollectionCellHomeHorizontalRect {

            //print(("cell created CollectionCellHomeCategory")
            //print(("categoryType-------", category?.category_type)
            //print(("layout-------", self.layout)
            
            if categoryType.lowercased() == "genre"{
                cell.imageThumbRightConst.constant = 20
                cell.imageThumbBottomConst.constant = 20
                cell.labelMainGenreConst.constant = 20
            }else{
                cell.imageThumbRightConst.constant = 0
                cell.imageThumbBottomConst.constant = 0
                cell.labelMainGenreConst.constant = 0
            }
            
            if ( categoryType == "continue_watching" ) {
                cell.buttonClose.isHidden = false
                cell.playDuration.isHidden = false
                cell.imagePremium.isHidden = true
            }else{
                cell.buttonClose.isHidden = true
                cell.playDuration.isHidden = true
                cell.imagePremium.isHidden = false
            }
            DispatchQueue.main.async {
                //print((self.category?.category_type ?? "")
                //print((self.category?.cat_name ?? "")

                
                if let category = self.category, indexPath.item < category.cat_cntn.count {
                    let cont = category.cat_cntn[indexPath.item]
                
                    if cont.is_new_release == "1",
                       let name = cont.new_release_name,
                       let releaseDateString = cont.new_release_date {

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
//                if let cont = self.category?.cat_cntn[indexPath.item] {
                    cell.viewController = self.viewController
                    cell.content = cont
                    //            cell.labelGenre.text = cont.genre.map{$0.genre_name}.joined(separator: "•")
                    if (self.layout == "circle"){
//                        cell.imageThumb.image = UIImage(named: "square")
                        cell.imageThumb.image = UIImage(named: "masti-placeholder1 (1)")
                        
                    } else if (self.layout == "vertical_9x16") {
                        cell.imageThumb.image = UIImage(named: "masti-placeholder2 (1)")
                    }else {
                        cell.imageThumb.image = UIImage(named: "mast-placeholder (1)")
                    }
                    if Network.reachability?.status == .unreachable{
                        //print(("Hello")
                    }else{
//                        if Globals.isSubscribe != true {
                        if cont.is_ad != "1"{
                            if ( cont.access_type == "paid" ) {
                                if let urlString = Globals.appConfig?.App.first?.crown_logo, let svgURL = URL(string: urlString) {
                                    
                                                cell.imagePremium.setImageWithURLAlamofire(urlString, placeholderImageName: "")
                                                cell.imagePremiumFree.isHidden = true

                                                if self.category?.category_type.lowercased() == "feature_banner" {
                                                    cell.imagePremium.isHidden = true
                                                } else {
                                                    if self.layout == "circle" {
                                                        cell.imagePremium.isHidden = true
                                                    }
                                                    else{
                                                        cell.imagePremium.isHidden = false
                                                    }
                                                }

                                                if self.slider == 1 {
                                                    cell.premiumTop.constant = 10
                                                }
                                            }
                                        }
                              
                            else {
                                cell.imagePremium.isHidden = true
                                cell.imagePremiumFree.isHidden = false
                                cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
                                if (self.layout == "circle") {
                                    cell.imagePremiumFree.isHidden = true
                                    cell.imagePremium.isHidden = true

                                }else {
                                    cell.imagePremiumFree.isHidden = false
                                }
                            }
                        }else{
                            cell.imagePremium.isHidden = true
                            cell.imagePremiumFree.isHidden = true
                        }
//                        }
//                        else{
//                            cell.imagePremium.isHidden = true
//                            cell.imagePremiumFree.isHidden = true
//                        }
                    }
                    if ( self.categoryType == "continue_watching" ) {
                        cell.imagePremium.isHidden = true
                        if let layout_thumbs = cont.layout_thumbs {
                            if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: self.layout) {
                                
                                if (self.layout == "circle") {
                                    DispatchQueue.main.async {
                                        cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                    }
                                    cell.imagePremium.isHidden = true
                                    cell.imagePremiumFree.isHidden = true
                                }
                                cell.downloadShowImageForHome(imagePath: imagePath, cellLayout:  self.layout)
                            }
                            else {
                                //print(("NO imagepath")
                            }
                        }
                        cell.labelMainGenre.text = ""
                    }else {
                    if cont.is_group == "0" {
                        if let layout_thumbs = cont.layout_thumbs {
                            for layoutThumb in layout_thumbs {
                                if let layout = layoutThumb.layout {
                                    if layout == "circle" {
                                        // Handle "circle" layout
                                        if let imageSizes = layoutThumb.image_size, let imagePath = imageSizes.first?.url {
                                            DispatchQueue.main.async {
                                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                            }
                                            cell.imagePremium.isHidden = true
                                            cell.imagePremiumFree.isHidden = true

                                            cell.downloadShowImageForHome(imagePath: imagePath, cellLayout: layout)
                                        } else {
                                            //print(("NO imagepath for 'circle' layout")
                                        }
                                    } else if layout == "rectangle_16x9" {
                                        // Handle "rectangle_16x9" layout
                                        if let imageSizes = layoutThumb.image_size, let imagePath = imageSizes.first?.url {
                                            // Apply a different style or treatment for "rectangle_16x9"
                                            cell.downloadShowImageForHome(imagePath: imagePath, cellLayout: layout)
                                        } else {
                                            //print(("NO imagepath for 'rectangle_16x9' layout")
                                        }
                                    } else if layout == "vertical_9x16" {
                                        // Handle "rectangle_16x9" layout
                                        if let imageSizes = layoutThumb.image_size, let imagePath = imageSizes.first?.url {
                                            // Apply a different style or treatment for "rectangle_16x9"
                                            cell.downloadShowImageForHome(imagePath: imagePath, cellLayout: layout)
                                        } else {
                                            //print(("NO imagepath for 'rectangle_16x9' layout")
                                        }
                                    }
                                    else if layout == "square" {
                                       // Handle "square" layout
                                       if let imageSizes = layoutThumb.image_size, let imagePath = imageSizes.first?.url {
                                           // Apply a different style or treatment for "square"
                                           cell.downloadShowImageForHome(imagePath: imagePath, cellLayout: layout)
                                       } else {
                                           //print(("NO imagepath for 'square' layout")
                                       }
                                   }else {
                                        //print(("Unknown layout: \(layout)")
                                    }
                                }
                            }
                        }
                        if (cont.title != nil) && ( self.category?.category_type.lowercased() == "genre" ){
                            cell.labelMainGenre.text = cont.title
                        }
                        else {
                            cell.labelMainGenre.text = ""
                        }
                    }
                    else {
                        if let groupInfo = cont.groupInfo {
                            if ( self.category?.category_type.lowercased() == "feature_banner" ) {
                                if let layout_thumbs = groupInfo.global_thumb {
                                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: self.layout) {
                                        
                                        if (self.layout == "circle") {
                                            DispatchQueue.main.async {
                                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                            }
                                            cell.imagePremium.isHidden = true
                                            cell.imagePremiumFree.isHidden = true
                                        }
                                        cell.downloadShowImageForHome(imagePath: imagePath, cellLayout:  self.layout)
                                    }
                                    else {
                                        //print(("NO imagepath")
                                    }
                                }else{
                                    if let layout_thumbs = groupInfo.thumbs {
                                        if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: self.layout) {
                                            
                                            if (self.layout == "circle") {
                                                DispatchQueue.main.async {
                                                    cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                                }
                                                cell.imagePremium.isHidden = true
                                                cell.imagePremiumFree.isHidden = true
                                            }
                                            cell.downloadShowImageForHome(imagePath: imagePath, cellLayout:  self.layout)
                                        }
                                        else {
                                            //print(("NO imagepath")
                                        }
                                    }
                                }
                            }
                            else if ( self.category?.category_type.lowercased() == "genre" ) {
                                if let layout_thumbs = groupInfo.global_thumb {
                                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: self.layout) {
                                        
                                        if (self.layout == "circle") {
                                            DispatchQueue.main.async {
                                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                            }
                                            cell.imagePremium.isHidden = true
                                            cell.imagePremiumFree.isHidden = true
                                        }
                                        cell.downloadShowImageForHome(imagePath: imagePath, cellLayout:  self.layout)
                                    }
                                    else {
                                        //print(("NO imagepath")
                                    }
                                }else{
                                    if let layout_thumbs = groupInfo.thumbs {
                                        if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: self.layout) {
                                            
                                            if (self.layout == "circle") {
                                                DispatchQueue.main.async {
                                                    cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                                }
                                                cell.imagePremium.isHidden = true
                                            }
                                            cell.downloadShowImageForHome(imagePath: imagePath, cellLayout:  self.layout)
                                        }
                                        else {
                                            //print(("NO imagepath")
                                        }
                                    }
                                }
                            }
                            else {
                                
                                if let layout_thumbs = groupInfo.thumbs {
                                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: self.layout) {
                                        
                                        if (self.layout == "circle") {
                                            DispatchQueue.main.async {
                                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                            }
                                            cell.imagePremium.isHidden = true
                                            cell.imagePremiumFree.isHidden = true

                                        }
                                        cell.downloadShowImageForHome(imagePath: imagePath, cellLayout:  self.layout)
                                    }
                                    else {
                                        //print(("NO imagepath")
                                    }
                                }
                                else if let layout_thumbs = groupInfo.global_thumb {
                                    if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: self.layout) {
                                        
                                        if (self.layout == "circle") {
                                            DispatchQueue.main.async {
                                                cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                                            }
                                            cell.imagePremium.isHidden = true
                                            cell.imagePremiumFree.isHidden = true
                                        }
                                        cell.downloadShowImageForHome(imagePath: imagePath, cellLayout:  self.layout)
                                    }
                                    else {
                                        //print(("NO imagepath")
                                    }
                                }
                            }
                        }
                        cell.labelMainGenre.text = ""
                    }
                }
                
            }
        }
            return cell
        }
        //print(("cell created CollectionCellHomeCategory default")
        return UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        collectionView.deselectItem(at: indexPath, animated: true)
        if let controller = viewController as? HomeViewController {
            
            if indexPath.item >= category?.cat_cntn.count ?? 0 {
                return
            }
            if let cont = category?.cat_cntn[indexPath.item] {
                if category?.category_type.uppercased() == "GENRE" {
                     controller.genreSelected(contentId: cont.id, title: cont.title ?? "")
                 }
                 
                  else  if let published = cont.content_publish, let country = Globals.locationModel {
                         let userCountryCode = country.countryCode?.uppercased() ?? ""
                         let filtered = published.filter { item in
                             return (item.country_code.uppercased() == userCountryCode || item.country_code.uppercased() == "A" || (item.country_code.uppercased() == "ROW" && userCountryCode != "IN"))
                         }
                         if filtered.count > 0 || published.count == 0 {
                             if category?.category_type == "continue_watching" {
                                 controller.contentSelected(contentId: cont.id, cat_type: self.category?.category_type ?? "", cont: cont)
                             }else{
                                 controller.contentSelected(contentId: cont.id, cat_type: category?.category_type ?? "", cont: cont)
                             }
                         }
                         else {
                             Utils.showMessagePop(message: (Globals.appConfigPopups?.PopupList.first?.countryRestriction.description?.text)!, type: 1)
                         }
                     }
                 else{
                     controller.contentSelected(contentId: cont.id, cat_type: category?.category_type ?? "", cont: cont)
                 }
            }
            
            self.collectionView.visibleCells.forEach { cell in
                if let c = cell as? CollectionCellHomeHorizontalRectPlayer {
                    c.cellRemoved()
                }
            }
//            Globals.cellAutoPlaying = nil
//            Globals.indexPathAutoPlaying = nil
        }
        else if let controller = viewController as?  PremiumViewController
        {
            if let cont = category?.cat_cntn[indexPath.item] {
                if let published = cont.content_publish, let country = Globals.locationModel {
                    let userCountryCode = country.countryCode?.uppercased() ?? ""
                    let filtered = published.filter { item in
                        return (item.country_code.uppercased() == userCountryCode || item.country_code.uppercased() == "A" || (item.country_code.uppercased() == "ROW" && userCountryCode != "IN"))
                    }
                    if filtered.count > 0 || published.count == 0 {
                        controller.contentSelected(contentId: cont.id)
                    }
                    else {
                        Utils.showMessagePop(message: (Globals.appConfigPopups?.PopupList.first?.countryRestriction.description?.text) ?? "Sorry, this content is not available at your current location.", type: 1)
                    }
                }
            }
            
            self.collectionView.visibleCells.forEach { cell in
                if let c = cell as? CollectionCellHomeHorizontalRectPlayer {
                    c.cellRemoved()
                }
            }
//            Globals.cellAutoPlaying = nil
//        Globals.indexPathAutoPlaying = nil
        }
    }
    
    func getThumbnailPath(layoutThumbs : [ModelHomeContentLayoutThumbs]) -> String? {
        
        let filtered = layoutThumbs.filter { thumb in
            return thumb.layout == layout
        }
        if ( filtered.count > 0 ) {
            let layoutThumb = filtered.first!
            
            return layoutThumb.image_size?.first?.url
        }
        return nil
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let witdh = scrollView.frame.width - (scrollView.contentInset.left * 2)
        let index = scrollView.contentOffset.x / witdh
        let roundedIndex = round(index)
        self.pager.currentPage = Int(roundedIndex)
        if (showGenre) {
           //showGenere(index: pager.currentPage)
        }
    }
}
