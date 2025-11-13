//
//  ReelsViewViewController.swift
//  altb
//
//  Created by Santanu's MacBook Air on 07/04/25.
//

import UIKit

class ReelsViewViewController: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    @IBOutlet weak var backButton: UIButton!
    private var currentIndex: Int = -1
    private let offSetCount = 0
    private let maxCount = 20
    
    @IBOutlet weak var shortTitle: UILabel!
    private var isLoadingMore = false
    var content: [Contents]?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tabBarController?.tabBar.isHidden = true
        setupCollectionView()
        fetchContentData()
    }
    
    private func setupCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(UINib(nibName: "FeelsCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "FeelsCollectionViewCell")
        
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        collectionView.collectionViewLayout = layout
        
        collectionView.isPagingEnabled = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.bounces = false
        collectionView.backgroundColor = .black
    }
    
    @IBAction func backButtonTapped(_ sender: UIButton) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            Globals.reelsFromDeeplink = false
            self.stopAllVideos()
        }
        
        (self.tabBarController as? CustomTabBarController)!.selectHome()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let picture = pipController, picture.isPictureInPictureActive {
                DispatchQueue.main.async {
                    picture.stopPictureInPicture()
                    picture.delegate = nil
                    pipController = nil
                    
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0){
                        for cell in self.collectionView.visibleCells {
                            if let videoCell = cell as? FeelsCollectionViewCell {
                                videoCell.play()
                            }
                        }
                    }
                    
                }
            }
        else{
            for cell in collectionView.visibleCells {
                if let videoCell = cell as? FeelsCollectionViewCell {
                    videoCell.play()
                }
            }
        }
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.navigationBar.isHidden = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        for cell in collectionView.visibleCells {
            if let videoCell = cell as? FeelsCollectionViewCell {
                videoCell.pause()
            }
        }
        
    }
    
    
    private func fetchContentData() {
        HomeRequest().getShortContentData(reAuthorizeForExpiredToken: true, currentOffset: offSetCount, maxCounter: maxCount) { [weak self] response, error in
            guard let self = self, let res = response as? ShortContentResult else { return }
            self.content = res.content
            DispatchQueue.main.async {
                self.collectionView.reloadData()
                
                // Auto-play the first item after data is loaded
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    if let firstCell = self.collectionView.cellForItem(at: IndexPath(item: 0, section: 0)) as? FeelsCollectionViewCell {
                        firstCell.play()
                        self.shortTitle.text = self.content?[0].title
                        self.currentIndex = 0
                    }
                }
            }
        }
    }

}

// MARK: - UICollectionViewDataSource & UICollectionViewDelegate
extension ReelsViewViewController : UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.content?.count ?? 0
    }



    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "FeelsCollectionViewCell", for: indexPath) as! FeelsCollectionViewCell
        cell.viewController = self
        if let contents = self.content?[indexPath.item]{
            if let urlString = contents.hls_url, let videoURL = URL(string: urlString){
                let placeholderURL: URL? = {
                    if let placeHolderString = self.content?[indexPath.item].layout_thumbs?[0].image_size?[1].url,
                       !placeHolderString.isEmpty,
                       let url = URL(string: placeHolderString) {
                        return url
                    }
                    return nil // If the placeholder is missing or invalid, return nil
                }()
                
                cell.configure(with: videoURL, placeholderURL: placeholderURL, content: contents)
            }
        }
        cell.playPauseButton.isUserInteractionEnabled = true
        cell.playPauseButton.backgroundColor = .clear
        cell.playPauseButton.isExclusiveTouch = true

       // self.shortTitle.text = self.content?[indexPath.item].title
        
//        if indexPath.row == 0{
//            cell.stop()
//            cell.play()
//        }
//        else{
//            if let previousCell = collectionView.cellForItem(at: IndexPath(item: indexPath.row-1, section: 0)) as? FeelsCollectionViewCell {
//                previousCell.stop()
//            }
//        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let height = collectionView.bounds.height
        let width =  collectionView.bounds.width
        return CGSize(width: width, height: height)
    }
 
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        guard let window = self.view.window else { return }
        
        let visibleIndexPaths = collectionView.indexPathsForVisibleItems
        print("JeenaYahaMarnaYaha", currentIndex, visibleIndexPaths)

        guard !visibleIndexPaths.isEmpty else { return }

        var bestIndexPath: IndexPath?
        var maxVisibleArea: CGFloat = 0.0
        
        for indexPath in visibleIndexPaths {
            guard let cell = collectionView.cellForItem(at: indexPath) as? FeelsCollectionViewCell else { continue }
            
            let cellFrameInWindow = window.convert(cell.frame, from: cell.superview)
            let intersection = cellFrameInWindow.intersection(window.bounds)
            let visibleArea = intersection.width * intersection.height
            
            let totalCellArea = cell.frame.width * cell.frame.height
            let visibilityRatio = visibleArea / totalCellArea
            
            if visibilityRatio > maxVisibleArea {
                maxVisibleArea = visibilityRatio
                bestIndexPath = indexPath
            }
        }
        
        guard let newIndexPath = bestIndexPath else { return }

        // **Fix: Prevent unwanted jumping back to index 0**
        if newIndexPath.item != currentIndex {
            if let previousCell = collectionView.cellForItem(at: IndexPath(item: currentIndex, section: 0)) as? FeelsCollectionViewCell {
                previousCell.stop()
            }
            
            if let newCell = collectionView.cellForItem(at: newIndexPath) as? FeelsCollectionViewCell {
                self.shortTitle.text = self.content?[newIndexPath.item].title
                newCell.play()
            }
            
            print("Updating current index:", currentIndex, "→", newIndexPath.item)
            currentIndex = newIndexPath.item
        }
        
        // **Load More Data When Reaching the Last Item**
        if newIndexPath.item == (content?.count ?? 0) - 3 {
            loadMoreContent()
        }
    }


    private func loadMoreContent() {
        guard !isLoadingMore,
              let currentContentCount = content?.count,
              currentContentCount >= offSetCount else { return }
        
        isLoadingMore = true
        print("Loading more content...")

        DispatchQueue.global(qos: .background).async {
            HomeRequest().getShortContentData(reAuthorizeForExpiredToken: true, currentOffset: currentContentCount, maxCounter: self.maxCount) { [weak self] response, error in
                guard let self = self else { return }
                defer { self.isLoadingMore = false } // always reset the flag
                
                guard let res = response as? ShortContentResult,
                      let newContent = res.content, !newContent.isEmpty else { return }

                let startIndex = self.content?.count ?? 0
                self.content?.append(contentsOf: newContent)
                let endIndex = self.content?.count ?? 0

                let indexPaths = (startIndex..<endIndex).map { IndexPath(item: $0, section: 0) }

                DispatchQueue.main.async {
                    self.collectionView.performBatchUpdates({
                        self.collectionView.insertItems(at: indexPaths)
                    }, completion: nil)
                }
            }
        }
    }



   

    private func stopAllVideos() {
        for cell in collectionView.visibleCells {
            if let videoCell = cell as? FeelsCollectionViewCell {
                videoCell.stop()
            }
        }
    }
}
