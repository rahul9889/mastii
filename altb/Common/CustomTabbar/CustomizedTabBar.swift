//
//  CustomizedTabBar.swift
//  CurvedTabbar
//
//  Created by Gagan  Vishal on 3/25/21.
//

import UIKit

@IBDesignable
class CustomizedTabBar: UITabBar {
    private var shapeLayer: CALayer?
//    @IBInspectable var height: CGFloat = 0.0

//    override func sizeThatFits(_ size: CGSize) -> CGSize {
//        var sizeThatFits = super.sizeThatFits(size)
//        if isPad{
//            height = 100.0
//        }else{
//            height = 68.0
//        }
//        if height > 0.0 {
//            sizeThatFits.height = height
//        }
//        print(sizeThatFits)
//        return sizeThatFits
//    }
    
	override var traitCollection: UITraitCollection {
			guard UIDevice.current.userInterfaceIdiom == .pad else {
                
				return super.traitCollection
			}
        let compactTrait = UITraitCollection(horizontalSizeClass: .compact)
			let tabTrait = UITraitCollection(traitsFrom: [super.traitCollection, compactTrait])
			
			return tabTrait
		}
	
    private func addShape() {
        
        let shapeLayer = CAShapeLayer()
        shapeLayer.path = createPath()//rgba(77, 77, 77, 1)
//        let color = UIColor(red: 77/255.0, green: 77/255.0, blue: 77/255.0, alpha: 1.0)
        let color = UIColor(red: 26/255.0, green: 9/255.0, blue: 47/255.0, alpha: 1.0) //updated for masti
        shapeLayer.fillColor = color.cgColor
        // uncomment below if wants to add a line
        shapeLayer.strokeColor = UIColor.darkGray.cgColor
        shapeLayer.lineWidth = 0.0
//        shapeLayer.lineWidth = 1.0
        
        //The below 4 lines are for shadow above the bar. you can skip them if you do not want a shadow
//        shapeLayer.shadowOffset = CGSize(width:0, height:0)
//        shapeLayer.shadowRadius = 10
//        shapeLayer.shadowColor = UIColor.lightGray.cgColor
//        shapeLayer.shadowOpacity = 0.3
//

        shapeLayer.masksToBounds = false
        shapeLayer.shadowColor = UIColor.black.cgColor
        shapeLayer.shadowOffset = CGSize.zero
        shapeLayer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        shapeLayer.shadowOpacity = 0.3
        shapeLayer.cornerRadius = 20

        if let oldShapeLayer = self.shapeLayer {
            self.layer.replaceSublayer(oldShapeLayer, with: shapeLayer)
        } else {
            self.layer.insertSublayer(shapeLayer, at: 0)
        }
        self.shapeLayer = shapeLayer
		
		
		self.shapeLayer?.cornerRadius = 20
		self.shapeLayer?.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
    }
    
    
    override func draw(_ rect: CGRect) {
        self.addShape()
    }
    
    
    func createPath() -> CGPath {
		var height: CGFloat = 22.0
        let path = UIBezierPath()
        let centerWidth = self.frame.width / 2
        let cornerRadius = 0.0 /*22.0*/;
//        if isPad{
//            height = 45.0
//        }else{
//            height = 22.0
//        }
		path.addArc(withCenter: CGPoint(x: cornerRadius, y: cornerRadius), radius: cornerRadius , startAngle: (.pi) , endAngle: CGFloat(3.0 * .pi/2.0)  , clockwise: true)
		
        path.addLine(to: CGPoint(x: (centerWidth - height * 2), y: 0))
		
		
//		path.addCurve(to: CGPoint(x: centerWidth, y: -height),
//		controlPoint1: CGPoint(x: (centerWidth - height), y: 0), controlPoint2: CGPoint(x: centerWidth - height, y: -height))
//
//
//        path.addCurve(to: CGPoint(x: (centerWidth + height * 2), y: 0),
//        controlPoint1: CGPoint(x: centerWidth + height, y: -height), controlPoint2: CGPoint(x: (centerWidth + height), y: 0))

        path.addLine(to: CGPoint(x: self.frame.width - cornerRadius, y: 0))
		
		path.addArc(withCenter: CGPoint(x:self.frame.width - cornerRadius, y: cornerRadius), radius: cornerRadius , startAngle: (3 * .pi / 2.0) , endAngle: CGFloat(2.0 * .pi)  , clockwise: true)
		
		path.addLine(to: CGPoint(x: self.frame.width, y: self.frame.height))
        path.addLine(to: CGPoint(x: 0, y: self.frame.height))
        path.close()
        return path.cgPath
    }
    
//    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
//            guard !clipsToBounds && !isHidden && alpha > 0 else { return nil }
//            for member in subviews.reversed() {
//                let subPoint = member.convert(point, from: self)
//                guard let result = member.hitTest(subPoint, with: event) else { continue }
//                return result
//            }
//            return nil
//        }
}

