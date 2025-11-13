//
//  PrivacyPolicyViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 03/11/22.
//

import UIKit
import WebKit

class PrivacyPolicyViewController: UIViewController {
    @IBOutlet weak var webView: WKWebView!
    
    
    @IBOutlet weak var privacyLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        
//        let web_url = URL(string:"https://www.altbalaji.com/privacy-policy")!
//        let web_request = URLRequest(url: web_url)
//        webView.load(web_request)
        webView.navigationDelegate = self
        getPrivacyPolicy()
//        backButton.isHidden = truena
        self.navigationController?.navigationBar.isHidden = true
        
//        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
//        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
//        self.navigationItem.titleView = Utils.navigationTitle(title: "Privacy Policy")
    }
    

    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)

    }
    func getPrivacyPolicy() {
        DispatchQueue.main.async {
            let headerString = "<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=0.8, minimum-scale=0.8, user-scalable=no'></header>"
            
            self.webView.loadHTMLString(headerString + (Globals.appInnerConfig?.Form.first?.about.privacy_policy.text ?? "") ?? "", baseURL: nil)
        }
    }
}

extension PrivacyPolicyViewController : WKUIDelegate,WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        let textSize: Int = 115
        let javascript = "document.getElementsByTagName('body')[0].style.webkitTextSizeAdjust= '\(textSize)%'"
            webView.evaluateJavaScript(javascript) { (response, error) in
                print("test")
            }
    }
}
