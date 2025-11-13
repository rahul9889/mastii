//
//  CustomSegmentedControl.swif
//
//
//  Created by Bruno Faganello on 05/07/18.
//  Copyright © 2018 Code With Coffe . All rights reserved.
//

import UIKit
protocol CustomSegmentedControlDelegate:class {
    func change(to index:Int)
}

class CustomSegmentedControl: UIView {
	
    private var buttonTitles:[String]!
    private var buttons: [UIButton]!
    private var selectorView: UIView!
	private var scrollView: UIScrollView!
    
    var textColor:UIColor = .gray
    var selectorViewColor: UIColor = .red
    var selectorTextColor: UIColor = .white
    
    weak var delegate:CustomSegmentedControlDelegate?
    
    public private(set) var selectedIndex : Int = 0
    
    convenience init(frame:CGRect,buttonTitle:[String]) {
        self.init(frame: frame)
        self.buttonTitles = buttonTitle
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        self.backgroundColor = UIColor.clear
        updateView()
    }
    
    func setButtonTitles(buttonTitles:[String]) {
        self.buttonTitles = buttonTitles
        self.updateView()
    }
    
    func setIndex(index:Int) {
        buttons.forEach({ $0.setTitleColor(textColor, for: .normal) })
        let button = buttons[index]
        selectedIndex = index
        button.setTitleColor(selectorTextColor, for: .normal)
        let selectorPosition = frame.width/CGFloat(buttonTitles.count) * CGFloat(index)
        UIView.animate(withDuration: 0.2) {
            self.selectorView.frame.origin.x = selectorPosition
        }
    }
    
    @objc func buttonAction(sender:UIButton) {
        for (buttonIndex, btn) in buttons.enumerated() {
            btn.setTitleColor(textColor, for: .normal)
            if btn == sender {
				let frame = btn.frame
                selectedIndex = buttonIndex
                delegate?.change(to: selectedIndex)
                UIView.animate(withDuration: 0.3) {
					self.selectorView.frame = CGRect(x: frame.origin.x, y: self.frame.height - 2, width: frame.size.width, height: 2)
					self.configureGradientLayer(view: self.selectorView)
                }
                btn.setTitleColor(selectorTextColor, for: .normal)
				
				let centeredRect = CGRect(x: frame.origin.x + frame.size.width/2.0 - self.frame.size.width/2.0, y: frame.origin.y + frame.size.height/2.0 - self.frame.size.height/2.0, width: self.frame.size.width, height: self.frame.size.height)
				
				self.scrollView.scrollRectToVisible(centeredRect, animated: true)
            }
        }
    }
    
    @objc func buttonAction(index: Int) {

                selectedIndex = index
                delegate?.change(to: selectedIndex)
    }
    
}

//Configuration View
extension CustomSegmentedControl {
    private func updateView() {
        createButton()
		configStackView()
		DispatchQueue.main.asyncAfter(deadline: .now()+0.3, execute: {
			self.configSelectorView()
		})
    }
    
    private func configStackView() {
		
		
		scrollView = UIScrollView()
		scrollView.backgroundColor = .clear
		scrollView.showsHorizontalScrollIndicator = false
		addSubview(scrollView)
		
		scrollView.translatesAutoresizingMaskIntoConstraints = false
		scrollView.topAnchor.constraint(equalTo: self.topAnchor).isActive = true
		scrollView.bottomAnchor.constraint(equalTo: self.bottomAnchor).isActive = true
		scrollView.leftAnchor.constraint(equalTo: self.leftAnchor).isActive = true
		scrollView.rightAnchor.constraint(equalTo: self.rightAnchor).isActive = true
		
		
		let stack = UIStackView(arrangedSubviews: buttons)
		stack.spacing = 20
		stack.axis = .horizontal
		stack.alignment = .fill
		stack.distribution = .fillProportionally
		scrollView.addSubview(stack)
		
		stack.translatesAutoresizingMaskIntoConstraints = false
		stack.topAnchor.constraint(equalTo: scrollView.topAnchor).isActive = true
		stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor).isActive = true
		stack.leftAnchor.constraint(equalTo: scrollView.leftAnchor).isActive = true
		stack.rightAnchor.constraint(equalTo: scrollView.rightAnchor).isActive = true
		
		//For Fewer items.
		DispatchQueue.main.asyncAfter(deadline: .now()+0.1, execute: {
			
			let totalWidth = self.buttons.reduce(0.0, { partialResult, button in
				partialResult + button.frame.size.width
			})
			if (totalWidth < self.frame.size.width) {
				
				stack.removeFromSuperview()
				
				let stack = UIStackView(arrangedSubviews: self.buttons)
					stack.spacing = 20
					stack.axis = .horizontal
				stack.alignment = .fill
				stack.distribution = .fillEqually
				
				self.addSubview(stack)
					
				stack.translatesAutoresizingMaskIntoConstraints = false
				stack.topAnchor.constraint(equalTo: self.topAnchor).isActive = true
				stack.bottomAnchor.constraint(equalTo: self.bottomAnchor).isActive = true
				stack.leftAnchor.constraint(equalTo: self.leftAnchor).isActive = true
				stack.rightAnchor.constraint(equalTo: self.rightAnchor).isActive = true
			}
		})
    }
    
    private func configSelectorView() {
		
		self.selectorView?.removeFromSuperview()
        
//		let width = buttons[0].frame.size.width
//        selectorView = UIView(frame: CGRect(x: 0, y: self.frame.height - 2, width: width, height: 2))
//        selectorView.backgroundColor = selectorViewColor
//		
//		configureGradientLayer(view: selectorView)
//		selectorView.layoutIfNeeded()
//		
//		scrollView.addSubview(selectorView)
        
        
        
        if buttons.count > 0 {
            let width = buttons[0].frame.size.width
            selectorView = UIView(frame: CGRect(x: 0, y: self.frame.height - 2, width: width, height: 2))
            selectorView.backgroundColor = selectorViewColor
            
            configureGradientLayer(view: selectorView)
            selectorView.layoutIfNeeded()
            
            scrollView.addSubview(selectorView)
        } else {
           
            print("The buttons array is empty.")
        }
    }
	
	func configureGradientLayer(view : UIView) {
		
		if let gradientLayer = (view.layer.sublayers?.compactMap { $0 as? CAGradientLayer })?.first {

			   gradientLayer.removeFromSuperlayer()
		} else {
			print("its not added on layer yet")
		}
		
		let yellow = UIColor(red: 255.0 / 255.0, green: 155.0 / 255.0, blue: 17.0/255.0, alpha: 1)
		let red1 = UIColor(red: 255.0 / 255.0, green: 21.0 / 255.0, blue: 81.0/255.0, alpha: 1)
		let red2 = UIColor(red: 236.0 / 255.0, green: 19.0 / 255.0, blue: 76.0/255.0, alpha: 1)
		
		view.backgroundColor = .clear
			let gradient = CAGradientLayer()
//			gradient.colors = [UIColor.orange.cgColor, UIColor.red.cgColor]
		gradient.colors = [yellow.cgColor, red1.cgColor, red2.cgColor]
		gradient.startPoint = CGPoint(x: 0.0, y: 1.0)
		gradient.endPoint = CGPoint(x: 1.0, y: 0.0)
//			gradient.locations = [0, 1]
		gradient.frame = view.bounds
		view.layer.addSublayer(gradient)
		}
    
    private func createButton() {
        buttons = [UIButton]()
        buttons.removeAll()
        subviews.forEach({$0.removeFromSuperview()})
        for buttonTitle in buttonTitles {
            let button = UIButton(type: .system)
            button.setTitle(buttonTitle, for: .normal)
            button.addTarget(self, action:#selector(CustomSegmentedControl.buttonAction(sender:)), for: .touchUpInside)
            button.setTitleColor(textColor, for: .normal)
            button.titleLabel?.font = UIFont(name: "GothamHTF-Medium", size: 18)!

            buttons.append(button)
        }
//        buttons[0].setTitleColor(selectorTextColor, for: .normal)
    }
    
    
}
