//
//  WatchListViewController.swift
//  DemoIOS
//
//  Created by Rajeev Sharma on 27/09/22.
//


import UIKit
import SVGKit
import YouboraLib
import YouboraAVPlayerAdapter

class WatchListViewController: UIViewController, CustomSegmentedControlDelegate {

	@IBOutlet weak var topMenuBG: UIView!
	@IBOutlet weak var viewSelectAll : UIView!
	@IBOutlet weak var buttonSelectAll : UIButton!
	@IBOutlet weak var tableView : UITableView!
	@IBOutlet weak var buttonDelete : UIButton!
	@IBOutlet weak var indictaor : UIActivityIndicatorView!
	
	@IBOutlet weak var videoViewStack : UIStackView!
	@IBOutlet weak var recommendedView : UIView!
	
	@IBOutlet weak var collectionView : UICollectionView!
	
    @IBOutlet weak var lblSelectAll: UILabel!
    var isLoading = false
	var OffSetCount = 0
	var MaxCount = 10
    var selectedTab = 0
		
    var layout = "rectangle_16x9"
    var layout_vertical = "vertical_9x16"

    var isCommingFrom = ""
    var recommendedList : ModelRecommended?
    var categoryList : [ModelWatchListCategory]?
	var selectedCategoryIndex = 0
    var contentList : [ModelContentRecommended]?
    var continuecategoryList: ModelLeftMenuResultCatVod?

    var isfromProfile : Bool?
	var selectedIndicies : [Int] = []
    var movieSelectedIndicies : [Int] = []
    var comedySelectedIndicies : [Int] = []
    var ageGroup = ""
	override func viewDidLoad() {
		super.viewDidLoad()
        tableView.showsVerticalScrollIndicator = false
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Watchlist")
		self.topMenuBG.isHidden = true
		viewSelectAll.isHidden = true
		buttonDelete.isHidden = true
		self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
		self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
		self.navigationItem.titleView = Utils.navigationTitle(title: "Watchlist")
		buttonDelete.layer.cornerRadius = 7;
		
		let cell = UINib(nibName: "VideoTableCell", bundle: nil)
		tableView.register(cell, forCellReuseIdentifier: "VideoTableCell")
		
		let collectionCell = UINib(nibName: "VideoCollectionCell", bundle: nil)
		collectionView.register(collectionCell, forCellWithReuseIdentifier: "VideoCollectionCell")
        
        let nib = UINib(nibName: "CollectionCellHomeHorizontalRect", bundle: nil)
        collectionView.register(nib, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRect")
        
        Utils.appsFlyerLogging(name: "Watchlistpage", values: Utils.appsFlyerPageLogging(title: "watchlist"))
        
        self.refreshWatchList(nil)
        
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
        
        // Add left swipe gesture recognizer
        let leftSwipe = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeGesture))
        leftSwipe.direction = .left
        
        let rightSwipe = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeGesture))
        rightSwipe.direction = .right
        self.view.addGestureRecognizer(leftSwipe)
        self.view.addGestureRecognizer(rightSwipe)

        
        // Add right swipe gesture recognizer
 
        
        tableView.panGestureRecognizer.require(toFail: leftSwipe)
        tableView.panGestureRecognizer.require(toFail: rightSwipe)
        
        
        
        
        getWatchList()

	}
 
    
    
    @objc private func handleSwipeGesture(_ gesture: UISwipeGestureRecognizer) {
//        if gesture.direction == .left {
//            print("left swap start")
//            self.change(to: selectedCategoryIndex + 1)
//
//            // Handle left swipe
//            // Implement code to move cell content to the left
//        } else if gesture.direction == .right {
//            print("rioght swap start")
//            if selectedCategoryIndex > 0 {
//                self.change(to: selectedCategoryIndex - 1)
//            }
//
//            // Handle right swipe
//            // Implement code to move cell content to the right
//        }
    }

    @objc func networkReceived(_ notification: NSNotification) {
        
        DispatchQueue.main.async {
            self.refreshWatchList(nil)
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
    func getContentRecommended() {
        DispatchQueue.main.async {
            
            self.indictaor.startAnimating()
        }
        
		DispatchQueue.global().async {
            HomeRequest().getContentRecommended(userId: nil) { (response, error) in
                
                if let res = response as? ModelRecommended {
                    
                    self.recommendedList = res
                    print("Detail getContentRecommended - \( self.recommendedList?.content.count ?? 0)")
                    
                    DispatchQueue.main.async {
                        self.indictaor.stopAnimating()

                        self.collectionView.delegate = self
                        self.self.collectionView.dataSource = self
                        self.collectionView.reloadData()
                    }
                }
            }
		}
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "UpdateWatchListNotification"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(getWatchList), name: NSNotification.Name(rawValue: "UpdateWatchListNotification"), object: nil)
        //self.changeTab(to: selectedTab, category: self.categoryList, continueCategory: continuecategoryList)


    }
    
    @objc func refreshWatchList(_ notification: NSNotification?) {
        if Utils.checkUserVaildity() {
           self.getWatchList()
        }
        else {
            Globals.leftMenuSelectedIndex = IndexPath(row: 0, section: 0)
            (self.tabBarController as? CustomTabBarController)!.selectHome()
        }
    }
	
    @objc func getWatchList() {
		DispatchQueue.main.async {
			self.topMenuBG.isHidden = true
            if Network.reachability?.status == .unreachable
            {
//                let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//                alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//                self.present(alert, animated: true, completion: nil)
                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                //vc.modalPresentationStyle = .fullScreen
                vc.viewController = self
                self.present(vc, animated: true)
                return
            }
			self.indictaor.startAnimating()
		}
        if let userId = Globals.loggedInUser?.id {
            HomeRequest().getWatchlistData(reAuthorizeForExpiredToken: true, userId: "\(userId)", type : "watchlist") { response, message in

				DispatchQueue.main.async {
					self.indictaor.stopAnimating()
				}
                if let res = response as? ModelWatchList {
					
					if ( res.content.count < self.MaxCount) {
						self.isLoading = true
					}
                    self.contentList = res.content
                    self.categoryList = res.category

                    DispatchQueue.main.async {
                        
                        let topBg = self.topMenuBG.viewWithTag(101) as? CustomSegmentedControl
                        if topBg != nil
                        {
                            topBg!.removeFromSuperview()
                        }
						//self.topMenuBG.subviews.forEach{$0.removeFromSuperview()}
                        let codeSegmented = CustomSegmentedControl()
                        codeSegmented.backgroundColor = .clear
                        codeSegmented.delegate = self
                        codeSegmented.tag = 101
                        //self.topMenuBG.addSubview(codeSegmented)
                        codeSegmented.frame = CGRect(x: 0, y: 0, width: self.topMenuBG.frame.width, height: self.topMenuBG.frame.height - 2)
                        codeSegmented.setButtonTitles(buttonTitles: res.category.map{$0.title})
						//self.topMenuBG.isHidden = true
                        
                         
                        if let count = self.contentList?.count
                        {
                            self.indictaor.stopAnimating()

                            if ( count > 0 ){
                                self.videoViewStack.isHidden = false
                                self.recommendedView.isHidden = true
                                
                                UIView.performWithoutAnimation {
                                    self.tableView.reloadData()
                                    self.tableView.beginUpdates()
                                    self.tableView.endUpdates()
                                }
                            }
                            else {
                                self.getContentRecommended()

                                self.videoViewStack.isHidden = true
                                self.recommendedView.isHidden = false
                            }
                        }
                        else {
                            self.indictaor.stopAnimating()

                            self.getContentRecommended()
                            self.videoViewStack.isHidden = true
                            self.recommendedView.isHidden = false
                        }
                    }
                }
            }
        }
    }
	
	
	func loadMoreData() {
        if Network.reachability?.status == .unreachable
        {

            self.loadNetworkMessageViewController()
        }
		if !self.isLoading {
			self.isLoading = true
			if let content = self.contentList {
				
				self.OffSetCount = content.count
				
				if let cateory = self.categoryList?[selectedCategoryIndex]
				{
                    
					if let userId = Globals.loggedInUser?.id {
                        HomeRequest().getWatchlistViaCategoryId(userId: "\(userId)", categoryId: cateory.id, maxCount: "\(MaxCount)", offSet: "\(self.OffSetCount)", isFrom: isCommingFrom, completion: { response, message in
							
							if let res = response as? ModelWatchList {
								if ( res.content.count < self.MaxCount) {
									self.isLoading = true
								}
								self.contentList?.append(contentsOf: res.content)

								DispatchQueue.main.async {
                                    self.videoViewStack.isHidden = false
                                    self.recommendedView.isHidden = true
                                   
									self.indictaor.stopAnimating()
                                    UIView.performWithoutAnimation {
                                        self.tableView.reloadData()
                                        self.tableView.beginUpdates()
                                        self.tableView.endUpdates()
                                    }
								}
							}
						})
					}
					
				}
			}
		}
	}
    
    
	@IBAction func backButtonPressed(_ button : UIBarButtonItem) {
        if isfromProfile ?? false{
            self.navigationController?.popViewController(animated: true)
        }
        else{
            (self.tabBarController as? CustomTabBarController)!.selectHome()
        }
	}

	@IBAction func selectAllItems(_ button : UIButton) {

        
//        self.isSelected = !self.isSelected
//        if ( isSelected) {
//            self.buttonSelect.setImage(UIImage(named: "fill-tick"), for: .normal)
//        }
//        else {
//            self.buttonSelect.setImage(UIImage(named: "outline-gray"), for: .normal)
//        }
        
        if let count = self.contentList?.count
        {
            if selectedIndicies.count == count
            {
                self.buttonSelectAll.setImage(UIImage.init(named: "outline-gray"), for: .normal)
                selectedIndicies.removeAll()
                self.buttonDelete.isHidden = true
                self.viewSelectAll.isHidden = true
                tableView.allowsSelection = true
                self.buttonDelete.setTitle("Delete selected", for: .normal)
                
                UIView.performWithoutAnimation {
                    self.tableView.reloadData()
                    self.tableView.beginUpdates()
                    self.tableView.endUpdates()
                }
                
            }
            else {
                self.buttonSelectAll.setImage(UIImage.init(named: "fill-tick"), for: .normal)

                selectedIndicies.removeAll()
                for i in 0...(count - 1) {
                    selectedIndicies.append(i)
                }
                
                print("selectedIndicies - \(selectedIndicies)")
                self.buttonDelete.setTitle("Delete selected (\(selectedIndicies.count))", for: .normal)
                UIView.performWithoutAnimation {
                    self.tableView.reloadData()
                    self.tableView.beginUpdates()
                    self.tableView.endUpdates()
                }
            }
        }
	}
	
	@IBAction func deleteSelectedItems(_ button : UIButton) {
        if var down = self.contentList {
            //var lastIndex: Int? = nil
            if Network.reachability?.status == .unreachable
            {
//                let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//                alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//                self.present(alert, animated: true, completion: nil)
                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                //vc.modalPresentationStyle = .fullScreen
                vc.viewController = self
            self.present(vc, animated: true)
                return
            }
            if isCommingFrom != "continue_watching" {
                if self.selectedIndicies.count > 1{
                    var contentIds = [String]()
                    for index in selectedIndicies{
                        if let cont = self.contentList?[index]{
                            contentIds.append(cont.id)
                        }
                    }
//                    for index in selectedIndicies{
//                        self.contentList?.remove(at: index)
//                    }
                    let cIds = contentIds.joined(separator: ",")
                    if let userId = Globals.loggedInUser?.id {
                        self.removeFromWatchList(userId: "\(userId)", contentIds: cIds)
                    }
                }else if self.selectedIndicies.count == 1{
                    if let cont = self.contentList?[self.selectedIndicies[0]]{
                        let cIds = cont.id
                        if let userId = Globals.loggedInUser?.id {
                            self.removeFromWatchList(userId: "\(userId)", contentIds: cIds)
                        }
                    }
                }
            }
            
            if let firstIndex = self.selectedIndicies.first
            {
                if let cont = self.contentList?[firstIndex]
                {
                    
                    if let userId = Globals.loggedInUser?.id {
                       let contentIds = (self.selectedIndicies.count == self.contentList?.count) ? "-1" : cont.id
                      //  let contentIds = cont.id
                        if isCommingFrom == "continue_watching" {
                            HomeRequest().clearContinueWatchList(userId: "\(userId)", contentId: contentIds, cat_id: "" , completion: { response, message in
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "continueWatchingRefresh"), object: nil, userInfo:nil)
                                
                                if response == true {
                                    DispatchQueue.main.async {
                                        if contentIds == "-1"
                                        {
                                            down.removeAll()
                                        }
                                        else {
                                            down.remove(at: firstIndex)
                                        }
                                        self.contentList = down
                                        self.selectedIndicies.removeAll()
                                        self.buttonDelete.isHidden = true
                                        self.viewSelectAll.isHidden = true
                                        self.tableView.allowsSelection = true
                                        self.buttonDelete.setTitle("Delete selected", for: .normal)
                                        
                                        if contentIds == "-1"
                                        {
                                            self.getContentRecommended()
                                            
                                            self.videoViewStack.isHidden = true
                                            self.recommendedView.isHidden = false
                                        }
                                        else {
                                            self.videoViewStack.isHidden = false
                                            self.recommendedView.isHidden = true
                                        }
                                        UIView.performWithoutAnimation {
                                            self.tableView.reloadData()
                                            self.tableView.beginUpdates()
                                            self.tableView.endUpdates()
                                        }
                                    }
                                }
                            })
                            
                        }else{
                        }
                    }
                }
            }
            
//            for index in self.selectedIndicies.sorted(by: >) {
//                guard lastIndex != index else {
//                    continue
//                }
//
//                down.remove(at: index)
//                lastIndex = index
//            }
//            print("comedy - \(down)")

            print("selectedIndicies - \(selectedIndicies)")
            
            
            
        }
    }
    
    func removeFromWatchList(userId: String, contentIds: String){
        HomeRequest().clearWatchList(userId: userId, contentId: contentIds, completion: { response, message in
            if response == true {
                DispatchQueue.main.async {
//                    if contentIds == "-1"
//                    {
//                        down.removeAll()
//                    }
//                    else {
//                        down.remove(at: firstIndex)
//                    }
                    let cId = contentIds.components(separatedBy: ",")
                    for id in cId{
                        self.contentList?.removeAll(where: { $0.id == id })
                    }
                    self.selectedIndicies.removeAll()
                    self.buttonDelete.isHidden = true
                    self.viewSelectAll.isHidden = true
                    self.tableView.allowsSelection = true
                    self.buttonDelete.setTitle("Delete selected", for: .normal)
                    
                    if self.contentList?.count == 0
                    {
                        self.getContentRecommended()
                        
                        self.videoViewStack.isHidden = true
                        self.recommendedView.isHidden = false
                    }
                    else {
                        self.videoViewStack.isHidden = false
                        self.recommendedView.isHidden = true
                    }
                    UIView.performWithoutAnimation {
                        self.tableView.reloadData()
                        self.tableView.beginUpdates()
                        self.tableView.endUpdates()
                    }
                }
            }
        })
    }
    
    func changeTabIndex(to index: Int, category: [ModelWatchListCategory]?) {

        print("Next index is - \(index)")
        self.categoryList = category
        
        selectedCategoryIndex = index
        selectedIndicies.removeAll()
//        self.buttonDelete.isHidden = true
     //   self.viewSelectAll.isHidden = true
        //tableView.allowsSelection = true
      //  self.buttonDelete.setTitle("Delete selected", for: .normal)
        self.isLoading = false
        DispatchQueue.main.async {
            self.contentList?.removeAll()
            UIView.performWithoutAnimation {
                self.tableView.reloadData()
                self.tableView.beginUpdates()
                self.tableView.endUpdates()
            }
            self.indictaor.startAnimating()
        }
        
        if Network.reachability?.status == .unreachable
        {
            self.loadNetworkMessageViewController()
        }
        if let cateory = self.categoryList?[index]
        {
            
            Utils.appsFlyerLogging(name: "Watchlistpage", values: Utils.appsFlyerPageLogging(title: cateory.title))

            if let userId = Globals.loggedInUser?.id {
                
                HomeRequest().getWatchlistViaCategoryId(userId: "\(userId)", categoryId: cateory.id, maxCount: "\(MaxCount)", offSet: "0", isFrom: isCommingFrom, completion: { response, message in
                    
                    if let res = response as? ModelWatchList {
                        if ( res.content.count < self.MaxCount) {
                            self.isLoading = true
                        }
                        self.contentList = res.content

                        DispatchQueue.main.async {
                            self.indictaor.stopAnimating()

                            if let count = self.contentList?.count
                            {
                                if ( count > 0 ){
                                    self.videoViewStack.isHidden = false
                                    self.recommendedView.isHidden = true
                                    
                                    UIView.performWithoutAnimation {
                                        self.tableView.reloadData()
                                        self.tableView.beginUpdates()
                                        self.tableView.endUpdates()
                                    }
                                }
                                else {
                                    self.getContentRecommended()

                                    self.videoViewStack.isHidden = true
                                    self.recommendedView.isHidden = false
                                }
                            }
                            else {
                                self.getContentRecommended()
                                self.videoViewStack.isHidden = true
                                self.recommendedView.isHidden = false
                            }
                        }
                    }
                })
            }
            
        }
    }
}

extension WatchListViewController {

    func change(to index: Int) {
//        print("Next index is - \(index)")
//       // self.categoryList = category
//        
//        selectedCategoryIndex = index
//        selectedIndicies.removeAll()
//        self.buttonDelete.isHidden = true
//        self.viewSelectAll.isHidden = true
//        tableView.allowsSelection = true
//        self.buttonDelete.setTitle("Delete selected", for: .normal)
//        self.isLoading = false
//        DispatchQueue.main.async {
//            self.contentList?.removeAll()
//            UIView.performWithoutAnimation {
//                self.tableView.reloadData()
//                self.tableView.beginUpdates()
//                self.tableView.endUpdates()
//            }
//            self.indictaor.startAnimating()
//        }
//        
//        if Network.reachability?.status == .unreachable
//        {
////            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
////            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
////            self.present(alert, animated: true, completion: nil)
//            self.loadNetworkMessageViewController()
//        }
//        if let cateory = self.categoryList?[index]
//        {
//            
//            Utils.appsFlyerLogging(name: "Watchlistpage", values: Utils.appsFlyerPageLogging(title: cateory.title))
//
//            if let userId = Globals.loggedInUser?.id {
//                
//                HomeRequest().getWatchlistViaCategoryId(userId: "\(userId)", categoryId: cateory.id, maxCount: "\(MaxCount)", offSet: "0", isFrom: isCommingFrom, completion: { response, message in
//                    
//                    if let res = response as? ModelWatchList {
//                        if ( res.content.count < self.MaxCount) {
//                            self.isLoading = true
//                        }
//                        self.contentList = res.content
//
//                        DispatchQueue.main.async {
//                            self.indictaor.stopAnimating()
//
//                            if let count = self.contentList?.count
//                            {
//                                if ( count > 0 ){
//                                    self.videoViewStack.isHidden = false
//                                    self.recommendedView.isHidden = true
//                                    
//                                    UIView.performWithoutAnimation {
//                                        self.tableView.reloadData()
//                                        self.tableView.beginUpdates()
//                                        self.tableView.endUpdates()
//                                    }
//                                }
//                                else {
//                                    self.getContentRecommended()
//
//                                    self.videoViewStack.isHidden = true
//                                    self.recommendedView.isHidden = false
//                                }
//                            }
//                            else {
//                                self.getContentRecommended()
//                                self.videoViewStack.isHidden = true
//                                self.recommendedView.isHidden = false
//                            }
//                        }
//                    }
//                })
//            }
//            
//        }
//
   }
    
    func changeTab(to index: Int, category: [ModelWatchListCategory]?, continueCategory: ModelLeftMenuResultCatVod?) {

        print("Next index is - \(index)")
        self.categoryList = category
        
		selectedCategoryIndex = index
        selectedIndicies.removeAll()
//        self.buttonDelete.isHidden = true
     //   self.viewSelectAll.isHidden = true
        //tableView.allowsSelection = true
      //  self.buttonDelete.setTitle("Delete selected", for: .normal)
		self.isLoading = false
		DispatchQueue.main.async {
			self.contentList?.removeAll()
            UIView.performWithoutAnimation {
                self.tableView.reloadData()
                self.tableView.beginUpdates()
                self.tableView.endUpdates()
            }
		}
        
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
           // vc.modalPresentationStyle = .fullScreen
            vc.viewController = self
          self.present(vc, animated: true)
            return
        }
        if isCommingFrom == "continue_watching" {
            if let cateory =  continueCategory {
                
            }else{
                return
            }
        }else{
            if let cateory =  self.categoryList?[index] {
                
            }else{
                return
            }
        }
        
//        if let cateory =  self.categoryList?[index]
//        {
            var catID = ""
            var cateory: AnyObject?
            if isCommingFrom == "continue_watching" {
                cateory = continueCategory
                Utils.appsFlyerLogging(name: "Watchlistpage", values: Utils.appsFlyerPageLogging(title: (cateory as? ModelLeftMenuResultCatVod)?.name ?? ""))
                catID = (cateory as? ModelLeftMenuResultCatVod)?.id ?? ""
            }else{
                cateory = self.categoryList?[index]
                Utils.appsFlyerLogging(name: "Watchlistpage", values: Utils.appsFlyerPageLogging(title: (cateory as?  ModelWatchListCategory)?.title ?? ""))
                catID = (cateory as? ModelWatchListCategory)?.id ?? ""

            }
            
     
        print(Globals.loggedInUser?.id)
            if let userId = Globals.loggedInUser?.id {
                print("isCommingFrom",isCommingFrom)
                DispatchQueue.main.async {
                    self.indictaor.startAnimating()
                }
                HomeRequest().getWatchlistViaCategoryId(userId: "\(userId)", categoryId:catID, maxCount: "\(MaxCount)", offSet: "0", isFrom: isCommingFrom, completion: { response, message in
                    
                    if let res = response as? ModelWatchList {
						if ( res.content.count < self.MaxCount) {
							self.isLoading = true
						}
                        self.contentList = res.content

                        DispatchQueue.main.async {
                            self.indictaor.stopAnimating()

                            if let count = self.contentList?.count
                            {
                                if ( count > 0 ){
                                    self.videoViewStack.isHidden = false
                                    self.recommendedView.isHidden = true
                                    
                                    UIView.performWithoutAnimation {
                                        self.tableView.reloadData()
                                        self.tableView.beginUpdates()
                                        self.tableView.endUpdates()
                                    }
                                }
                                else {
                                    self.getContentRecommended()

                                    self.videoViewStack.isHidden = true
                                    self.recommendedView.isHidden = false
                                }
                            }
                            else {
                                self.getContentRecommended()
                                self.videoViewStack.isHidden = true
                                self.recommendedView.isHidden = false
                            }
                        }
                    }
                })
            }
            
       // }
    }
}


extension WatchListViewController : UITableViewDelegate, UITableViewDataSource {
	
	func numberOfSections(in tableView: UITableView) -> Int {
		return 1
	}
	
	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.contentList?.count ?? 0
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
		if let list = self.contentList {
			
			if indexPath.row == list.count - 1 && self.isLoading == false {
				self.loadMoreData()
			}
		}
    }

	
	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
        if let cell = tableView.dequeueReusableCell(withIdentifier: "VideoTableCell", for: indexPath) as? VideoTableCell {
            tableView.separatorStyle = .none
            cell.viewController = self
            if isCommingFrom != "continue_watching"{
                cell.progressBar.isHidden = true
            }else{
                cell.progressBar.isHidden = false
            }
            if let contentList = self.contentList, indexPath.row < contentList.count {
                let cont = contentList[indexPath.row]
                print(cont.is_group)
                if Network.reachability?.status == .unreachable{
                    print("hello")
                }else{
//                    if Globals.isSubscribe != true {
                        if ( cont.access_type == "paid" ) {
                            
                            if  let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "") {
                                //let data = try? Data(contentsOf: svg)
                                //let receivedimage: SVGKImage = SVGKImage(data: data)
                                cell.imagePremium.setImageWithURLAlamofire(svg, placeholderImageName: "")
                                cell.imagePremium.isHidden = false
                                cell.imagePremiumFree.isHidden = true
                            }
                            
                            
//                            let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "")!
//                            let data = try? Data(contentsOf: svg)
//                            let receivedimage: SVGKImage = SVGKImage(data: data)
//                            cell.imagePremium.image = receivedimage.uiImage
//                            cell.imagePremium.isHidden = false
//                            cell.imagePremiumFree.isHidden = true
                        }
                        else{
                            cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
                            cell.imagePremium.isHidden = true
                            cell.imagePremiumFree.isHidden = false
                        }
//                    }else{
//                        cell.imagePremium.isHidden = true
//                        cell.imagePremiumFree.isHidden = true
//                    }
                }
                cell.viewFreeEp.isHidden = true
                if cont.agegroup_description == ""{
                    if cont.age_group == "999"
                    {
                        ageGroup = " U "
                    }
                    else if cont.age_group == "-1"
                    {
                        ageGroup = " Rated A "
                    }
                    else if cont.age_group == "16"
                    {
                        ageGroup = " U/A 16+ "
                    }
                    else if cont.age_group == "18"
                    {
                        ageGroup = " U/A 18+ "
                    }
                    else if cont.age_group == "13"
                    {
                        ageGroup = " U/A 13+ "
                    }
                    else
                    {
                        ageGroup = ""
                    }
                }else{
                    ageGroup = cont.agegroup_description!
                }
                
                if isCommingFrom != "continue_watching"{
                    if cont.is_group == "1" {
                        cell.labelTitle.text = cont.series_title
                        cell.labelDetail.text = cont.series_des
                        cell.labelLabel.text = ageGroup
                    }else{
                        cell.labelTitle.text = cont.title
                        cell.labelDetail.text = cont.des
                        cell.labelLabel.text = ageGroup
                    }
                }else{
                    if cont.is_group == "1" {
                        cell.labelTitle.text = cont.title
                        cell.labelDetail.text = cont.des
                        cell.labelLabel.text = ageGroup
                    }else{
                        cell.labelTitle.text = cont.title
                        cell.labelDetail.text = cont.des
                        cell.labelLabel.text = ageGroup
                    }
                }
                
                if let playDuration = Float(cont.play_duration ?? ""){
                    let durations = cont.duration.split(separator: ":")
                    if durations.count == 3 {
                        if let hours = Int(durations[0]), let mins = Int(durations[1]), let secs = Int(durations[2])  {
                            let seconds = hours * 60 * 60 + mins * 60 + secs
                            cell.progressBar.progress = Float(playDuration) / Float(seconds)
                            
                        }
                    }
                }
                
                if let genre = cont.genre {
                    cell.labelCategory.text = genre.map{$0.genre_name}.joined(separator: ", ")
                }
                else {
                    cell.labelCategory.text = ""
                    
                }
               // cell.labelDuration.text = cont.duration
                
                cell.labelDuration.text = formatDuration(cont.duration)
                
                
                print("cont.is_group",cont.is_group)
                
                if isCommingFrom == "continue_watching"{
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
                    
                }else{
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
                            // temp comment below code.
                            
//                            if groupInfo.thumbs?.count ?? 0 > 0 {
//                                let layout_thumbs = groupInfo.thumbs ?? []
//                                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout) {
//
//                                    if (layout == "circle") {
//                                        DispatchQueue.main.async {
//                                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
//                                        }
//                                    }
//                                    cell.downloadShowImage(imagePath: imagePath)
//                                }
//                                else {
//                                    print("NO imagepath")
//                                }
//                            }
//                            else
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
	
	func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		print("didSelectRowAt - \(indexPath.row)")
        tableView.deselectRow(at: indexPath, animated: true)
        
        if let item = self.contentList?[indexPath.row]{
            if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                contentDetail.isFromWatchList = true
                //let detail = ModelContent(content: item)
                
                // contentDetail.contentDetail = detail
                //                if item
                if isCommingFrom == "continue_watching" {
                    contentDetail.cat_type = "continue_watching"
                    contentDetail.isFrom = "continue_watching"
                    contentDetail.isfromViewAll = true
                }
                contentDetail.contentId = item.id
                self.navigationController?.pushViewController(contentDetail, animated: true)
            }
        }
        
	}
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 92.0
    }
	
	func selectionChangedAt(_ indexPath : IndexPath, selected: Bool) {
		print("itemSelectedAt - \(indexPath), selected - \(selected)")
		
		//selectedIndicies.removeAll()
        if (selected){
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
            self.buttonSelectAll.setImage(UIImage.init(named: "d_unselect"), for: .normal)

        }
        else {
            if let count = self.contentList?.count
            {
                if selectedIndicies.count == count
                {
                    self.buttonSelectAll.setImage(UIImage.init(named: "fill-tick"), for: .normal)
                    lblSelectAll.text = "Unselect All"

                }
                else {
                    self.buttonSelectAll.setImage(UIImage.init(named: "outline-gray"), for: .normal)
                    lblSelectAll.text = "Select All"

                }
            }

            self.buttonDelete.isHidden = false
            self.viewSelectAll.isHidden = false
            tableView.allowsSelection = false
            self.buttonDelete.setTitle("Delete selected (\(selectedIndicies.count))", for: .normal)
            
            if let firstIndex = self.selectedIndicies.first
            {
                if let cont = self.contentList?[firstIndex]
                {
                    NotificationCenter.default.addObserver(self, selector: #selector(deleteSelectedItems(_:)), name: NSNotification.Name(rawValue: "DeleteContentNotification"), object: nil)

                   // Utils.showMessagePop(message: "Are you sure want to delete \(cont.title)", type: 4)
                }
            }
        }
		//tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
	}
}

extension WatchListViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    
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
                   
                    
                    
                    
                    
                    
                    if  let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "") {
                        //let data = try? Data(contentsOf: svg)
                        //let receivedimage: SVGKImage = SVGKImage(data: data)
                        cell.imagePremium.setImageWithURLAlamofire(svg, placeholderImageName: "")
                    }
                    
                    
                    
                    
//                    let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "")!
//                    let data = try? Data(contentsOf: svg)
//                    let receivedimage: SVGKImage = SVGKImage(data: data)
//                    cell.imagePremium.image = receivedimage.uiImage
                }
                else {
                    cell.imagePremium.isHidden = true
                    cell.imagePremiumFree.isHidden = false
                    cell.imagePremiumFree.setImageWithURLAlamofire(Globals.appConfig?.App.first?.free_logo ?? "", placeholderImageName: "masti-placeholder1 (1)")
                }
//            }else{
//                cell.imagePremium.isHidden = true
//                cell.imagePremiumFree.isHidden = true
//            }
        }
        if cont.is_group != "1"{
            if let layout_thumbs = cont.layout_thumbs {
                
                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout_vertical) {
                    
                    if (layout == "circle") {
                        DispatchQueue.main.async {
                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                        }
                    }
                    cell.imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
                }
            }
        }else{
            if let layout_thumbs = cont.groupInfo?.global_thumb {
                
                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: layout_thumbs, layout: layout_vertical) {
                    
                    if (layout == "circle") {
                        DispatchQueue.main.async {
                            cell.imageThumb.layer.cornerRadius = cell.imageThumb.frame.size.height / 2.0
                        }
                    }
                    cell.imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "masti-placeholder1 (1)")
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
