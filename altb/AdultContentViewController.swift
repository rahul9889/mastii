//
//  AdultContentViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 06/12/22.
//

import UIKit

@objc protocol AdultContentViewControllerDelegate:AnyObject {
    func acceptContent(accept : Bool)
    @objc optional func registerClick()
}
import SVGKit
class AdultContentViewController: UIViewController, NoNetworkMessagePopUpViewControllerDelegate {
    
    
    @IBOutlet weak var appLogoImageView: UIImageView!
    @IBOutlet weak var BgView: UIView!
    
    @IBOutlet weak var over18popupView: UIView!
    @IBOutlet weak var ageYearLabel: UILabel!
    @IBOutlet weak var adultContentLabel: UILabel!
    @IBOutlet weak var overEighteenButton: UIButton!
    @IBOutlet weak var cancelMButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    
    weak var delegate:AdultContentViewControllerDelegate?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupConfiguration()
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)

        cancelMButton.layer.cornerRadius = 8
        overEighteenButton.layer.cornerRadius = 8
    }
    
    func setupConfiguration(){
        if let config = Globals.appConfigPopups?.PopupList.first?.ageConstent{
            if config.age_btn?.is_allow == 1{
                self.overEighteenButton.setTitle(config.age_btn?.text, for: .normal)
                self.overEighteenButton.titleLabel?.textAlignment = .center
                self.overEighteenButton.titleLabel?.lineBreakMode = .byWordWrapping
            }
            if config.register_btn?.is_allow == 1{
                self.cancelMButton.setTitle(config.register_btn?.text, for: .normal)
                self.cancelMButton.titleLabel?.textAlignment = .center
                self.cancelMButton.titleLabel?.lineBreakMode = .byWordWrapping
            }
            if config.heading?.is_allow == 1{
                adultContentLabel.text = config.heading?.text
            }
            if config.description?.is_allow == 1{
                ageYearLabel.text = config.description?.text
            }
        }
        if let config = Globals.appConfigPopups?.PopupList.first?.ageConstent{
            if Network.reachability?.status == .unreachable
            {
                self.openNetworkPopUp()
            }else{
                let svg = URL(string: config.logo.ios ?? "")
                if config.logo.is_allow == 1{
                    let data = try? Data(contentsOf: svg!)
//                    let receivedimage: SVGKImage = SVGKImage(data: data)
//                    appLogoImageView.image = receivedimage.uiImage
//                    appLogoImageView.setImageWithURLAlamofire(svg, placeholderImageName: "")
                }
            }
               
        }
    }
    
    func refreshCurrentPage() {
        self.setupConfiguration()
    }
    
    func openNetworkPopUp(){
        
        DispatchQueue.main.async {
            if !Globals.isFromDownload{
                let storyboard = UIStoryboard(name: "Login", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
                vc.viewController = self
                vc.delegate = self
                self.present(vc, animated: true)
            }
            return
        }
    }
    
    @IBAction func overEighteenButtonAction(_ sender: Any) {
        DispatchQueue.main.async {
            UserDefaults.standard.set(true, forKey: "isAgeGroup18")
//            HTTPRequests.postConsent { result, response in
//                DispatchQueue.main.async {
//
//                    if result == true {
//                        UserDefaults.standard.set(true, forKey: "isAgeGroup18")
//                    }
//                    else {
//                        UserDefaults.standard.set(false, forKey: "isAgeGroup18")
//                    }
//
                    self.dismiss(animated: false) {
                        self.delegate?.acceptContent(accept: true)
                    }
//                }
//            }
        }
    }
    
    @IBAction func cancelButton(_ sender: Any) {
        UserDefaults.standard.set(false, forKey: "isAgeGroup18")
        self.dismiss(animated: false, completion: nil)
    }
    
    @IBAction func cancelButtonAction(_ sender: Any) {
        self.dismiss(animated: true) {
            DispatchQueue.main.async {
                
                //self.delegate?.registerClick?()
                
                let story = UIStoryboard(name: "Login", bundle: nil)
                let vc = story.instantiateViewController(withIdentifier: "SignInViewController")
                let navigationController = UINavigationController(rootViewController: vc)
                navigationController.modalPresentationStyle = .fullScreen
                UIApplication.topViewController()?.present(navigationController, animated: true)
            }
        }
    }
    
    func showDefaultIconOfUser (path : String, returnCompletion: @escaping (UIImage) -> () ){

        DispatchQueue.global().async {
        Download().getImage(path: path) { data in
            
            if let d = data {
                
                DispatchQueue.main.async {
                    if let image = UIImage(data: d) {
                        returnCompletion(image)
                    }
                    else {
                        let image = UIImage()
                        returnCompletion(image)
                    }
                }
            }
            else {
                print("NO data")
            }
        }
        }
    }
    
}
