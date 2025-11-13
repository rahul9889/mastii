//
//  ContentRequest.swift
//  altb
//
//  Created by Raju Panwar on 03/10/22.
//

import Foundation


class ContentRequest {
	
	static func getCategoryList(reAuthorizeForExpiredToken  reAttempt : Bool = true, completion : @escaping (APIResponse?) -> Void) {
		
        let url = MasterApiData.catlist
		let auth = Globals.userAuth
		
		HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
			if (response == nil)
            {
                completion(nil)
            }
            else {
                let ( model, error, tokenExpired) = HTTP.doParse(response: response!, type: ContentResponse.self)
                if let modelM = model {
                    if Globals.kDebugLoggingEnable {
                        print("DECRIPT modelM - \(modelM)")
                    }
                    completion(modelM)
                }
                else if ( tokenExpired && reAttempt ) {
                    
                    AuthorizationRequest.createAuthorizationToken(completion: {
                        
                        getCategoryList(reAuthorizeForExpiredToken: false, completion: { (response) in
                            completion(response)
                        })
                    })
                }
            }
			
		}
	}
    
   
}
