//
//  SearchViewController.swift
//  DemoIOS
//
//  Created by Rajeev Sharma on 27/09/22.
//

import UIKit
import SVGKit
import YouboraLib
import YouboraAVPlayerAdapter
import FirebaseAnalytics

class SearchViewController: UIViewController, VoiceOverlayDelegate, UIPopoverPresentationControllerDelegate {
    
    @IBOutlet weak var micBtnWidth: NSLayoutConstraint!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var searchBarView: UISearchBar!
    @IBOutlet weak var btnPopularSearch: UIButton!
    @IBOutlet weak var btnRecentSearch: UIButton!
    @IBOutlet weak var activityIndicator : UIActivityIndicatorView!
    @IBOutlet weak var noContentLabel: UILabel!
    //@IBOutlet weak var barButtonFilter: UIBarButtonItem!

    @IBOutlet weak var ipadMicOptionViewWidth: NSLayoutConstraint!

    var searchContent = [ModelSearchContent]()
    var searchArray = [ModelSearchContent]()
    var cacheSearchContent = [ModelSearchContent]()

    var layout = "vertical_9x16"

    let voiceOverlayController = VoiceOverlayController()

    var isLoading = false
    var OffSetCount = 0
    var MaxCount = 12
    
    var timer = Timer()
    var selectedFilter : (String, String, String, String)?
    var cameFromDetailsView = false
    var categorizedContent: [String: [ModelSearchContent]] = [:]
    
    var arrayofKey:[String] = []
    
//    var status: String?
//    let animations = AnimationType.allCases

    override func viewDidLoad() {
      super.viewDidLoad()
        micBtnWidth.constant = 0
        btnRecentSearch.isUserInteractionEnabled = true
        btnPopularSearch.isUserInteractionEnabled = true
        if #available(iOS 13.0, *) {
                    let appearance = UINavigationBarAppearance()
                    appearance.configureWithOpaqueBackground()
                    appearance.backgroundColor = UIColor(red: 16, green: 14, blue: 34, alpha: 0) // Set your desired color here
                    
                    // Customize title color if needed
                    appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
                    appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]

                    navigationController?.navigationBar.standardAppearance = appearance
                    navigationController?.navigationBar.scrollEdgeAppearance = appearance

                    // Optionally customize tint color of bar button items
                    navigationController?.navigationBar.tintColor = UIColor.white
                } else {
                    // Fallback for earlier iOS versions
                    self.navigationController?.navigationBar.barTintColor = UIColor.blue // Set your desired color here
                    self.navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
                }
        
        
        print("SearchViewController---viewDidLoad")
//        GlobalsDummy.ybPlugin?.getInfinity().fireNav(withScreenName: "Search")
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "SEARCH")
        
        voiceOverlayController.delegate = self
        voiceOverlayController.settings.autoStart = true
        voiceOverlayController.settings.autoStop = true
        voiceOverlayController.settings.showResultScreen = false
        
        self.searchBarView.searchBarStyle = .minimal
        self.searchBarView.delegate = self

//        if isPad == false {
//            let micImage = UIImage(systemName: "mic.fill")
//            self.searchBarView.setImage(micImage, for: .bookmark, state: .normal)
//            self.searchBarView.showsBookmarkButton = true
//            self.searchBarView.searchTextField.backgroundColor = .white
//            self.searchBarView.searchTextField.font = UIFont(name: "Gotham HTF-Medium", size: 14.0)
//            self.ipadMicOptionViewWidth.constant = 0
//        }
//        else {
//            self.searchBarView.searchTextField.backgroundColor = .white
//            self.searchBarView.searchTextField.leftView?.tintColor = .gray
//            self.searchBarView.searchTextField.textColor = .gray
//            self.searchBarView.searchTextField.font = UIFont(name: "Gotham HTF-Medium", size: 18.0)
//        }
       
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(SearchViewController.backgroundTap))
        tapGestureRecognizer.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapGestureRecognizer)

        let nib = UINib(nibName: "CollectionCellHomeHorizontalRect", bundle: nil)
        collectionView.register(nib, forCellWithReuseIdentifier: "CollectionCellHomeHorizontalRect")
        
        collectionView.register(HeaderCollectionReusableView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "HeaderCollectionReusableView")

        collectionView.register(HeaderCollectionReusableView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "HeaderCollectionReusableView")

        self.noContentLabel.isHidden = true
        self.poupularContent()
        
        Utils.appsFlyerLogging(name: "Searchpage", values: Utils.appsFlyerPageLogging(title: "search"))

        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.flagsChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(networkReceived(_:)), name: NSNotification.Name.flagsChanged, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        super.viewWillAppear(animated)
        if searchBarView.text != ""{
            searchBarView.text = ""
            self.poupularContent()
        }else if searchBarView.text == ""{
            self.poupularContent()
        }
        btnRecentSearch.isUserInteractionEnabled = true
        btnPopularSearch.isUserInteractionEnabled = true
        
        if #available(iOS 13.0, *) {
                    let appearance = UINavigationBarAppearance()
                    appearance.configureWithOpaqueBackground()
                    appearance.backgroundColor = UIColor(red: 16, green: 14, blue: 34, alpha: 0) // Set your desired color here
                    
                    // Customize title color if needed
                    appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
                    appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]

                    navigationController?.navigationBar.standardAppearance = appearance
                    navigationController?.navigationBar.scrollEdgeAppearance = appearance

                    // Optionally customize tint color of bar button items
                    navigationController?.navigationBar.tintColor = UIColor.white
                } else {
                    // Fallback for earlier iOS versions
                    self.navigationController?.navigationBar.barTintColor = UIColor.blue // Set your desired color here
                    self.navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
                }
        
        
        
        if self.isLoading == true{
            
            
        }
        else{
            
//            // Your existing code
//            if !cameFromDetailsView {
//                self.searchBarView.text = ""
//                self.poupularContent()
//            }
            
        }
        
        // Reset the flag
        cameFromDetailsView = false
        
    }

//    override func viewDidAppear(_ animated: Bool) {
//        print("SearchViewController---viewDidAppear")
//    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        // Check if the next view controller in the navigation stack is not of type SearchDetailsViewController
        if let nextViewController = navigationController?.viewControllers.last, (nextViewController is ContentDetailViewController) {
            // Set the flag to true if navigating away from the details view
            cameFromDetailsView = true
        }
    }



    @objc func networkReceived(_ notification: NSNotification) {
        
        DispatchQueue.main.async {
            self.poupularContent()
        }
    }
    
    private func poupularContent () {
        self.OffSetCount = 0
        self.MaxCount = 12
        self.isLoading = false

        btnPopularSearch.isSelected = true
        btnRecentSearch.isSelected = false
        
        self.searchBarView.text = ""

        self.searchContent.removeAll()
        self.enableFilterButton()
        self.collectionView.reloadData()

        self.searchBarView.resignFirstResponder()
        self.activityIndicator.startAnimating()
//        ProgressHUD.animate(status, .activityIndicator)

        self.noContentLabel.isHidden = true
        self.popularContentAction()
    }
    
    @IBAction func popularButtonPressed(_ button : UIButton) {
        btnRecentSearch.isUserInteractionEnabled = true
        btnPopularSearch.isUserInteractionEnabled = false
        self.poupularContent()
    }
    
    @IBAction func recentButtonPressed(_ button : UIButton) {
        btnRecentSearch.isUserInteractionEnabled = false
        btnPopularSearch.isUserInteractionEnabled = true
        if Globals.isloggedIn == false
        {
        Utils.showMessagePop(message: "", type: 0)
        btnRecentSearch.isUserInteractionEnabled = true
        btnPopularSearch.isUserInteractionEnabled = true
        }
        else {
        self.OffSetCount = 0
        self.MaxCount = 12
        self.isLoading = false
        btnPopularSearch.isSelected = false
        btnRecentSearch.isSelected = true
        self.searchBarView.text = ""
        self.searchContent.removeAll()
        self.enableFilterButton()
        self.collectionView.reloadData()
        self.searchBarView.resignFirstResponder()
        self.activityIndicator.startAnimating()
        // ProgressHUD.animate(status, .activityIndicator)
        self.noContentLabel.isHidden = true
        self.recentContentAction()
        }
       
    }
    
    @IBAction func backButtonPressed(_ button : UIBarButtonItem) {
//        self.searchBarView.text = ""
        (self.tabBarController as? CustomTabBarController)!.selectHome()
    }
    
    @objc func backgroundTap(_ sender: UITapGestureRecognizer) {
        self.view.endEditing(true)
    }
    
    @objc func buttonTapped() {
      // First way to listen to recording through callbacks
      self.searchBarView.text = ""
        
      voiceOverlayController.start(on: self, textHandler: { (text, final, extraInfo) in
        if final {
            self.searchBarView.text = text

            if self.searchBarView.text?.isEmpty == false {
                self.OffSetCount = 0
                self.MaxCount = 12
                self.isLoading = false
                
                self.searchContent.removeAll()
                self.enableFilterButton()
                self.collectionView.reloadData()

                self.searchByTag(tagString: text)
            }

        }
      }, errorHandler: { (error) in
        print("callback: error \(String(describing: error))")
      }, resultScreenHandler: { (text) in
        print("Result Screen: \(text)")
      }
      )
    }
    
    // Second way to listen to recording through delegate
    func recording(text: String?, final: Bool?, error: Error?) {
      if let error = error {
        print("delegate: error \(error)")
      }
      
      if error == nil {
      }
    }
    

    private func popularContentAction() {
        if Network.reachability?.status == .unreachable {
            // Handle no network
            self.noContentAvailableUI()
            self.activityIndicator.stopAnimating()
            // ProgressHUD.dismiss()

            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            vc.viewController = self
            self.present(vc, animated: true)
            return
        }
        self.categorizedContent.removeAll()
        collectionView.reloadData()

        DispatchQueue.global(qos: .background).async {
            HTTPRequests.getPopularContentList(reAuthorizeForExpiredToken: true, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)") { response in
                DispatchQueue.main.async { [self] in
                    if !self.btnPopularSearch.isSelected {
                        return
                    }

                    if let res = response as? ModelSearchData {
                        if res.search_content.count > 0 {
                            self.searchContent.append(contentsOf: res.search_content)

                            // Clear the categorizedContent dictionary
                            self.categorizedContent.removeAll()

                            // Iterate through the search content
                            for content in res.search_content {
                                let categories = content.categories.components(separatedBy: ",")
                                for category in categories {
                                    // Ensure the category exists in the categorizedContent dictionary
                                    if self.categorizedContent[category] == nil {
                                        self.categorizedContent[category] = [content]
                                    } else {
                                        self.categorizedContent[category]?.append(content)
                                    }
                                }
                            }
                            
                            let arrayOfKeys: [String] = Array(categorizedContent.keys)

                            arrayofKey = arrayOfKeys
                            
                            let desiredOrder = ["Shows", "Movies", "Music Videos"]

                            // Sort the keys based on the desired order
                            let sortedKeys = categorizedContent.keys.sorted { key1, key2 in
                                guard let index1 = desiredOrder.firstIndex(of: key1),
                                      let index2 = desiredOrder.firstIndex(of: key2) else {
                                    // If any of the keys is not found in the desired order, maintain the original order
                                    return key1 < key2
                                }
                                // Sort based on the index in the desired order
                                return index1 < index2
                            }

                            // Assign the sorted keys to arrayofKey
                            arrayofKey = sortedKeys
                            
                            
                            
//                            var NewcategorizedContent: [String: [ModelSearchContent]] = [:]
//
//                            let keyToCheck = "Shows"
//                            if categorizedContent.keys.contains(keyToCheck) {
//                                print("The categorizedContent dictionary contains the key '\(keyToCheck)'.")
//
//                                NewcategorizedContent.updateValue(categorizedContent[keyToCheck]!, forKey: keyToCheck)
//
//                            } else {
//                                print("The categorizedContent dictionary does not contain the key '\(keyToCheck)'.")
//                            }
//
//
//                            let keyToCheckMovie = "Movies"
//                            if categorizedContent.keys.contains(keyToCheckMovie) {
//                                print("The categorizedContent dictionary contains the key '\(keyToCheckMovie)'.")
//
//                                NewcategorizedContent.updateValue(categorizedContent[keyToCheckMovie]!, forKey: keyToCheckMovie)
//
//                            } else {
//                                print("The categorizedContent dictionary does not contain the key '\(keyToCheckMovie)'.")
//                            }
//
//
//                            let keyToCheckMusicVideos = "Music Videos"
//                            if categorizedContent.keys.contains(keyToCheckMusicVideos) {
//                                print("The categorizedContent dictionary contains the key '\(keyToCheckMusicVideos)'.")
//
//                                NewcategorizedContent.updateValue(categorizedContent[keyToCheckMusicVideos]!, forKey: keyToCheckMusicVideos)
//
//                            } else {
//                                print("The categorizedContent dictionary does not contain the key '\(keyToCheckMusicVideos)'.")
//                            }
//
//                            self.categorizedContent = NewcategorizedContent
                            
                            
                            

                            self.activityIndicator.stopAnimating()
                            self.noContentAvailableUI()

                            // Reload collection view data
                            self.collectionView.reloadData()
                        }
                    } else {
                        // Handle error case
                        self.isLoading = true
                        self.noContentAvailableUI()
                        self.enableFilterButton()
                        self.collectionView.reloadData()
                        self.activityIndicator.stopAnimating()
                        // ProgressHUD.dismiss()
                    }
                }
            }
        }
    }

    
    private func noContentAvailableUI () {
        if  self.searchContent.count == 0
        {
            self.noContentLabel.isHidden = false
            self.collectionView.isHidden = true
        }
        else {
            self.noContentLabel.isHidden = true
            self.collectionView.isHidden = false
        }
    }
       
    private func recentContentAction() {
        self.categorizedContent.removeAll()
        collectionView.reloadData()
        if Network.reachability?.status == .unreachable
        {
            self.noContentAvailableUI()
            self.activityIndicator.stopAnimating()
//            ProgressHUD.dismiss()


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
        DispatchQueue.global(qos: .background).async {
            if let userId = Globals.loggedInUser?.id {
                HTTPRequests.getRecentContentList(reAuthorizeForExpiredToken: true, u_id: "\(userId)", maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)") { response in
                    
                    DispatchQueue.main.async { [self] in
                        if !self.btnRecentSearch.isSelected {
                            return
                        }

                        if let res = response as? ModelSearchData {
                            if res.search_content.count > 0 {
                                self.searchContent.append(contentsOf: res.search_content)
                                self.isLoading = false

                                // Clear the categorizedContent dictionary
                                self.categorizedContent.removeAll()

                                for content in self.searchContent {
                                    // Your logic to categorize content goes here.
                                    // Modify this part according to your actual categorization logic.

                                    // Example: Categorizing based on content.categories
                                    let stringCategory = content.categories
                                    if self.categorizedContent[stringCategory] == nil {
                                        self.categorizedContent[stringCategory] = [content]
                                    } else {
                                        self.categorizedContent[stringCategory]?.append(content)
                                    }
                                }
                                self.noContentAvailableUI()
                                
        
                                                            let arrayOfKeys: [String] = Array(categorizedContent.keys)

                                                            arrayofKey = arrayOfKeys
                                                            
                                                            let desiredOrder = ["Shows", "Movies", "Music Videos"]

                                                            // Sort the keys based on the desired order
                                                            let sortedKeys = categorizedContent.keys.sorted { key1, key2 in
                                                                guard let index1 = desiredOrder.firstIndex(of: key1),
                                                                      let index2 = desiredOrder.firstIndex(of: key2) else {
                                                                    // If any of the keys is not found in the desired order, maintain the original order
                                                                    return key1 < key2
                                                                }
                                                                // Sort based on the index in the desired order
                                                                return index1 < index2
                                                            }

                                                            // Assign the sorted keys to arrayofKey
                                                            arrayofKey = sortedKeys

                                // Reload collection view data based on categorized content
                                self.collectionView.reloadData()
                            } else {
                                self.isLoading = true
                            }

                            // Common UI updates
                            self.enableFilterButton()
                            self.searchArray = self.searchContent
                            self.cacheSearchContent = self.searchArray
                            self.noContentAvailableUI()
                            self.activityIndicator.stopAnimating()
//                            ProgressHUD.dismiss()

                        } else {
                            // Handle error case
                            self.isLoading = true
                            self.noContentAvailableUI()
                            self.enableFilterButton()
                            self.collectionView.reloadData()
                            self.activityIndicator.stopAnimating()
//                            ProgressHUD.dismiss()

                        }
                    }

                }
            }
        }
    }
    
    private func enableFilterButton() {
        self.navigationItem.rightBarButtonItem?.isHidden = true
//        if ((self.btnPopularSearch.isSelected) || (self.btnRecentSearch.isSelected))
//        {
//            self.navigationItem.rightBarButtonItem = nil
//        }
//        else
//        {
//            self.navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(named: "ic_filter"), style: .plain, target: self, action:#selector(filterButtonPressed(barButton:)))
//        }
        
//        if #available(iOS 16.0, *) {
//            self.barButtonFilter.isHidden = self.searchContent.count == 0
//        } else {
//            self.barButtonFilter.isEnabled = self.searchContent.count > 0
//        }
    }
    //MARK: Commented on 20 May
    @IBAction func filterButtonPressed(barButton : UIBarButtonItem) {
//        Utils.appsFlyerLogging(name: "Searchpage", values: Utils.appsFlyerPageLogging(title: "filter-button-pressed"))
//
//        let languages = self.cacheSearchContent.map{$0.language}
//
//        let years = self.cacheSearchContent.map{$0.year}
//
//        let categories = self.cacheSearchContent.map{$0.categories}
//
//        var genre = [String]()
//        for item in self.cacheSearchContent {
//            if let itemgenre = item.genre
//            {
//                genre.append(contentsOf: itemgenre.map{$0.genre_name})
//            }
//        }
//
//        let languagesSet = Array(Set(languages))
//        let yearsSet = Array(Set(years))
//        let categoriesSet = Array(Set(categories))
//        let genreSet = Array(Set(genre))
//
//        if let filter = self.storyboard?.instantiateViewController(withIdentifier: "SearchFilterViewController") as? SearchFilterViewController {
//            filter.titleText = self.searchBarView.text ?? ""
//            filter.filterDelegate = self
//
//            filter.languages = languagesSet
//            filter.categories = categoriesSet
//            filter.years = yearsSet
//            filter.genres = genreSet
//            filter.previousFilter = self.selectedFilter
//
//            if isPad {
//                let navigationController = UINavigationController(rootViewController: filter)
//
//                 navigationController.modalPresentationStyle = .popover
//                 navigationController.modalPresentationStyle = UIModalPresentationStyle.popover
//                 let popover = navigationController.popoverPresentationController
//                 filter.preferredContentSize = CGSize(width:508,height:681)
//                 popover?.delegate = self
//                 popover?.sourceView = self.view
//                 popover?.sourceRect = CGRect(x: view.center.x, y: view.center.y, width: 0, height: 0)
//                 popover?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
//                 self.present(navigationController, animated: true, completion: nil)
//
//            }
//            else {
//                self.navigationController?.pushViewController(filter, animated: true)
//            }
//        }
    }
    
    
    
    func searchFilterApplied(filters: (String, String, String, String)) {
        print("searchFilterApplied - \(filters)")
        
        self.selectedFilter = filters
        
        var array = self.cacheSearchContent
        
        // Apply filters
        if !filters.0.isEmpty {
            array = array.filter { content in
                content.year == filters.0
            }
        }
        
        if !filters.1.isEmpty {
            array = array.filter { content in
                if let genre = content.genre {
                    return genre.map { $0.genre_name }.contains(filters.1)
                }
                return false
            }
        }
        
        if !filters.2.isEmpty {
            array = array.filter { content in
                content.language == filters.2
            }
        }
        
        if !filters.3.isEmpty {
            array = array.filter { content in
                content.categories == filters.3
            }
        }
        
        // Clear categorizedContent dictionary
        self.categorizedContent.removeAll()
        
        // Categorize filtered content
        for content in array {
            let stringCategory = content.categories
            if self.categorizedContent[stringCategory] == nil {
                self.categorizedContent[stringCategory] = [content]
            } else {
                self.categorizedContent[stringCategory]?.append(content)
            }
        }
        
        let arrayOfKeys: [String] = Array(categorizedContent.keys)
        
        arrayofKey = arrayOfKeys
        
        let desiredOrder = ["Shows", "Movies", "Music Videos"]

        // Sort the keys based on the desired order
        let sortedKeys = categorizedContent.keys.sorted { key1, key2 in
            guard let index1 = desiredOrder.firstIndex(of: key1),
                  let index2 = desiredOrder.firstIndex(of: key2) else {
                // If any of the keys is not found in the desired order, maintain the original order
                return key1 < key2
            }
            // Sort based on the index in the desired order
            return index1 < index2
        }

        // Assign the sorted keys to arrayofKey
        arrayofKey = sortedKeys
        
        
        // Reload collection view data based on categorized content
        self.collectionView.reloadData()
    }

    private func searchByTag (tagString : String) -> Void
    {
        DispatchQueue.main.async { [self] in
            self.btnRecentSearch.isUserInteractionEnabled = true
            btnPopularSearch.isUserInteractionEnabled = true
            self.view.endEditing(true)
            
            if Network.reachability?.status == .unreachable
            {
                self.noContentAvailableUI()
                self.activityIndicator.stopAnimating()
//                ProgressHUD.dismiss()


                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                //vc.modalPresentationStyle = .fullScreen
                vc.viewController = self
                self.present(vc, animated: true)
                return
            }
            self.btnPopularSearch.isSelected = false
            self.btnRecentSearch.isSelected = false
           self.collectionView.collectionViewLayout.invalidateLayout()

            self.activityIndicator.startAnimating()
//            ProgressHUD.animate(self.status, .activityIndicator)

            self.noContentLabel.isHidden = true
            
            DispatchQueue.global(qos: .background).async {
                HTTPRequests.searchContentByTag(searchTag: tagString, maxCount: "\(self.MaxCount)", offSet: "\(self.OffSetCount)") { response in
                    
                    DispatchQueue.main.async { [self] in
                        if self.searchBarView.text?.isEmpty ?? true {
                            return
                        }

                        if let res = response as? ModelSearchData {
                            if res.search_content.count > 0 {
                                self.noContentAvailableUI()
                                self.OffSetCount = res.offset
                                self.searchContent.append(contentsOf: res.search_content)
                                self.isLoading = false

                                // Clear the categorizedContent dictionary
                                self.categorizedContent.removeAll()

                                // Iterate through the search content
                                for content in res.search_content {
                                    let categories = content.categories.components(separatedBy: ",")
                                    for category in categories {
                                        // Ensure the category exists in the categorizedContent dictionary
                                        if self.categorizedContent[category] == nil {
                                            self.categorizedContent[category] = [content]
                                        } else {
                                            self.categorizedContent[category]?.append(content)
                                        }
                                    }
                                }

                                // Sort categories according to categoryOrder
                                let arrayOfKeys: [String] = Array(categorizedContent.keys)

                                arrayofKey = arrayOfKeys
                                
                                let desiredOrder = ["Shows", "Movies", "Music Videos"]

                                // Sort the keys based on the desired order
                                let sortedKeys = categorizedContent.keys.sorted { key1, key2 in
                                    guard let index1 = desiredOrder.firstIndex(of: key1),
                                          let index2 = desiredOrder.firstIndex(of: key2) else {
                                        // If any of the keys is not found in the desired order, maintain the original order
                                        return key1 < key2
                                    }
                                    // Sort based on the index in the desired order
                                    return index1 < index2
                                }

                                // Assign the sorted keys to arrayofKey
                                arrayofKey = sortedKeys

                                // Reload collection view data based on categorized content
                                self.collectionView.reloadData()
                            } else {
                                self.isLoading = true
                            }

                            // Common UI updates
                            self.enableFilterButton()
                            self.searchArray = self.searchContent
                            self.cacheSearchContent = self.searchArray
                            self.noContentAvailableUI()
                            self.activityIndicator.stopAnimating()
                            // ProgressHUD.dismiss()
                        }
 else {
                            // Handle error case
                            self.isLoading = true
                            self.noContentAvailableUI()
                            self.enableFilterButton()
                            self.collectionView.reloadData()
                            self.activityIndicator.stopAnimating()
//                            ProgressHUD.dismiss()

                        }
                    }

                }
            }
        }
        
    }
    
    func contentSelected(contentId : String) {
        
        print("contentSelected - \(contentId)")
        if let contentDetail = self.storyboard?.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
            
            contentDetail.contentId = contentId
            
            self.navigationController?.pushViewController(contentDetail, animated: true)
        }
    }
    
    func loadMoreData() {
        if Network.reachability?.status == .unreachable
        {
            self.activityIndicator.stopAnimating()
//            ProgressHUD.dismiss()

//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
//
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
           // vc.modalPresentationStyle = .fullScreen
            vc.viewController = self
          self.present(vc, animated: true)
            return
        }
        if !self.isLoading {
            self.isLoading = true
            self.OffSetCount = self.searchContent.count
            let searchText = self.searchBarView.text ?? ""
            self.selectedFilter = nil
            
            if (self.btnPopularSearch.isSelected){
//                self.popularContentAction()
            }
            else if (self.btnRecentSearch.isSelected){
//                self.recentContentAction()
            }
            else
            {
                self.searchByTag(tagString: searchText)
            }
        }
    }
    
    @IBAction func iPadMicButtonPressed(button : UIButton) {
        self.buttonTapped()
    }
}

extension SearchViewController : UISearchBarDelegate {
    func searchBarBookmarkButtonClicked(_ searchBar: UISearchBar) {
        self.buttonTapped()
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
       
        searchBar.resignFirstResponder()
        
        if self.searchContent.count == 0 {
            if let searchText = searchBar.text {
                if searchText.count > 2 {
                    timer.invalidate()
                    self.OffSetCount = 0
                    self.MaxCount = 12
                    self.isLoading = false
                    self.searchContent.removeAll()
                    self.enableFilterButton()
                    self.collectionView.reloadData()
                    self.searchByTag(tagString: searchText)
                }
            }
        }
        let analyticsManager = AnalyticsManager.shared
        analyticsManager.logEvent(eventId: "SEARCH", parameters: [
            "user-Id": "\(Globals.loggedInUser?.id ?? 0)",
            "Device": "ios" as NSObject
        ])
    }
    
    func searchBarShouldEndEditing(_ searchBar: UISearchBar) -> Bool {
        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
//            if searchBar.text?.isEmpty == false {
//                self.OffSetCount = 0
//                self.MaxCount = 12
//                self.isLoading = false
//                self.searchContent.removeAll()
//                self.enableFilterButton()
//                self.collectionView.reloadData()
//
//                searchBar.resignFirstResponder()
//                self.searchByTag(tagString: searchBar.text ?? "")
//            }
//        }
        
        return true
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            self.searchContent.removeAll()
//            self.navigationItem.rightBarButtonItem = nil
            self.navigationItem.rightBarButtonItem?.isHidden = true
            self.collectionView.reloadData()

            if searchText.count == 0 {
                self.poupularContent()
            }
                
        }
        
        timer.invalidate()
        if searchText.count > 2 {
            timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: false, block: {[weak self] _  in
                if searchText.count > 2 {
                    self?.OffSetCount = 0
                    self?.MaxCount = 12
                    self?.isLoading = false
                    self?.searchContent.removeAll()
                    self?.enableFilterButton()
                    self?.collectionView.reloadData()
                    self?.searchByTag(tagString: searchText)
                }
            })
        }
    }
        
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        searchBar.showsCancelButton = false
        searchBar.text = ""
        self.enableFilterButton()
        self.collectionView.reloadData()
    }
}

extension SearchViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        if self.isLoading {
            return CGSize.zero
        } else {
            return CGSize(width: collectionView.bounds.size.width, height: 12)
        }
    }
    
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1 //arrayofKey.count   //Last condition according to category wise
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
//        let categories = Array(self.categorizedContent.keys)
//       // let category = categories[section]
//
//        let cat = arrayofKey[section]
//
//        return self.categorizedContent[cat]?.count ?? 0
        return searchContent.count
    }
//    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
//        // Dequeue the reusable view using the correct identifier
//        let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "HeaderCollectionReusableView", for: indexPath) as! UICollectionReusableView
//
//        // Remove any existing subviews to avoid overlapping
//        for subview in headerView.subviews {
//            subview.removeFromSuperview()
//        }
//
//        // Get the categories sorted in the desired sequence
//        let categoryOrder: [String] = ["Shows", "Movies", "Music Videos"]
//        let sortedCategories = categoryOrder.filter { self.categorizedContent.keys.contains($0) }
//
//        // Ensure the indexPath.section is within bounds
//        guard indexPath.section < sortedCategories.count else {
//            return headerView
//        }
//
//        let cat = arrayofKey[indexPath.section]
//
//        // Configure header view based on category
//        let titleLabel = UILabel(frame: CGRect(x: 2, y: 0, width: collectionView.bounds.width - 32, height: 44))
//        titleLabel.text = cat
//        titleLabel.textColor = .white
//        headerView.addSubview(titleLabel)
//
//        return headerView
//    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let categories = Array(self.categorizedContent.keys)
        let cat = arrayofKey[indexPath.section]

        if let contentArray = self.categorizedContent[cat] {
            let cont = searchContent[indexPath.row]   //contentArray[indexPath.row]
            let layouts = cont.layout_thumbs ?? []
            let sizeTemp = ThumbLayoutHelper().getItemSize(layouts: layouts, containerView: collectionView)

            return CGSize(width: sizeTemp.width, height: sizeTemp.width/0.663)
        }

        // Provide a default CGSize if the conditions are not met
        return CGSize(width: 0, height: 0)
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell: CollectionCellHomeHorizontalRect = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCellHomeHorizontalRect", for: indexPath) as! CollectionCellHomeHorizontalRect
        let categories = Array(self.categorizedContent.keys)
        let cat = arrayofKey[indexPath.section]

        if let contentArray = self.categorizedContent[cat] {
//            let cont = contentArray[indexPath.row]  //Last condition according to category wise
            let cont = searchContent[indexPath.row]
            
            // Update cell configuration based on content
            // ... existing code ...
            if Network.reachability?.status == .unreachable{
                print("Hello")
            }else{
    //            if Globals.isSubscribe != true {
                    if ( cont.access_type == "paid" ) {
                        cell.imagePremium.isHidden = false
                        cell.imagePremiumFree.isHidden = true
                    //    let svg = URL(string: Globals.appConfig?.App.first?.crown_logo ?? "")!
                        
                        if let svg =  URL(string: Globals.appConfig?.App.first?.crown_logo ?? ""){
                            
                            cell.imagePremium.setImageWithURLAlamofire("svg", placeholderImageName: "")


                        }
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
                print("layout",layout)
                if let imagePath = ThumbLayoutHelper().getThumbnailPath(layoutThumbs: cont.layout_thumbs ?? [] , layout: layout) {
                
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
            else {
                if let groupInfo = cont.groupInfo {
                    if let layout_thumbs = groupInfo.thumbs {
                        if layout_thumbs.count > 0{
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
                        }else if let layout_thumbs = groupInfo.global_thumb {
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
        }


     
        
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        let categories = Array(self.categorizedContent.keys)
        
        let cat = arrayofKey[indexPath.section]

            
        if let contentArray = self.categorizedContent[cat] {
            
//            let cont = contentArray[indexPath.row]  //Last condition according to category wise
            let cont = searchContent[indexPath.row]
            
            if self.btnPopularSearch.isSelected == false && self.btnRecentSearch.isSelected == false {
                DispatchQueue.global(qos: .background).async {
                    HTTPRequests.AddPopularContent(userId: "\("")", contentId: cont.id) { result, message in
                        print("Content \(cont.id) added in the popular list")
                    }
                }
            }
            
            // Check availability based on country
            if let published = cont.content_publish, let country = Globals.locationModel {
                let userCountryCode = country.countryCode?.uppercased() ?? ""
                let filtered = published.filter { item in
                    return (item.country_code.uppercased() == userCountryCode || item.country_code.uppercased() == "A" || (item.country_code.uppercased() == "ROW" && userCountryCode != "IN"))
                }
                if filtered.count > 0 || published.count == 0 {
                    self.contentSelected(contentId: cont.id)
                } else {
                    Utils.showMessagePop(message: (Globals.appConfigPopups?.PopupList.first?.countryRestriction.description?.text) ?? "Sorry, this content is not available at your current location.", type: 1)
                }
            } else {
                self.contentSelected(contentId: cont.id)
            }
            let analyticsManager = AnalyticsManager.shared
            analyticsManager.logEvent(eventId: "SEARCH_ITEM_CLICKED", parameters: [
                                    "user-Id": "\(Globals.loggedInUser?.id ?? 0)",
                                    "Device": "ios" as NSObject
                                ])
        }
    }
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
//        if indexPath.row == self.searchContent.count - 1 && self.isLoading == false && (btnPopularSearch.isSelected == true || OffSetCount != 0) {
        if indexPath.row == self.searchContent.count - 1 && self.isLoading == false && (self.searchContent.count >= self.OffSetCount){
           // self.loadingView?.activityIndicator.startAnimating()
//            self.loadMoreData()
        }
    }
}

fileprivate extension Array where Element: Equatable {
    
    // Remove first collection element that is equal to the given `object`:
    mutating func remove(obj: Element) {
        if let index = firstIndex(of: obj) {
            remove(at: index)
        }
    }
}
