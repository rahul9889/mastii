//
//  UIImageView+Extension.swift
//  Alt Balaji
//
//  Created by Money.mahesh on 02/03/21.
//

import UIKit
import SVGKit
import Foundation
import Alamofire
import AlamofireImage

import AlamofireImage
import SVGKit


extension UIImageView {
    func setImageWithURLAlamofire<T: URLConvertible>(
        _ url: T?,
        placeholderImageName: String? = nil,
        success: ((URLRequest, UIImage) -> Void)? = nil,
        failure: ((URLRequest?, Error?) -> Void)? = nil
    ) {
        var placeholderImage: UIImage?

        if let name = placeholderImageName {
            placeholderImage = UIImage(named: name)
        }

        guard let imageURL = try? url?.asURL(), !imageURL.absoluteString.isEmpty else {
            self.image = placeholderImage
            failure?(nil, nil)
            return
        }
        
        DispatchQueue.main.async {
            
            self.contentMode = (placeholderImageName == "mast-placeholder (1)") ? .scaleAspectFit : .scaleToFill
        }
        URLSession.shared.dataTask(with: imageURL) { [weak self] data, _, error in
            guard let data = data, error == nil else {
                DispatchQueue.main.async {
                    self?.image = placeholderImage
                    failure?(nil, error)
                }
                return
            }

            if let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self?.image = image
                    success?(URLRequest(url: imageURL), image)
                }
            } else {
                DispatchQueue.main.async {
                    self?.image = placeholderImage
                    failure?(nil, nil)
                }
            }
        }.resume()
    }

    func setImageWithURL<T: URLConvertible>(
        _ url: T?,
        placeholderImageName: String? = nil,
        success: ((URLRequest, UIImage) -> Void)? = nil,
        failure: ((URLRequest?, Error?) -> Void)? = nil
    ) {
        var placeholderImage: UIImage?

        if let name = placeholderImageName {
            placeholderImage = UIImage(named: name)
        }

        guard let imageURL = try? url?.asURL(), !imageURL.absoluteString.isEmpty else {
            self.image = placeholderImage
            failure?(nil, nil)
            return
        }

        self.contentMode = (placeholderImageName == "mast-placeholder (1)") ? .scaleAspectFit : .scaleToFill

        URLSession.shared.dataTask(with: imageURL) { [weak self] data, _, error in
            guard let data = data, error == nil else {
                DispatchQueue.main.async {
                    self?.image = placeholderImage
                    failure?(nil, error)
                }
                return
            }

            if let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self?.image = image
                    success?(URLRequest(url: imageURL), image)
                }
            } else {
                DispatchQueue.main.async {
                    self?.image = placeholderImage
                    failure?(nil, nil)
                }
            }
        }.resume()
    }

    func downloadedsvg(from url: URL, contentMode mode: UIView.ContentMode = .scaleAspectFit) {
        self.contentMode = mode
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard
                let data = data, error == nil,
                let receivedIcon: SVGKImage = SVGKImage(data: data),
                let image = receivedIcon.uiImage
            else {
                return
            }
            DispatchQueue.main.async {
                self?.image = image
            }
        }.resume()
    }
}
