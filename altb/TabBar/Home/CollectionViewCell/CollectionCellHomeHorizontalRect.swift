//
//  CollectionCellHomeHorizontalRect.swift
//  altb
//
//  Created by Raju Panwar on 02/10/22.
//

import Foundation
import UIKit
import AlamofireImage
import Kingfisher

class CollectionCellHomeHorizontalRect : UICollectionViewCell {
   
    
    @IBOutlet weak var backViewForNewRelease: UIView!
    
    
    @IBOutlet weak var newReleaseLabel: UILabel!
    
    @IBOutlet weak var labelMainGenreConst: NSLayoutConstraint!
    
    
    
    @IBOutlet weak var imageThumbBottomConst: NSLayoutConstraint!
    @IBOutlet weak var imageThumbRightConst: NSLayoutConstraint!
    @IBOutlet weak var imageThumb : UIImageView!
    @IBOutlet weak var imagePremium : UIImageView!
    @IBOutlet weak var imagePremiumFree: UIImageView!
    @IBOutlet weak var labelFreeEp : UILabel!
    @IBOutlet weak var labelGenre : UILabel!
    @IBOutlet weak var buttonClose : UIButton!
    @IBOutlet weak var playDuration : UIProgressView!
    @IBOutlet weak var premiumTop : NSLayoutConstraint!
    @IBOutlet weak var labelMainGenre : UILabel!

    var content: ModelHomeCategoryContent?
    var viewController: UIViewController?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.imageThumb.layer.cornerRadius = 5.0
        self.buttonClose.layer.cornerRadius = self.buttonClose.frame.size.height / 2.0
//        self.buttonClose.layer.borderWidth = 1.0
//        self.buttonClose.layer.borderColor = UIColor.white.cgColor
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        self.imageThumb.image = nil
        self.imageThumb.contentMode = .scaleAspectFit
        self.labelGenre.text = ""
//        imagePremium.isHidden = true
        self.playDuration.isHidden = true
        self.playDuration.progress = 0.0
        self.imageThumb.layer.cornerRadius = 5.0
        self.premiumTop.constant = 10
        self.buttonClose.isHidden = true
        // Reset the frame of the image view to match the bounds of the cell's content view
        self.imageThumb.frame = self.contentView.bounds
    }

    @IBAction func closeButtonPressed(_ button: UIButton ) {
        
        //print(("closeButtonPressed - \(content?.id)")
        
        DispatchQueue.main.async {
            self.buttonClose.isUserInteractionEnabled = false
        }
        
        if let userId = Globals.loggedInUser?.id, let id = self.content?.id {
         
            HomeRequest().clearContinueWatchList(userId: "\(userId)", contentId: id, cat_id: self.content?.category_ids?.first ?? "", completion: { response, message in
                
                if response == true {
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "continueWatchingRefresh"), object: nil, userInfo:nil)
                    
                    if let home = self.viewController as? HomeViewController {
                        home.itemRemovedFromContinueWatching(removeContent: self.content!)
                    }
                    else if let premium = self.viewController as? PremiumViewController {                                premium.itemRemovedFromContinueWatching(removeContent: self.content!)
                    }
                    DispatchQueue.main.async {
                        self.buttonClose.isUserInteractionEnabled = true
                    }
                }else{
                    DispatchQueue.main.async {
                        self.buttonClose.isUserInteractionEnabled = true
                    }
                }
            })
        }
    }
    
//    func downloadShowImageForHome(imagePath: String, cellLayout: String) {
//        loadImage(imagePath: imagePath, placeholder: "mast-placeholder (1)")
//    }
//
//    func downloadShowImage(imagePath: String) {
//        loadImage(imagePath: imagePath, placeholder: "mast-placeholder (1)")
//    }
    
    
    
    func downloadShowImage(imagePath: String) {
        
        self.imageThumb.kf.setImage(with: URL(string: imagePath), placeholder: UIImage(named: "masti-placeholder1 (1)"), options: [.transition(.fade(0.2))]) { result in
            switch result {
            case .success(let value):
                // Image successfully loaded, update UI on the main thread if needed
                DispatchQueue.main.async {
                    self.imageThumb.image = value.image
                }
            case .failure(let error):
                // Handle error, e.g., set a fallback image
                print("Error loading image: \(error)")
            }
        }
    }
    
    
    func downloadShowImageForHome(imagePath: String, cellLayout: String) {
           
           var placeholderImageName = ""

           switch cellLayout {
           case "circle":
               placeholderImageName = "masti-placeholder1 (1)"
           case "vertical_9x16":
               placeholderImageName = "masti-placeholder1 (1)"
           case "rectangle_16x9":
               placeholderImageName = "masti-placeholder1 (1)"
           default:
               placeholderImageName = "masti-placeholder1 (1)"
           }
           
           
           
           self.imageThumb.kf.setImage(with: URL(string: imagePath), placeholder: UIImage(named: placeholderImageName), options: [.transition(.fade(0.2))]) { result in
               switch result {
               case .success(let value):
                   // Image successfully loaded, update UI on the main thread if needed
                   DispatchQueue.main.async {
                       self.imageThumb.image = value.image
                   }
               case .failure(let error):
                   // Handle error, e.g., set a fallback image
                   print("Error loading image: \(error)")
               }
           }
           
           
       }
    
    
    

    private func loadImage(imagePath: String, placeholder: String) {
        // Check if the image is already cached
        let cachedImage = ImageCache.shared.image(forKey: imagePath)
        
        if let cachedImage = cachedImage {
            // If cached, set the image directly
            DispatchQueue.main.async {
                self.imageThumb.image = cachedImage
//                self.imageThumb.contentMode = .scaleAspectFit // Set content mode to scaleAspectFit
//                self.imageThumb.clipsToBounds = true // Clip to bounds
                self.resizeImageViewToFitImage() // Resize the image view to fit the image
            }
        } else {
            guard let url = URL(string: imagePath) else { return }
            let placeholderImageName = placeholder  // Use placeholder image name
            
            // Download the image asynchronously
            imageThumb.setImageWithURLAlamofire(url, placeholderImageName: placeholderImageName) { [weak self] (_, image) in
                guard let self = self else { return }
                
                // If image downloaded successfully, set the image and resize the image view
                DispatchQueue.main.async {
                    self.imageThumb.image = image
//                    self.imageThumb.contentMode = .scaleAspectFit // Set content mode to scaleAspectFit
//                    self.imageThumb.clipsToBounds = true // Clip to bounds
                    self.resizeImageViewToFitImage() // Resize the image view to fit the image
                }
                ImageCache.shared.save(image: image, forKey: imagePath)
            }
        }
    }

    private func resizeImageViewToFitImage() {
        guard let image = imageThumb.image else { return }
        let aspectRatio = image.size.width / image.size.height
        let targetWidth = min(imageThumb.bounds.width, imageThumb.bounds.height * aspectRatio) // Calculate target width based on aspect ratio and the cell's width
        
        let targetHeight = targetWidth / aspectRatio // Calculate target height to maintain aspect ratio
        
        // Calculate x-position to horizontally center the image
        let xPosition = (imageThumb.bounds.width - targetWidth) / 2
        
        // Set the frame of the image view to fit the image while maintaining aspect ratio
        imageThumb.frame = CGRect(x: xPosition, y: 0, width: targetWidth, height: targetHeight)
    }



    func registerClick() {
        let story = UIStoryboard(name: "Login", bundle: nil)
        let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
        let navigationController = UINavigationController(rootViewController: vc)
        navigationController.modalPresentationStyle = .fullScreen
        UIApplication.topViewController()?.present(navigationController, animated: true)
    }
}
class ImageCache {
    static let shared = ImageCache()
    private var cache = NSCache<NSString, UIImage>()

    private init() {}

    func image(forKey key: String) -> UIImage? {
        return cache.object(forKey: key as NSString)
    }

    func save(image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
}
