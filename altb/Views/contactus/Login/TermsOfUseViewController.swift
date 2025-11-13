//
//  TermsOfUseViewController.swift
//  altb
//
//  Created by Shubhasheesh Patel on 03/11/22.
//

import UIKit
import WebKit

class TermsOfUseViewController: UIViewController {
    @IBOutlet weak var webView: WKWebView!
    
    @IBOutlet weak var termsLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
//        let web_url = URL(string:"https://www.altbalaji.com/termsofUse")!
//        let web_request = URLRequest(url: web_url)
//        webView.load(web_request)
        webView.navigationDelegate = self
        getTermsOfUse()
        self.navigationController?.navigationBar.isHidden = true
//        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
//        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
//        self.navigationItem.titleView = Utils.navigationTitle(title: "Terms of Use")
       // backButton.isHidden = true
    }
    

    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func getTermsOfUse() {
                      DispatchQueue.main.async {
                      let headerString = "<head><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=0.8, minimum-scale=0.8, user-scalable=no'></head>"
                     self.webView.loadHTMLString(headerString + (Globals.appInnerConfig?.Form.first?.about.term_of_use.text ?? "") ?? "", baseURL: nil)
                    
                    }
        
    }
          
}
extension TermsOfUseViewController : WKUIDelegate,WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        let textSize: Int = 115
        let javascript = "document.getElementsByTagName('body')[0].style.webkitTextSizeAdjust= '\(textSize)%'"
            webView.evaluateJavaScript(javascript) { (response, error) in
                print("test")
            }
    }
}
