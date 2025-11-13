//
//  ThumbLayoutHelper.swift
//  altb
//
//  Created by Raju Panwar on 13/10/22.
//

import Foundation
import UIKit

class ThumbLayoutHelper {
    
    private var layoutCache: [String: CGSize] = [:]
    
//    func getItemSizeForCategory(multipleLayout: [ModelMultipleLayout], containerWidth: CGFloat) -> CGSize {
//        // Implement debounce mechanism here if needed
//        
//        // Check if layout size is cached
//        if let cachedSize = layoutCache["\(multipleLayout.count)-\(containerWidth)"] {
//            return cachedSize
//        }
//        
//        var width: CGFloat = 0
//        var height: CGFloat = 0
//        
//        let layout = multipleLayout.filter { layout in
//            return (layout.platform.lowercased() == "ios")
//        }
//        let layoutTab = multipleLayout.filter { layout in
//            return (layout.platform.lowercased() == "tablet")
//        }
//        
//        if isPhone {
//            width = ((containerWidth - CGFloat((itemsPerRow - 1) * 10)) / CGFloat(itemsPerRow))
//            if layout.count > 0 {
//                let iOSLayout = layout.first!
//                var sliders = iOSLayout.slider.isEmpty ? 3 : Int(iOSLayout.slider)!
//                if isPad && sliders > 1 && sliders < 5 {
//                    sliders = Int(ceil(Float(iOSLayout.slider)! * 1.5))
//                }
//                width = (containerWidth - CGFloat((sliders - 1) * 10)) / CGFloat(sliders)
//                if let range = iOSLayout.layout.range(of: "_")?.upperBound {
//                    let tempDim = String(iOSLayout.layout[range...])
//                    let dimension = tempDim.split(separator: "x")
//                    let ratioWidth = Int(dimension.last ?? "0") ?? 0
//                    let ratioHeight = Int(dimension.first ?? "0") ?? 0
//                    height = width * (CGFloat(ratioWidth) / CGFloat(ratioHeight))
//                } else if iOSLayout.layout == "circle" || iOSLayout.layout == "square" {
//                    height = width
//                }
//            } else {
//                height = width * 16 / 9
//            }
//        } else if isPad {
//            width = (containerWidth)
//            if layoutTab.count > 0 {
//                let iOSLayout = layoutTab.first!
//                var sliders = iOSLayout.slider.isEmpty ? 3 : Int(iOSLayout.slider)!
//                width = (containerWidth - CGFloat((sliders - 1) * 10)) / CGFloat(sliders)
//                if let range = iOSLayout.layout.range(of: "_")?.upperBound {
//                    let tempDim = String(iOSLayout.layout[range...])
//                    let dimension = tempDim.split(separator: "x")
//                    let ratioWidth = Int(dimension.last ?? "0") ?? 0
//                    let ratioHeight = Int(dimension.first ?? "0") ?? 0
//                    height = width * (CGFloat(ratioWidth) / CGFloat(ratioHeight))
//                } else if iOSLayout.layout == "circle" || iOSLayout.layout == "square" {
//                    height = width
//                }
//            } else {
//                height = width * 9 / 16
//            }
//        }
//        
//        let size = CGSize(width: width , height: height)
//        layoutCache["\(multipleLayout.count)-\(containerWidth)"] = size
//        return size
//    }
    
    
    
    
    func getItemSizeForCategory(multipleLayout: [ModelMultipleLayout], containerWidth: CGFloat) -> CGSize {
            let layouts = multipleLayout
            var width: CGFloat = 0
            var height: CGFloat = 0

            // Filter layouts based on platform
            let layout = layouts.filter { $0.platform.lowercased() == "ios" }
            let layoutTab = layouts.filter { $0.platform.lowercased() == "tablet" }

            if isPhone {
                // Calculate item width for phones
                width = ((containerWidth - CGFloat((itemsPerRow - 1) * 10)) / CGFloat(itemsPerRow))
                
                if let iOSLayout = layout.first {
                    print("slider - \(iOSLayout.slider)")
                    print("layout - \(iOSLayout.layout)")

                    var sliders = max(1, Int(iOSLayout.slider.isEmpty ? "3" : iOSLayout.slider)!)
                    width = (containerWidth - CGFloat((sliders - 1) * 10)) / CGFloat(sliders)
                    print("Calculated width - \(width)")

                    // Determine height based on layout type
                    if iOSLayout.layout == "vertical_9x16" {
                        // Use the 9/13.5 ratio for the vertical layout
                        print("Applying vertical_9x16 layout with 9/13.5 ratio")
                        height = width * (13.5 / 9.0)
                    } else if iOSLayout.layout == "circle" || iOSLayout.layout == "square" {
                        print("Applying circle or square layout")
                        height = width
                    } else if let range = iOSLayout.layout.range(of: "_")?.upperBound {
                        // If layout is like "horizontal_9x16", extract ratio
                        let tempDim = String(iOSLayout.layout[range...])
                        let dimension = tempDim.split(separator: "x").map { Int($0) ?? 0 }
                        
                        if dimension.count == 2 {
                            let ratioWidth = CGFloat(dimension[1])
                            let ratioHeight = CGFloat(dimension[0])
                            height = width * (ratioWidth / ratioHeight)
                        }
                    } else {
                        print("Applying default aspect ratio (2:3)")
                        height = width * 0.66667
                    }
                }
            } else if isPad {
                width = containerWidth
                
                if let iOSLayout = layoutTab.first {
                    print("slider - \(iOSLayout.slider)")
                    print("layout - \(iOSLayout.layout)")
                    
                    var sliders = max(1, Int(iOSLayout.slider.isEmpty ? "3" : iOSLayout.slider)!)
                    width = (containerWidth - CGFloat((sliders - 1) * 10)) / CGFloat(sliders)
                    print("Calculated width for tablet - \(width)")

                    if iOSLayout.layout == "vertical_9x16" {
                        // Use the 9/13.5 ratio for the vertical layout
                        print("Applying vertical_9x16 layout with 9/13.5 ratio")
                        height = width * 1.4
                    } else if iOSLayout.layout == "circle" || iOSLayout.layout == "square" {
                        print("Applying circle or square layout")
                        height = width
                    } else if let range = iOSLayout.layout.range(of: "_")?.upperBound {
                        let tempDim = String(iOSLayout.layout[range...])
                        let dimension = tempDim.split(separator: "x").map { Int($0) ?? 0 }
                        
                        if dimension.count == 2 {
                            let ratioWidth = CGFloat(dimension[1])
                            let ratioHeight = CGFloat(dimension[0])
                            height = width * (ratioWidth / ratioHeight)
                        }
                    } else {
                        height = width * 0.6667
                    }
                }
            }

            let size = CGSize(width: width, height: height)
            print("Final size - \(size)") // Debug final size
            return size
        }
    
    
    
    func getiOSLayoutFromMultipleLayout(multipleLayout: [ModelMultipleLayout]) -> (String, Int) {
        let layout = multipleLayout.filter { layout in
            return (layout.platform.lowercased() == "ios")
        }
        if layout.count > 0 {
            let iOSLayout = layout.first!
            let sliders = iOSLayout.slider.isEmpty ? 3 : Int(iOSLayout.slider)!
            return (iOSLayout.layout, sliders)
        } else {
            return ("vertical_9x16", 1)
        }
    }
    
    func getThumbnailPath(layoutThumbs: [ModelHomeContentLayoutThumbs], layout: String) -> String? {
        var layoutt = layout
        if layoutThumbs.first?.layout == "square" {
            layoutt = "square"
        }
        if layoutt == "circle" {
            layoutt = "square"
        }
        let filtered = layoutThumbs.filter { thumb in
            return thumb.layout == layoutt
        }
        if filtered.count > 0 {
            let layoutThumb = filtered.first
            if let smallest = layoutThumb?.image_size?.min(by: {a, b in Int(a.width) ?? 0 < Int(b.width) ?? 0}) {
                return smallest.url
            } else {
                return layoutThumb?.image_size?.first?.url
            }
        }
        return nil
    }
    
    func getItemSize(layouts: [ModelHomeContentLayoutThumbs], containerView: UIView) -> CGSize {
        let width = (Int(containerView.frame.size.width) / (itemsPerRow)) - 10
        let height = width * 16 / 9
        let size = CGSize(width: width, height: height)
        return size
    }
}
