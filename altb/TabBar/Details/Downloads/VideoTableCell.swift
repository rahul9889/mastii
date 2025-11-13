//
//  VideoTableCell.swift
//
//  Created by Raju Panwar on 30/09/22.
//

import UIKit

class VideoTableCell: UITableViewCell {
	
	class var identifier: String { return String(describing: self) }
	class var nib: UINib { return UINib(nibName: identifier, bundle: nil) }
	
	@IBOutlet weak var stackView : UIStackView!
	@IBOutlet weak var labelTitle : UILabel!
	@IBOutlet weak var labelLabel : UILabel!
	@IBOutlet weak var labelDuration : UILabel!
	@IBOutlet weak var labelCategory : UILabel!
	@IBOutlet weak var labelDetail : UILabel!
	@IBOutlet weak var viewFreeEp : UIView!
	@IBOutlet weak var imageThumb : UIImageView!
	@IBOutlet weak var imagePremium : UIImageView!
    @IBOutlet weak var imagePremiumFree: UIImageView!
    @IBOutlet weak var buttonSelect : UIButton!
	@IBOutlet weak var progressBar : UIProgressView!
	
	weak var viewController : UIViewController?
	
	override func awakeFromNib(){
		super.awakeFromNib()
		let view = UIView()
	//	view.backgroundColor = .darkGray
		self.selectedBackgroundView = view
        self.buttonSelect.setImage(UIImage(named: "outline-gray"), for: .normal)

		labelLabel.layer.borderWidth = 0.5
		labelLabel.layer.borderColor = UIColor.gray.cgColor
		labelLabel.layer.cornerRadius = 3
		configureGradientLayer(view: self.viewFreeEp)
	}
	
	override func prepareForReuse() {
		self.imageThumb.image = nil
		self.labelTitle.text = ""
		self.labelDetail.text = ""
		self.progressBar.progress = 0.0
		self.progressBar.isHidden = true
        self.buttonSelect.setImage(UIImage(named: "outline-gray"), for: .normal)

	}
    
    func downloadShowImage(imagePath : String) {
        
        imageThumb.setImageWithURLAlamofire(imagePath, placeholderImageName: "mast-placeholder (1)")
    }
    
	
	func configureGradientLayer(view : UIView) {
		
		let yellow = UIColor(red: 214.0 / 255.0, green: 32.0 / 255.0, blue: 105.0/255.0, alpha: 1)
		let red1 = UIColor(red: 107.0 / 255.0, green: 16.0 / 255.0, blue: 53.0/255.0, alpha: 1)
		
		view.backgroundColor = .clear
		let gradient = CAGradientLayer()
		gradient.colors = [yellow.cgColor, red1.cgColor]
		gradient.startPoint = CGPoint(x: 0.0, y: 0.0)
		gradient.endPoint = CGPoint(x: 1.0, y: 1.0)
		gradient.locations = [0, 0.5]
		gradient.frame = view.bounds
		
		let bezierPath = UIBezierPath()
		bezierPath.move(to: CGPoint(x: 0, y: 0))
		bezierPath.addLine(to: CGPoint(x: view.frame.size.width - 5, y: 0))
		bezierPath.addLine(to: CGPoint(x: view.frame.size.width, y: view.frame.size.height / 2))
		bezierPath.addLine(to: CGPoint(x: view.frame.size.width - 5, y: view.frame.size.height))
		bezierPath.addLine(to: CGPoint(x: 0, y: view.frame.size.height))
		bezierPath.addLine(to: CGPoint(x: 0, y: 0))
		
		let arrowLayer = CAShapeLayer()
		arrowLayer.strokeColor = UIColor.green.cgColor
		arrowLayer.lineWidth = 1
		arrowLayer.path = bezierPath.cgPath
//			arrowLayer.fillColor = UIColor.clear.cgColor
		arrowLayer.lineJoin = CAShapeLayerLineJoin.round
		arrowLayer.lineCap = CAShapeLayerLineCap.round
		
		gradient.mask = arrowLayer
		
		view.layer.insertSublayer(gradient, at: 0)
        self.buttonSelect.setImage(UIImage(named: "outline-gray"), for: .normal)

	}
	
	@IBAction func selectItem(_ button : UIButton) {
		
		self.isSelected = !self.isSelected
		if ( isSelected) {
			self.buttonSelect.setImage(UIImage(named: "fill-tick"), for: .normal)
		}
		else {
			self.buttonSelect.setImage(UIImage(named: "outline-gray"), for: .normal)
		}
		if let parent = viewController as? DownloadsViewController {
			
			if let indexpath = parent.tableView.indexPath(for: self) {
								
				parent.selectionChangedAt(indexpath, selected: self.isSelected)
			}
		}
		else if let parent = viewController as? WatchListViewController {
			
			if let indexpath = parent.tableView.indexPath(for: self) {
								
				parent.selectionChangedAt(indexpath, selected: self.isSelected)
			}
		}
		
		else if let parent = viewController as? ContinueWatchingViewController {
			
			if let indexpath = parent.tableView.indexPath(for: self) {
								
				parent.selectionChangedAt(indexpath, selected: self.isSelected)
			}
		}
	}
}
