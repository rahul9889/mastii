//
//  FAQViewController.swift
//  altb
//
//  Created by Gaurav Tiwari on 05/05/23.
//

import UIKit
import PhotosUI

class FAQViewController: UIViewController {
    
    @IBOutlet weak var viewFAQs: UIView!
    @IBOutlet weak var viewContactUs: UIView!
    @IBOutlet weak var tableViewFAQ: UITableView!
    @IBOutlet weak var sideMenuBtn: UIBarButtonItem!
    @IBOutlet weak var topMenuBG: UIView!
    
    @IBOutlet weak var bgSelectQuery: UIView!
    @IBOutlet weak var bgPaymentMode: UIView!
    @IBOutlet weak var buttonSelectQuery: UIButton!
    @IBOutlet weak var buttonPaymentMode: UIButton!
    
    @IBOutlet weak var buttonAttach: UIButton!
    @IBOutlet weak var buttonSubmit: UIButton!
    @IBOutlet weak var textViewQuestion: UITextView!
    @IBOutlet weak var labelStartTyping: UILabel!
    @IBOutlet weak var labelCharacterCount: UILabel!
    @IBOutlet weak var labelQuestion: UILabel!
    @IBOutlet weak var labelDisclaimer: UILabel!
    
    @IBOutlet weak var contactUsBottomConstraints : NSLayoutConstraint!
    @IBOutlet weak var imageAttachedHeightConstraints : NSLayoutConstraint!

    
    var selectedImages = [UIImage]()
    var selectedImageUrl : URL?
    var imagePicker = UIImagePickerController()
        
    let dropDown = DropDown()
    
    var fAQConfig = [FAQConfig?]()
    var expendedIndicies = Array<Int>()
    
    private var paymentMode = ""
    private var queryType = ""
    private var question = ""
//    private var paymentMode = ""
    
    let codeSegmented = CustomSegmentedControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.navigationBar.topItem?.backButtonTitle = ""
        self.navigationController?.navigationBar.tintColor = UIColor(hex: 0xF2F2F2)
        self.navigationItem.titleView = Utils.navigationTitle(title: "Contact Us")
        
        buttonAttach.layer.cornerRadius = 7
        buttonSubmit.layer.cornerRadius = 7
        textViewQuestion.layer.cornerRadius = 10
        bgSelectQuery.layer.cornerRadius = 7
        bgPaymentMode.layer.cornerRadius = 7
        
        imageAttachedHeightConstraints.constant = 0
        
        viewFAQs.isHidden = false
        viewContactUs.isHidden = true
        view.bringSubviewToFront(viewFAQs)
        
        
        codeSegmented.backgroundColor = .clear
        codeSegmented.delegate = self
        topMenuBG.addSubview(codeSegmented)
        DispatchQueue.main.async {
            self.codeSegmented.frame = CGRect(x: 0, y: 0, width: self.topMenuBG.frame.width, height: self.topMenuBG.frame.height - 2)
            
            self.codeSegmented.setButtonTitles(buttonTitles: ["FAQS","Contact Us"])
        }
        
        tableViewFAQ.register(UINib(nibName: "FAQTableViewCell", bundle: nil), forCellReuseIdentifier: "FAQTableViewCell")
        
        DispatchQueue.main.async {
            
            if let config = Globals.appConfig?.Form.first?.contactus {
                
                self.buttonAttach.setTitle(config.other.attach_screenshot.placeholder, for: .normal)
                self.labelQuestion.text = config.other.question.placeholder
                self.labelDisclaimer.text = config.other.disclaimer.text
                
                self.buttonPaymentMode.setTitle(config.payment_subscription.payment_dropdown.placeholder, for: .normal)
                
                self.buttonSelectQuery.setTitle(config.payment_subscription.query_dropdown.placeholder, for: .normal)
            }
        }
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.prepareFAQList()
    }
    
    @IBAction func selectQuery(_ button : UIButton) {
        if Globals.isloggedIn == false
        {
            Utils.showMessagePop(message: "", type: 0)
            
            return
        }
        self.view.endEditing(true)
//        let list = [
//            "Not able to login",
//            "My credentials are not working",
//            "I am not able to subscribe my account",
//            "My balance is deducted but subscription is failed.",
//            "Not able to upgrade."
//        ]
        if let config = Globals.appConfig?.Form.first?.contactus {
            let list = config.payment_subscription.query_dropdown.dropdown.values.map{$0.text}
            displayDropDown(options: list, buttonView: buttonSelectQuery, paymentMode: false)
        }
    }
    
    @IBAction func selectPaymentMode(_ button : UIButton) {
        
        if Globals.isloggedIn == false
        {
            Utils.showMessagePop(message: "", type: 0)
            
            return
        }
        self.view.endEditing(true)
//        let list = [
//            "UPI",
//            "Net banking",
//            "Debit card",
//            "Credit card",
//            "Amazon pay"
//        ]
        if let config = Globals.appConfig?.Form.first?.contactus {
            let list = config.payment_subscription.payment_dropdown.dropdown.values.map{$0.text}
            displayDropDown(options: list, buttonView: buttonPaymentMode, paymentMode: true)
        }
    }
    
    func displayDropDown(options: Array<String>, buttonView : UIButton, paymentMode: Bool) {
        
        dropDown.dataSource = options
        dropDown.anchorView = buttonView // UIView or UIBarButtonItem
        dropDown.topOffset = CGPoint(x: 0, y:(buttonView.bounds.height))
        dropDown.bottomOffset = CGPoint(x: 0, y:(buttonView.bounds.height + 2))
        dropDown.width = buttonView.bounds.width
        
        dropDown.backgroundColor = .darkGray
        dropDown.textColor = .white
        dropDown.dimmedBackgroundColor = UIColor(white: 0, alpha: 0.5)

        
        dropDown.selectionAction = { (index: Int, item: String) in
          print("Selected item: \(item) at index: \(index)")
            
            buttonView.setTitle(item, for: .normal)
            if ( paymentMode ) {
                self.paymentMode = item
            }
            else {
                self.queryType = item
            }
        }
        dropDown.show()
    }
    
    
    @IBAction func attachScreenshot(_ button : UIButton) {
        if Globals.isloggedIn == false
        {
            Utils.showMessagePop(message: "", type: 0)
            
            return
        }
        self.view.endEditing(true)
        PHPhotoLibrary.requestAuthorization { (status) in
            if (status == .authorized) {
                DispatchQueue.main.async {
                    self.setPicture()
                }
            }
            else {
                
            }
        }
    }
    
    @IBAction func submitContactUs(_ button : UIButton) {
        if Globals.isloggedIn == false
        {
            Utils.showMessagePop(message: "", type: 0)
            
            return
        }
        
        self.view.endEditing(true)
        
        var base64String = [String]()
        for image in self.selectedImages {
            if let data = image.jpegData(compressionQuality: 0.5) {
                
                base64String.append(data.base64EncodedString(options: .lineLength64Characters))
            }
        }
        
        question = textViewQuestion.text
        if ( self.question.isEmpty || self.paymentMode.isEmpty || self.queryType.isEmpty ) {
            Utils.showAlert(message: "Select your queries.", completion: nil)
        }
        else {
        if let user = Globals.loggedInUser {
            
            DispatchQueue.global().async {
                
                Utils.sendFreshDestSupport(email: user.email, query: self.queryType, subQuery: self.paymentMode, desc: self.question, file: self.selectedImageUrl?.absoluteString ?? "")
                
                HomeRequest().sendContactUs(payment_mode: self.paymentMode, query_type: self.queryType, question: self.question, email: user.email, uid: "\(user.id)", pic: base64String) { (bool, error) in
                    
                    if let e = error {
                        Utils.showAlert(message: e, completion: nil)
                    }
                    else if ( bool ) {
                        
                        Utils.showMessagePop(message: "Feedback submitted successfully", type: 2)
                        if let config = Globals.appConfig?.Form.first?.contactus {
                            
                            DispatchQueue.main.async {
                                
                                self.buttonPaymentMode.setTitle(config.payment_subscription.payment_dropdown.placeholder, for: .normal)
                                
                                self.buttonSelectQuery.setTitle(config.payment_subscription.query_dropdown.placeholder, for: .normal)
                                self.selectedImages = [UIImage]()
                                self.imageAttachedHeightConstraints.constant = 0
                                self.labelCharacterCount.text = "0 / 600"
                                self.labelStartTyping.text = "Start to write"
                                self.textViewQuestion.text = ""
                                self.paymentMode = ""
                                self.queryType = ""
                                self.question = ""
                            }
                        }
                    }
             }
            }
        }
        }
    }
    
    func prepareFAQList() {
        
        if let faq = Globals.appInnerConfig?.Form.first?.faq {
            if faq != nil {
                fAQConfig = faq
                DispatchQueue.main.async {
                    self.tableViewFAQ.reloadData()
                }
            }
        }
    }
}

extension FAQViewController: UITextViewDelegate {
    
    func textViewDidChange(_ textView: UITextView) {
//        if ( textView.text.count > 0) {
//            labelStartTyping.text = ""
//        }
//        else {
//            labelStartTyping.text = "Start to write"
//        }
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        if Globals.isloggedIn == false
        {
            self.view.endEditing(true)
            Utils.showMessagePop(message: "", type: 0)
            
            return
        }
        labelStartTyping.text = ""
        UIView.animate(withDuration: 0.35) {
            self.contactUsBottomConstraints.constant = 230
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if ( textView.text.count == 0) {
            labelStartTyping.text = "Start to write"
        }
        UIView.animate(withDuration: 0.35) {
            self.contactUsBottomConstraints.constant = 10
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
//        if text.contains(UIPasteboard.general.string ?? "") {
//            return false
//        }
        if ( (textView.text.count + text.count ) > 600) {
               return false
           }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.labelCharacterCount.text = "\( textView.text.count ) / 600"
            self.question = textView.text
        }
//        labelCharacterCount.text = "\( textView.text.count + text.count ) / 600"
        return true
    }
    
    @IBAction func hideKeyboard() {
        self.view.endEditing(true)
    }
}

extension FAQViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate, PHPickerViewControllerDelegate {

    func setPicture() {
        
        if UIImagePickerController.isSourceTypeAvailable(.photoLibrary){
            var config = PHPickerConfiguration()
            
            if let appConfig = Globals.appConfig?.Form.first?.contactus.payment_subscription.attach_screenshot {
                //print ("no_of_attachment : \(appConfig.no_of_attachment)")
                config.selectionLimit = appConfig.no_of_attachment
            }
            else {
                config.selectionLimit = 1
            }
            config.filter = PHPickerFilter.images

            let barApperance = UINavigationBar.appearance()
            barApperance.tintColor = .systemBlue
//            let pickerViewController = PHPickerViewController(configuration: config)
//            pickerViewController.delegate = self
//            self.present(pickerViewController, animated: true, completion: nil)
            let imagepicker = UIImagePickerController()
            imagepicker.delegate = self
            self.present(imagepicker, animated: true)
        }
        
        
        /*if UIImagePickerController.isSourceTypeAvailable(.photoLibrary){
            imagePicker.delegate = self
            imagePicker.sourceType = .photoLibrary
            imagePicker.allowsEditing = false
            imagePicker.navigationBar.isTranslucent = false
            //imagePicker.navigationBar.barTintColor = UIColor.black


            let barApperance = UINavigationBar.appearance()
            barApperance.tintColor = .systemBlue

            present(imagePicker, animated: true, completion: nil)
        }*/
    }
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
       picker.dismiss(animated: true, completion: nil)
       
       for result in results {
           
          result.itemProvider.loadObject(ofClass: UIImage.self, completionHandler: { (object, error) in
             if let image = object as? UIImage {
                 self.selectedImages.append(image)
                 
                 print("Selected image: \(self.selectedImages.count)")
                 DispatchQueue.main.async {
                     self.imageAttachedHeightConstraints.constant = 15
                 }
             }
          })
       }
        
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        if let img = info[.originalImage] as? UIImage {
            
            self.selectedImages.append(img)
            DispatchQueue.main.async {
                self.imageAttachedHeightConstraints.constant = 15
            }
            if let imageURL = info[.imageURL] as? URL {

                selectedImageUrl = imageURL
                print("didFinishPickingMediaWithInfo - \(selectedImageUrl)")
                }
        }
       
        picker.dismiss(animated: true, completion: nil)
    }

}

extension FAQViewController : CustomSegmentedControlDelegate {
    func change(to index: Int) {
        print("Next index is - \(index)")
        if (index == 0) {            // FAQs
            viewFAQs.isHidden = false
            viewContactUs.isHidden = true
            view.bringSubviewToFront(viewFAQs)
        }
        else if ( index == 1) {        // Contact Us
            
            viewFAQs.isHidden = true
            viewContactUs.isHidden = false
            view.bringSubviewToFront(viewContactUs)
        }
    }
}

extension FAQViewController : UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return fAQConfig.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
            if let cell = tableView.dequeueReusableCell(withIdentifier: "FAQTableViewCell", for: indexPath) as? FAQTableViewCell {
                
                let item = fAQConfig[indexPath.section]
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.textProperties.alignment = .natural
                    config.textProperties.color = .white
                    config.textProperties.font = UIFont.systemFont(ofSize: 16)
                } else {
                    // Fallback on earlier versions
                }
                
                cell.lblFaqTitle.text = item?.type
                
                cell.imgFAQ.setImageWithURLAlamofire(item?.ios, placeholderImageName: "")
                
                //cell.labelDetail.text = item.answer
//                if (expendedIndicies.contains(indexPath.section)) {
//                    cell.detailView.isHidden = false
//                }
//                else {
//                    cell.detailView.isHidden = true
//                }
//                if ( cell.detailView.isHidden ) {
//                    cell.arrowDetail.image = UIImage(named: "ic_arrow_down")
//                }
//                else {
//                    cell.arrowDetail.image = UIImage(named: "ic_arrow_up")
//                }
                
                return cell
            }
            else {
                let cell = UITableViewCell(style: .default, reuseIdentifier: "FAQTableViewCell")
                if #available(iOS 14.0, *) {
                    var config = cell.defaultContentConfiguration()
                    config.text = "item.title : no item"
                    cell.contentConfiguration = config
                } else {
                    // Fallback on earlier versions
                    cell.textLabel?.text = "item.title : no item"
                }

                return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        
//        if ( expendedIndexPath == indexPath) {
//            expendedIndexPath = IndexPath(row: 0, section: -1)
//        }
//        else {
//            self.expendedIndexPath = indexPath
//        }
//        let indexSet = IndexSet(integersIn: 0..<tableView.numberOfSections)
//        tableViewFAQ.reloadSections(indexSet, with: .automatic)
        
//        if ( expendedIndicies.contains(indexPath.section)) {
//            if let index = expendedIndicies.firstIndex(of: indexPath.section) {
//                expendedIndicies.remove(at: index)
//            }
//        }
//        else {
//            expendedIndicies.append(indexPath.section)
//        }
        tableView.reloadSections(IndexSet(integer: indexPath.section), with: .automatic)
    }
}

