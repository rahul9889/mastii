//
//  AboutViewController.swift
//
//  Created by Raju Panwar on 26/9/22.
//

import UIKit
import WebKit
import StoreKit

class AboutViewController: UIViewController {

	@IBOutlet var sideMenuBtn: UIBarButtonItem!
	@IBOutlet var tableView: UITableView!
	@IBOutlet var buttonRate: UIButton!
	@IBOutlet var buttonShare: UIButton!
	@IBOutlet var labelVersion : UILabel!

	override func viewDidLoad() {
		super.viewDidLoad()
		
//		navigationController?.navigationBar.largeContentTitle = "About"
//		sideMenuBtn.target = self.revealViewController()
//		sideMenuBtn.action = #selector(self.revealViewController()?.revealSideMenu)
		self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
		self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
		self.navigationItem.titleView = Utils.navigationTitle(title: "About")
		buttonShare.layer.cornerRadius = 7;
		buttonRate.layer.cornerRadius = 7
		
		DispatchQueue.main.async {
			self.labelVersion.text = "Version \(Bundle.main.appVersionShort)"
		}
	}
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
        if Network.reachability?.status == .unreachable
        {
//            let alert = UIAlertController(title: AppMessages.kNoNetworkTitle, message: AppMessages.kNoNetworkMessage, preferredStyle: UIAlertController.Style.alert)
//            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
//            self.present(alert, animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Login", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "NoNetworkMessagePopUpViewController") as! NoNetworkMessagePopUpViewController
            //vc.modalPresentationStyle = .fullScreen
            vc.viewController = self
                self.present(vc, animated: true)
            return
        }
		ContentRequest.getCategoryList { response in
			
			if let res = response as? ContentResponse {
				
				print("AboutViewController getCategoryList - \(res.cat)")
			}
		}
	}
	
	@IBAction func openTerms() {
		
		if let text = Globals.appInnerConfig?.Form.first?.about.term_of_use.text {
			
			if let detail = self.storyboard?.instantiateViewController(withIdentifier: "AboutDetailViewController") as? AboutDetailViewController {
				detail.displayText = text
				detail.titleText = "Terms of Use"
				self.navigationController?.pushViewController(detail, animated: true)
//				let nav = UINavigationController(rootViewController: detail)
//				present(nav, animated: true) {
//
//				}
			}
		}
//		if let url = URL(string: "https://policies.google.com/terms?hl=en-IN&fg=1") {
//			if (UIApplication.shared.canOpenURL(url)) {
//				UIApplication.shared.open(url, options: [:], completionHandler: {_ in
//
//				})
//			}
//		}
	}
	
	@IBAction func openPolicy() {
		
		if let text = Globals.appInnerConfig?.Form.first?.about.privacy_policy.text {
			
			if let detail = self.storyboard?.instantiateViewController(withIdentifier: "AboutDetailViewController") as? AboutDetailViewController {
				detail.displayText = text
				detail.titleText = "Privacy Policy"
				self.navigationController?.pushViewController(detail, animated: true)
//				let nav = UINavigationController(rootViewController: detail)
//				present(nav, animated: true) {
//
//				}
			}
		}
		
//		if let url = URL(string: "https://policies.google.com/privacy?hl=en-IN&fg=1") {
//			if (UIApplication.shared.canOpenURL(url)) {
//				UIApplication.shared.open(url, options: [:], completionHandler: {_ in
//
//				})
//			}
//		}
	}
	
	@IBAction func rateApp(_ button : UIButton) {

//        if let appId = Bundle.main.infoDictionary?["CFBundleIdentifier"] as? String {
//            let urlStr = "itms-apps://itunes.apple.com/app/" + appId + "?action=write-review"
//            if let url = URL(string: urlStr), UIApplication.shared.canOpenURL(url) {
//                if #available(iOS 10.3, *) {
//                    SKStoreReviewController.requestReview()
//                } else {
//                    UIApplication.shared.openURL(url)
//                }
//            }
//        }
        if let url = URL(string: "https://apps.apple.com/in/app/altt-webseries-movies/id1080276092") {
            UIApplication.shared.open(url)
        }
        
//        if let appId = Bundle.main.infoDictionary?["CFBundleIdentifier"] as? String {
//                let urlStr = "https://itunes.apple.com/app/" + appId + "?action=write-review"
//                if let url = URL(string: urlStr) {
//                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
//                }
//            }
	}
	
	@IBAction func shareApp(_ button : UIButton) {
		
		let fileURL = URL(string: "https://itunes.apple.com/app/idXXXXXXXXX")

		let objectsToShare = [fileURL]
		let activityVC = UIActivityViewController(activityItems: objectsToShare as [Any], applicationActivities: nil)
		if isPad {
			activityVC.popoverPresentationController?.sourceView = button
		}
		self.present(activityVC, animated: true, completion: nil)
	}
}

extension AboutViewController : UITableViewDelegate, UITableViewDataSource {
	
	func numberOfSections(in tableView: UITableView) -> Int {
		return 2
	}
	
	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		return 1
	}
	
	func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
		return 48
	}
	
	func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
		return 10
	}
	
	func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
		return 10
	}
	
	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		let cell = tableView.dequeueReusableCell(withIdentifier: "AboutTableCell", for: indexPath)
		
		cell.tintColor = .white
		cell.layer.cornerRadius = 7
		let image = UIImage(named: "ic_arrow_right")
		let arrow = UIImageView(image: image)
		cell.accessoryView = arrow
		
        if #available(iOS 14.0, *) {
            var config = cell.defaultContentConfiguration()
            config.textProperties.alignment = .natural
            config.textProperties.color = .white
            config.textProperties.font = UIFont.systemFont(ofSize: 16)
            if ( indexPath.section == 0) {
                config.text = "Terms of Use"
            }
            else if ( indexPath.section == 1) {
                config.text = "Privacy Policy"
            }
            cell.contentConfiguration = config
        } else {
            // Fallback on earlier versions
            if ( indexPath.section == 0) {
                cell.textLabel?.text = "Terms of Use"
            }
            else if ( indexPath.section == 1) {
                cell.textLabel?.text = "Privacy Policy"
            }
        }
		
		
		
		return cell
	}
	
	func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		tableView.deselectRow(at: indexPath, animated: true)
		
		if ( indexPath.section == 0) {
			openTerms()
		}
		else if ( indexPath.section == 1) {
			openPolicy()
		}
	}
}
