//
//  Download.swift
//  altb
//
//  Created by Raju Panwar on 13/10/22.
//

import Foundation

class Download {
	
    func getImage(path : String, completion: @escaping (Data?) -> Void) {
        
        print("Downloading image for path : \(path)")
        if Globals.loggedInUser?.login_type == "social" {
            if let url = URL(string: path) {
                
                let config = URLSessionConfiguration.default
                config.requestCachePolicy = .returnCacheDataElseLoad
                let session = URLSession(configuration: config)
                
                let downloadTask = session.downloadTask(with: url, completionHandler: { url, response, error in
                    
                    if let url = url {
                        
                        print("getImage : \(path)")
                        let data = try? Data(contentsOf: url)
                        print("getImage data : \(path) : \(data)")
                        completion(data)
                    }
                    else {
                        print("getImage error : \(path) : \(error)")
                        completion(nil)
                    }
                })
                downloadTask.resume()
            }
            else {
                completion(nil)
            }
        }else{
            if let url = URL(string: path) {
                print(url)
                let config = URLSessionConfiguration.default
                config.requestCachePolicy = .returnCacheDataElseLoad
                let session = URLSession(configuration: config)
                
                let downloadTask = session.downloadTask(with: url, completionHandler: { url, response, error in
                    
                    if let url = url {
                        
                        print("getImage : \(path)")
                        let data = try? Data(contentsOf: url)
                        print("getImage data : \(path) : \(data)")
                        completion(data)
                    }
                    else {
                        print("getImage error : \(path) : \(error)")
                        completion(nil)
                    }
                })
                downloadTask.resume()
            }
            else {
                completion(nil)
            }
        }
    }
}
