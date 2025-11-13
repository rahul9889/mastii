//
//  SubscriptionTableViewCell.swift
//  altb
//
//  Created by Shubhasheesh Patel on 03/10/22.
//

import UIKit

class SubscriptionTableViewCell: UITableViewCell {
    
    @IBOutlet weak var totalAmountLbl: UILabel!
    @IBOutlet weak var perMonthLbl: UILabel!
    @IBOutlet weak var totalMonthLbl: UILabel!
    @IBOutlet weak var subscribeNowButton: UIButton!
    @IBOutlet weak var descriptionLbl: UILabel!
    @IBOutlet weak var mainBGView: UIView!
    @IBOutlet weak var separatorLbl: UILabel!
    @IBOutlet weak var collapseButton: UIButton!
    @IBOutlet weak var currencyLbl: UILabel!
    @IBOutlet weak var detailBGView: UIView!
    @IBOutlet weak var recomandedHeight: NSLayoutConstraint!
    @IBOutlet weak var recomandedView: UIView!
    @IBOutlet weak var recommendedImage: UIImageView!
    @IBOutlet weak var recommendedLabel: UILabel!
    var labelStrings = [String]()
    
    @IBOutlet weak var termsbtn: UIButton!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var stackView: UIStackView!
    var cellIndex = 0
    
    @IBOutlet weak var subscriptionValidLabel: UILabel!
    @IBOutlet weak var textViewHeight: NSLayoutConstraint!
    @IBOutlet weak var subscribeBtnHeight: NSLayoutConstraint!
    
    
    @IBOutlet weak var boundryColor1: UILabel!
    @IBOutlet weak var boundryColor2: UILabel!
    @IBOutlet weak var boundryColor3: UILabel!
    @IBOutlet weak var boundryColor4: UILabel!
    @IBOutlet weak var boundryColor5: UILabel!
    
   
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        textViewHeight.constant = 0
        subscribeBtnHeight.constant = 0
        detailBGView.isHidden = true
        let attributes: [NSAttributedString.Key: Any] = [.underlineStyle: NSUnderlineStyle.single.rawValue,.font: UIFont.boldSystemFont(ofSize: 12)]
        let attributedTitle = NSAttributedString(string: "Terms & Conditions", attributes: attributes)
        termsbtn.setAttributedTitle(attributedTitle, for: .normal)
        
        textView.showsVerticalScrollIndicator = false
        textView.bounces = false
        detailBGView.layer.borderWidth = 2
        detailBGView.layer.borderColor = UIColor(named: "button_yellow")?.cgColor
//        mainBGView.layer.borderWidth = 2
//        mainBGView.layer.borderColor = UIColor(named: "button_yellow")?.cgColor
        recommendedLabel.layer.borderWidth = 2
        recommendedLabel.layer.cornerRadius = 8
        recommendedLabel.layer.borderColor = UIColor.lightGray.cgColor
        let array = [1, 2, 3, 4, 5] // Replace with your array
        subscribeNowButton.layer.cornerRadius = 5
        

    }
    override func prepareForReuse() {
        super.prepareForReuse()
        // Reset any UI elements or properties here
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    @IBAction func tremsBtnAction(_ sender: Any) {
        
    }
    
    func configureCellData(model : Package_list) {
        currencyLbl.text = model.s_package?.p_currency
            
            // Check if discount_val is empty and treat it as zero
            let discountValString = model.s_package?.discount_val?.isEmpty ?? true ? "0.0" : model.s_package?.discount_val
            
            if let discountedValue: Float = Float(discountValString ?? "0.0") {
                if discountedValue > 0.0 {
                    totalAmountLbl.text = model.s_package?.discounted_price ?? ""
                } else {
                    totalAmountLbl.text = model.s_package?.p_price ?? ""
                }
            }
            
            totalMonthLbl.text = "\(model.s_package?.period_interval ?? "") \(model.s_package?.period ?? "")"
            
            if let discountedValue: Float = Float(discountValString ?? "0.0") {
                if discountedValue > 0.0 {
                    if let priceString = model.s_package?.discounted_price,
                       let intervalString = model.s_package?.period_interval,
                       let price = Double(priceString),
                       let interval = Int(intervalString) {
                        if interval != 0 {
                            let result = price / Double(interval)
                            print("\(result)")
                            let formattedResult = String(format: "%.2f", result)
                            perMonthLbl.text = "@\(model.s_package?.p_currency ?? "")\(formattedResult)/\(model.s_package?.period ?? "")"
                        }
                    }
                } else {
                    if let priceString = model.s_package?.p_price,
                       let intervalString = model.s_package?.period_interval,
                       let price = Double(priceString),
                       let interval = Int(intervalString) {
                        if interval != 0 {
                            let result = price / Double(interval)
                            print("\(result)")
                            let formattedResult = String(format: "%.2f", result)
                            perMonthLbl.text = "@\(model.s_package?.p_currency ?? "")\(formattedResult)/\(model.s_package?.period ?? "")"
                        }
                    }
                }
            
            
        }else {
        }
       // perMonthLbl.text = "@\(model.s_package?.p_currency ?? "")\(model.s_package?.p_price ?? "")/\(model.s_package?.period ?? "")"
//        recommendedLabel.text = model.s_package?.p_name
        print(model.s_package?.p_name)
        if model.s_package?.p_name == "1 Year"{
            recommendedLabel.text = "Yearly Plan"
        }else if model.s_package?.p_name == "6 Month"{
            recommendedLabel.text = "Half Yearly Plan"
        }else if model.s_package?.p_name == "3 Month"{
            recommendedLabel.text = "Quarterly Plan"
        }else if model.s_package?.p_name == "1 Month"{
            recommendedLabel.text = "Monthly Plan"
        }else if model.s_package?.p_name == "1 Year  - Pack"{
            recommendedLabel.text = "Yearly Plan"
        }else if model.s_package?.p_name == "6 Month - Pack"{
            recommendedLabel.text = "Half Yearly Plan"
        }else if model.s_package?.p_name == "3 Month - Pack"{
            recommendedLabel.text = "Quarterly Plan"
        }else if model.s_package?.p_name == "1 Month - Pack"{
            recommendedLabel.text = "Monthly Plan"
        }else{
            recommendedLabel.text = model.s_package?.p_name
            print(model.s_package?.p_name)
        }
        self.labelStrings = [String]()
        self.labelStrings = self.extractListItems(from: model.s_package?.description ?? "")
        print("Count: ", self.labelStrings.count)
        self.textView.font = UIFont.systemFont(ofSize: 20.0)
        print("Details: ", model.s_package?.description)
//        self.textView.attributedText = model.s_package?.description?.htmlToAttributedString
////        adjustUITextViewHeight(arg: self.textView)
//        self.textView.isEditable = false
//        self.textView.isSelectable = false
        
        // Convert the HTML description to NSAttributedString
         if let htmlDescription = model.s_package?.description?.htmlToAttributedString {
             // Create an NSMutableAttributedString to combine content
             let combinedAttributedString = NSMutableAttributedString()
             
             // Append the HTML description
             combinedAttributedString.append(htmlDescription)
             
             let subsinterval = (model.s_package?.period_interval!)! + " " + model.s_subscription_validity!
             
             // Append additional static text
             let staticText = "Payments will be charged by iTunes at confirmation of purchase. Subscription automatically renews unless auto renew is trurned off at least 24 hours before end. Subscription may be managed by the user and auto renews ,  and can be cancel from active subscription.Subscription renewal tenure is mention on the on given pacakage" /*+ "  Subscription Validity : " + subsinterval*/
             let staticAttributedString = NSAttributedString(string: staticText)
             combinedAttributedString.append(staticAttributedString)
             
             // Set the combined attributed string to the text view
             self.textView.attributedText = combinedAttributedString
         } else {
             self.textView.text = "Description not available."
         }
         
         // Configure the text view
         self.textView.isEditable = false
         self.textView.isSelectable = false
     
        detailBGView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        
        if model.s_package?.recommend == "1" {
            recommendedImage.isHidden = false
            recomandedView.backgroundColor = .clear
        }else{
            recommendedImage.isHidden = true
            recomandedView.backgroundColor = .clear//UIColor(named: "button_yellow")//.lightGray
        }
        
        if model.isSelected {
            separatorLbl.isHidden = false
            detailBGView.isHidden = true
            //collapseButton.setImage(UIImage(named: "ic_arrow_up"), for: .normal)
//            mainBGView.backgroundColor = UIColor( red: CGFloat(255/255.0), green: CGFloat(255/255.0), blue: CGFloat(255/255.0), alpha: CGFloat(1.0))
            mainBGView.backgroundColor = .black
            mainBGView.layer.cornerRadius = 0
            recomandedView.layer.cornerRadius = 8
            recomandedView.layer.maskedCorners = [.layerMaxXMinYCorner,.layerMinXMinYCorner]
            recommendedImage.layer.cornerRadius = 0
            
            if cellIndex == 0 {
//                recommendedImage.isHidden = false
//                recomandedView.backgroundColor = .clear
//                mainBGView.layer.cornerRadius = 0
//                recomandedView.layer.cornerRadius = 8
//                recomandedView.layer.maskedCorners = [.layerMaxXMinYCorner,.layerMinXMinYCorner]
//                recommendedImage.layer.cornerRadius = 0
            }else if cellIndex == 1{
//                recommendedImage.isHidden = true
//                recomandedView.backgroundColor = .lightGray
//                recommendedImage.layer.cornerRadius = 0
//                recomandedView.layer.cornerRadius = 8
//                recomandedView.layer.maskedCorners = [.layerMaxXMinYCorner,.layerMinXMinYCorner]
//                mainBGView.layer.cornerRadius = 0
            }else if cellIndex == 2{
//                recommendedImage.isHidden = true
//                recomandedView.backgroundColor = .lightGray
//                recommendedImage.layer.cornerRadius = 0
//                recomandedView.layer.cornerRadius = 8
//                recomandedView.layer.maskedCorners = [.layerMaxXMinYCorner,.layerMinXMinYCorner]
//                mainBGView.layer.cornerRadius = 0
            }else{
//                recommendedImage.isHidden = false
//                recomandedView.backgroundColor = .clear
            }
        }else {
            separatorLbl.isHidden = true
            detailBGView.isHidden = true
           // collapseButton.setImage(UIImage(named: "ic_arrow_down"), for: .normal)
           // mainBGView.backgroundColor = UIColor( red: CGFloat(222/255.0), green: CGFloat(222/255.0), blue: CGFloat(222/255.0), alpha: CGFloat(1.0) )
            mainBGView.backgroundColor = .black
            recomandedView.layer.maskedCorners = [.layerMaxXMinYCorner,.layerMinXMinYCorner]
            mainBGView.layer.maskedCorners = [.layerMaxXMaxYCorner,.layerMinXMaxYCorner]
            mainBGView.layer.cornerRadius = 8
            recomandedView.layer.cornerRadius = 8
            
            if cellIndex == 0 {
//                recommendedImage.isHidden = false
//                recomandedView.backgroundColor = .clear
//                mainBGView.layer.cornerRadius = 8
//                recomandedView.layer.cornerRadius = 8
//                recomandedView.layer.maskedCorners = [.layerMaxXMinYCorner,.layerMinXMinYCorner]
//                mainBGView.layer.maskedCorners = [.layerMaxXMaxYCorner,.layerMinXMaxYCorner]
            }else if cellIndex == 1{
//                recommendedImage.isHidden = true
//                recomandedView.backgroundColor = .lightGray
//                mainBGView.layer.cornerRadius = 8
//                recomandedView.layer.cornerRadius = 8
//                recomandedView.layer.maskedCorners = [.layerMaxXMinYCorner,.layerMinXMinYCorner]
//                mainBGView.layer.maskedCorners = [.layerMaxXMaxYCorner,.layerMinXMaxYCorner]
            }else if cellIndex == 2 {
//                recommendedImage.isHidden = true
//                recomandedView.backgroundColor = .lightGray
//                mainBGView.layer.cornerRadius = 8
//                recomandedView.layer.cornerRadius = 8
//                recomandedView.layer.maskedCorners = [.layerMaxXMinYCorner,.layerMinXMinYCorner]
//                mainBGView.layer.maskedCorners = [.layerMaxXMaxYCorner,.layerMinXMaxYCorner]
            }else{
//                recommendedImage.isHidden = false
//                recomandedView.backgroundColor = .clear
            }
        }
    }
    
    func adjustUITextViewHeight(arg : UITextView) {
        arg.translatesAutoresizingMaskIntoConstraints = true
        arg.sizeToFit()
        arg.isScrollEnabled = false
    }
    
    func extractListItems(from string: String) -> [String] {
        do {
            let regex = try NSRegularExpression(pattern: "<li>(.*?)</li>", options: [])
            let nsString = string as NSString
            let results = regex.matches(in: string, options: [], range: NSRange(location: 0, length: nsString.length))
            
            return results.map {
                nsString.substring(with: $0.range(at: 1))
            }
        } catch let error {
            print("Invalid regex pattern: \(error.localizedDescription)")
            return []
            
        }
        
//        let htmlString = "<ul>\r\n\t<li>Watch first episode free</li>\r\n\t<li>without ad</li>\r\n\t<li>3 device on card</li>\r\n\t<li>Watch first episode free</li>\r\n\t<li>Watch first episode free</li>\r\n</ul>\r\n"
//
//        let listItems = extractListItems(from: htmlString)
//        print(listItems)
//        labelStrings = listItems
    }
}

extension String {
    var htmlToAttributedString: NSAttributedString? {
        guard let data = data(using: .utf8) else { return nil }
        do {
            return try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding:String.Encoding.utf8.rawValue], documentAttributes: nil)
        } catch {
            return nil
        }
    }
    var htmlToString: String {
        return htmlToAttributedString?.string ?? ""
    }
}


