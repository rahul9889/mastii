//
//  DownloadSettingPopupViewController.swift
//  altb
//
//  Created by Rajeev on 06/11/22.
//

import UIKit

protocol DownloadSettingPopupViewControllerDelegate {
    func selectedDownloadQuality(selectedOption : String)
    func dismissDownloadSettingPop()
}


class DownloadSettingPopupViewController: UIViewController {
    @IBOutlet weak var buttonSelectHD : UIButton!
    @IBOutlet weak var buttonSelectSD : UIButton!
    @IBOutlet weak var buttonDefaultQt : UIButton!
    @IBOutlet weak var bgView : UIView!
    @IBOutlet weak var hdButtonHeight : NSLayoutConstraint!


    var isDefaultQualityAvailable = false
    var defaultQuality = "HD"
    var delegate: DownloadSettingPopupViewControllerDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        DispatchQueue.main.async {
            
            if let settings = Globals.appConfig?.App.first?.download_content {
                
                if settings.count > 0 {
                    if let first = settings.first {
//                        self.buttonSelectHD.setTitle("\(first.type) (\(first.flavor))", for: .normal)
                        self.buttonSelectHD.setTitle("480 p", for: .normal)
                    }
                }
                if settings.count > 1 {
                    let first = settings[1]
//                    self.buttonSelectSD.setTitle("\(first.type) (\(first.flavor))", for: .normal)
                    self.buttonSelectSD.setTitle("240 p", for: .normal)
                }
            }
        }
        self.configureView()
        
        if Globals.isOnHDQualityVideoDownload == false {
            defaultQuality = "SD"
            self.SDDownloadQuality()
            self.hdButtonHeight.constant = 54
            let savedQuality = UserDefaults.standard.object(forKey: "DefaultDownloadQuality")
            if savedQuality == nil
            {
                self.buttonDefaultQt.isSelected = false
            }
        }
        else {
            self.hdButtonHeight.constant = 54

            let savedQuality = UserDefaults.standard.object(forKey: "DefaultDownloadQuality")
            if savedQuality == nil
            {
                defaultQuality = "HD"
                self.buttonDefaultQt.isSelected = false
            }
            else {
                defaultQuality = savedQuality as! String
                self.buttonDefaultQt.isSelected = true
                isDefaultQualityAvailable = true
            }

            if defaultQuality == "HD"
            {
                self.HDDownloadQuality()
            }
            else {
                self.SDDownloadQuality()
            }
        }
    }
    
    func configureView(){
        
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.8)

//        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(didTapView(_:)))
//        self.view.addGestureRecognizer(tapGestureRecognizer)

      }

      // MARK: - Actions

      @IBAction func didTapView(_ sender: UITapGestureRecognizer) {
          print("did tap view", sender)
          var touchViewBgView = false
          for subview in self.view.subviews as [UIView] {
              if subview == self.bgView {
                  touchViewBgView = true
              }
          }
          if touchViewBgView == false {
              self.delegate?.dismissDownloadSettingPop()
              self.dismiss(animated: false, completion: nil)
          }
          
      }
    
   
    private func SDDownloadQuality () {
        buttonSelectHD.backgroundColor = UIColor.colorWithHexString(hexStr: "#5B5B5B")
        buttonSelectHD.tintColor = UIColor.colorWithHexString(hexStr: "#DEDEDE")
        buttonSelectSD.backgroundColor = UIColor.colorWithHexString(hexStr: "#2D2D2D")
        buttonSelectSD.tintColor = UIColor.colorWithHexString(hexStr: "#676767")
    }
    private func HDDownloadQuality () {
        buttonSelectSD.backgroundColor = UIColor.colorWithHexString(hexStr: "#5B5B5B")
        buttonSelectSD.tintColor = UIColor.colorWithHexString(hexStr: "#DEDEDE")
        buttonSelectHD.backgroundColor = UIColor.colorWithHexString(hexStr: "#2D2D2D")
        buttonSelectHD.tintColor = UIColor.colorWithHexString(hexStr: "#676767")
    }
    
    @objc func dismissView(){
        self.dismiss(animated: false, completion: nil)
    }
    
    @IBAction func cancelButton (_ button : UIButton) {
        self.delegate?.dismissDownloadSettingPop()
        self.dismiss(animated: false, completion: nil)
    }
    
    @IBAction func selectDQualityButton (_ button : UIButton) {
        let tag = button.tag
        if tag == 1 {
            self.HDDownloadQuality()
            defaultQuality = "HD"
        }
        else if tag == 2 {
            self.SDDownloadQuality()
            defaultQuality = "SD"
        }
    }
    
    @IBAction func defaultDQualityButton (_ button : UIButton) {
        if button.isSelected {
            button.isSelected = false
            isDefaultQualityAvailable = false
        }
        else {
            button.isSelected = true
            
            isDefaultQualityAvailable = true
        }
    }

    @IBAction func doneButtonAction (_ button : UIButton) {
        if isDefaultQualityAvailable {
            UserDefaults.standard.set(self.defaultQuality, forKey: "DefaultDownloadQuality")
        }
     
        self.delegate?.selectedDownloadQuality(selectedOption: defaultQuality)
        self.dismissView()
        
        
    }

}
