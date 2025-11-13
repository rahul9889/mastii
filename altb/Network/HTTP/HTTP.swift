//
//  HTTP.swift
//  altb
//
//  Created by Raju Panwar on 29/09/22.
//

import Foundation
import CoreMedia

class HTTP {
    
    static func doGet(urlString: String, authorization: String, completion: @escaping (HTTPResponse?, String?)->()) {
        
        if let url = URL(string: urlString) {
           
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = TimeInterval(30)
            config.timeoutIntervalForResource = TimeInterval(30)
            let urlSession = URLSession(configuration: config)
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.addValue(authorization, forHTTPHeaderField: "Authorization")

            print("\(request.httpMethod ?? "") \(String(describing: request.url))")
            //let str = String(decoding: request.httpBody!, as: UTF8.self)
            //print("BODY \n \(str)")
            print("HEADERS \n \(String(describing: request.allHTTPHeaderFields))")
            
           
            urlSession.dataTask(with: request) { data, response, error in
                
                if let httpResponse = response as? HTTPURLResponse {
                    
                    print("STATUS: \( httpResponse.statusCode)")
                    if let d = data {
                        
                        do {
                            let httpRes = try JSONDecoder().decode(HTTPResponse.self, from: d)
                            print("httpRes: \(httpRes)")
                            completion(httpRes, nil)
                        } catch let decodingError as DecodingError {
                            print("Decoding error:", decodingError.localizedDescription)
                            completion(nil, decodingError.localizedDescription)
                        } catch let error {
                            print("Error:", error.localizedDescription)
                            completion(nil, error.localizedDescription)
                        }
                    }
                    else {
                        completion(nil, error?.localizedDescription)
                    }
                }
                else {
                    completion(nil, error?.localizedDescription)
                }
            }
            .resume()
        }
        else {
            completion(nil, "Invalid URL.")
        }
    }
    //MARK: Existing method
//    static func getPostString(params:[String:Any]) -> String
//        {
//            var data = [String]()
//            for(key, value) in params
//            {
//                data.append(key + "=\(value)")
//            }
//            return data.map { String($0) }.joined(separator: "&")
//        }
    //MARK: Copy from ALTT change by Sandeep for payment receipt
//    static func getPostString(params: [String: Any]) -> String {
//        var data = [String]()
//        for (key, value) in params {
//            let encodedKey = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key
//            // Specifically replace "+" with "%2B" to ensure it's correctly transmitted
//            let encodedValue = "\(value)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)?.replacingOccurrences(of: "+", with: "%2B") ?? "\(value)"
//            data.append("\(encodedKey)=\(encodedValue)")
//        }
//        return data.joined(separator: "&")
//    }
    
//    static func doPost(urlString: String, authorization: String, params:[String:Any], completion: @escaping (HTTPResponse?, String?)->()) {
//
//        if let url = URL(string: urlString) {
//
//            var request = URLRequest(url: url)
//            request.httpMethod = "POST"
//
//            let postString = self.getPostString(params: params)
//            print(params)
//            print(postString)
//            request.httpBody = postString.data(using: .utf8)
//
//            request.addValue(authorization, forHTTPHeaderField: "Authorization")
//
//            print("\(request.httpMethod ?? "") \(String(describing: request.url))")
//            let str = String(decoding: request.httpBody!, as: UTF8.self)
//            print("BODY \n \(str)")
//            print("HEADERS \n \(String(describing: request.allHTTPHeaderFields))")  //MARK: Auth token
//
//
//            URLSession.shared.dataTask(with: request) { data, response, error in
//
//                if let httpResponse = response as? HTTPURLResponse {
//
//                    print("STATUS: \( httpResponse.statusCode)")
//
//                    if let d = data {
//
//                        do {
//                            if let jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
//                                print(jsonObjects)
//                                if let userID = jsonObjects["user_id"] as? Int {
//                                    print("User ID: \(userID)")
//                                    // Store or use the userID as needed
//                                    Globals.LookUpuserId = String(userID)
//                                }
//                                if let jsonObjects = ["code": 1, "result": "Valid Email", "user_id": Globals.LookUpuserId/*117*/] as? [String: Any],
//                                   let userID = jsonObjects["user_id"] as? Int {
//                                    print("User ID: \(userID)")
//                                    Globals.LookUpuserId = String(userID)
//                                } else {
//                                    print("User ID not found in the response")
//                                }
//                            }
//                            let httpRes = try JSONDecoder().decode(HTTPResponse.self, from: d)
//                            print("httpRes: \( httpRes)")
//                            if error == nil {
//                                completion(httpRes,httpRes.result)
//                            }
//                            else {
//                                completion(httpRes, error?.localizedDescription)
//
//                            }
//                        } catch  {
//                            print(error)
//                            completion(nil, error.localizedDescription)
//                        }
//                    }
//                    else {
//
//                        completion(nil, error?.localizedDescription)
//                    }
//                }
//                else {
//                    completion(nil, error?.localizedDescription)
//                }
//            }
//            .resume()
//        }
//        else {
//            completion(nil, "Invalid URL")
//        }
//    }
    
    
    static func getPostString(params: [String: Any]) -> String {
            var data = [String]()
            for (key, value) in params {
                let encodedKey = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key
                // Specifically replace "+" with "%2B" to ensure it's correctly transmitted
                let encodedValue = "\(value)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)?.replacingOccurrences(of: "+", with: "%2B") ?? "\(value)"
                data.append("\(encodedKey)=\(encodedValue)")
            }
            return data.joined(separator: "&")
        }
        
        static func doPost(urlString: String, authorization: String, params:[String:Any], completion: @escaping (HTTPResponse?, String?)->()) {
            
            func requestCompleted(response: HTTPResponse?, error: String?, completion: @escaping (HTTPResponse?, String?)->()) {
                DispatchQueue.main.async {
                    completion(response, error)
                }
            }
            
            DispatchQueue.global().async {
                if let url = URL(string: urlString) {
                    
                    var request = URLRequest(url: url)
                    request.httpMethod = "POST"
                    
                    let postString = self.getPostString(params: params)
                    request.httpBody = postString.data(using: .utf8)
                    
                    request.addValue(authorization, forHTTPHeaderField: "Authorization")
                    
                    //  print("\(request.httpMethod ?? "") \(String(describing: request.url))")
                    let str = String(decoding: request.httpBody!, as: UTF8.self)
                    //  print("BODY \n \(str)")
    //                //  print("HEADERS \n \(String(describing: request.allHTTPHeaderFields))")
                    
                    URLSession.shared.dataTask(with: request) { data, response, error in
                        
                        if let httpResponse = response as? HTTPURLResponse {
                            
                            //  print("STATUS: \( httpResponse.statusCode)")
                            
                            if let d = data {
                                
                                do {
                                    if let jsonObjects = (try? JSONSerialization.jsonObject(with: d, options: .allowFragments)) as? [String :Any] {
    //                                    //  print(jsonObjects)
                                    }
                                    let httpRes = try JSONDecoder().decode(HTTPResponse.self, from: d)
                                    //  print("httpRes: \( httpRes)")
                                    if error == nil {
                                        requestCompleted(response: httpRes, error: httpRes.result, completion: completion)
                                        return
                                    }
                                    else {
                                        requestCompleted(response: httpRes, error: error?.localizedDescription, completion: completion)
                                        return
                                    }
                                } catch  {
                                    //  print(error)
                                    requestCompleted(response: nil, error: error.localizedDescription, completion: completion)
                                    return
                                }
                            }
                        }
                        requestCompleted(response: nil, error: error?.localizedDescription, completion: completion)
                    }
                    .resume()
                }
                else {
                    requestCompleted(response: nil, error: "Invalid URL.", completion: completion)
                }
            }
        }
    
    
    
    
    
    static func doParse<T: APIResponse>(response : HTTPResponse, type: T.Type) -> (APIResponse?, String?, Bool) {
        
        print("doParse code - \(response.code)")
        //print("result - \(response.result)")
        print("doParse error - \(response.error ?? "NO error!!!")")
           
           if let error = response.error {
               
               if error.lowercased() == "token is expired" {
                   
                   return ( nil, nil, true)
               }
               return ( nil, error, false)
           }
           else if (response.code == 1) {
               if let res = response.result {

                   //print("doParse result - \(String(describing: response.result))")

                   let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                   //print("DECRIPT - \(decript)")

                   if Globals.kDebugLoggingEnable {
                       print("DECRIPT - \(decript)")
                       
                       let data = decript.data(using: .utf8)!
                       do {
                           if let jsonArray = try JSONSerialization.jsonObject(with: data, options : .allowFragments) as? [String: Any]
                           {
                              print(jsonArray) // use the json here
                           } else {
                               print("bad json")
                           }
                       } catch let error as NSError {
                           print(error)
                       }
                   }
                   if let data = decript.data(using: .utf8) {
                       
                       do {
                           let res = try JSONDecoder().decode(T.self, from: data)
                           if Globals.kDebugLoggingEnable {
                               print("doParse JSONDecoder - \(res)")
                           }
                           return ( res, nil, false)
                       }
                       catch {
                           print("string-->", String(data : data, encoding: .utf8))
                           print("doParse JSONDecoder error - \(error)")
                           return ( nil, error.localizedDescription, false)
                       }
                   }
                   else {
                       print("no data from utf8")
                       return ( nil, "no data", false)
                   }
//                   let apiResponse = ContentResponse()
//                   return ( apiResponse, false)
               }
               else {
                   print("Response code 1 BUT result not found")
                   return ( nil, "No result", false)
               }
           }
           else {
               return ( nil, "status code: 0", false)
           }
       }
}





