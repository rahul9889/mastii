//
//  AboutDetailViewController.swift
//
//  Created by Raju Panwar on 26/9/22.
//

import UIKit
import WebKit

class AboutDetailViewController: UIViewController {

	@IBOutlet var backButton: UIBarButtonItem!
	@IBOutlet var textView: UITextView!
	@IBOutlet var webView: WKWebView!
	
	
	var displayText = ""
	var titleText = ""

	override func viewDidLoad() {
		super.viewDidLoad()
		
		self.webView.uiDelegate = self
		self.webView.navigationDelegate = self
		self.navigationItem.titleView = Utils.navigationTitle(title: titleText)
	}
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		print("displayText - \(displayText)")
		
//		self.textView.text = self.displayText
		self.webView.loadHTMLString(displayText, baseURL: nil)
	}
	
	@IBAction func backButtonPressed(_ barbutton: UIBarButtonItem) {
		
		navigationController?.popViewController(animated: true)
	}
}

extension AboutDetailViewController : WKUIDelegate,WKNavigationDelegate {
	
	func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
		let textSize: Int = 215
		let javascript = "document.getElementsByTagName('body')[0].style.webkitTextSizeAdjust= '\(textSize)%'"
			webView.evaluateJavaScript(javascript) { (response, error) in
				print("test")
			}
	}
}
