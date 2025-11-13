//
//  SearchFilterViewController.swift
//  altb
//
//  Created by Rajeev on 21/12/22.
//

import UIKit

class SearchFilterViewController: UIViewController {
	
	@IBOutlet weak var buttonYear : UIButton!
	@IBOutlet weak var buttonGenre : UIButton!
	@IBOutlet weak var buttonLanguage : UIButton!
	@IBOutlet weak var buttonCategory : UIButton!
    let dropDown = DropDown()

	var titleText = ""
	var filterDelegate : SearchViewController?
	var languages = Array<String?>()
	var years = Array<String?>()
	var categories = Array<String>()
	var genres = Array<String>()
	
    private var year = ""
    private var genre = ""
    private var category = ""
    private var langauage = ""
    
    var previousFilter : (String, String, String, String)?


    override func viewDidLoad() {
        super.viewDidLoad()
		self.navigationItem.titleView = Utils.navigationTitle(title: titleText)
        self.navigationItem.setHidesBackButton(true, animated: true)
        
        self.setValues()
        
    }
    
    func setValues () {
//        self.year = ""
//        self.genre = ""
//        self.langauage = ""
//        self.category = ""
        
        if self.previousFilter != nil {
            if !self.previousFilter!.0.isEmpty
            {
                self.year = self.previousFilter!.0
                self.buttonYear.setTitle(self.year, for: .normal)
            }
            else {
                self.buttonYear.setTitle("Select", for: .normal)
            }
            if !self.previousFilter!.1.isEmpty
            {
                self.genre = self.previousFilter!.1
                self.buttonGenre.setTitle(self.genre, for: .normal)
            }
            else {
                self.buttonGenre.setTitle("Select", for: .normal)
            }
            
            if !self.previousFilter!.2.isEmpty
            {
                self.langauage = self.previousFilter!.2
                self.buttonLanguage.setTitle(self.langauage, for: .normal)
            }
            else {
                self.buttonLanguage.setTitle("Select", for: .normal)
            }
            
            if !self.previousFilter!.3.isEmpty
            {
                self.category = self.previousFilter!.3
                self.buttonCategory.setTitle(self.category, for: .normal)
            }
            else {
                self.buttonCategory.setTitle("Select", for: .normal)
            }
        }
        else {
            self.buttonYear.setTitle("Select", for: .normal)
            self.buttonGenre.setTitle("Select", for: .normal)
            self.buttonLanguage.setTitle("Select", for: .normal)
            self.buttonCategory.setTitle("Select", for: .normal)
        }
    }
    func displayDropDown(options: Array<String?>, buttonView : UIButton) {
        let array1 = options.filter { content in
            (content ?? "").count > 0 && content != nil
        }
        var array2 = Array<String>()
        
        for i in 0..<array1.count {
            array2.append(array1[i] ?? "")
        }
        
        if array2.isEmpty {
            // Show "No data" in the button if array2 is empty
            buttonView.setTitle("No data", for: .normal)
            return
        }
        
        dropDown.dataSource = array2.sorted(by: >)
        dropDown.anchorView = buttonView // UIView or UIBarButtonItem
        dropDown.topOffset = CGPoint(x: 0, y:(buttonView.bounds.height))
        dropDown.bottomOffset = CGPoint(x: 0, y:(buttonView.bounds.height + 2))
        dropDown.width = buttonView.bounds.width
        dropDown.cellHeight = 35

        dropDown.backgroundColor = .darkGray
        dropDown.textColor = .white
        dropDown.dimmedBackgroundColor = UIColor(white: 0, alpha: 0.5)

        
        dropDown.selectionAction = { (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            
            buttonView.setTitle(item, for: .normal)
            //self.queryType = item
            switch buttonView {
            case self.buttonYear:
                self.year = item
            case self.buttonGenre:
                self.genre = item
            case self.buttonLanguage:
                self.langauage = item
            case self.buttonCategory:
                self.category = item
            default:
                print("No valid options")
            }
        }
        dropDown.show()
    }

    @IBAction func cancelButtonPressed(_ button : UIBarButtonItem) {

        if isPad {
            self.dismissMe(animated: true)
        }
        else
        {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    @IBAction func yearSelectionButtonPressed(_ button : UIButton) {

        displayDropDown(options: years, buttonView: button)
    }
    
    @IBAction func genreSelectionButtonPressed(_ button : UIButton) {

        displayDropDown(options: genres, buttonView: button)
    }
    
    @IBAction func languageSelectionButtonPressed(_ button : UIButton) {

		displayDropDown(options: languages, buttonView: button)
    }
    
    @IBAction func categorySelectionButtonPressed(_ button : UIButton) {

        displayDropDown(options: categories, buttonView: button)
    }
	
	@IBAction func resetOptions(_ button : UIButton?) {
		
		self.year = ""
		self.genre = ""
		self.langauage = ""
		self.category = ""
		
        self.buttonYear.setTitle("Select", for: .normal)
        self.buttonGenre.setTitle("Select", for: .normal)
        self.buttonLanguage.setTitle("Select", for: .normal)
        self.buttonCategory.setTitle("Select", for: .normal)
       
            
	}
	
	@IBAction func submitOptions(_ button : UIButton) {
        print("Selected year: \(self.year)")
        print("Selected genre: \(self.genre)")
        print("Selected langauage: \(self.langauage)")
        print("Selected category: \(self.category)")

        filterDelegate?.searchFilterApplied(filters: (self.year, self.genre, self.langauage, self.category))

        if isPad {
            self.dismissMe(animated: true)
        }
        else {
            self.navigationController?.popViewController(animated: true)
        }
	}
}
