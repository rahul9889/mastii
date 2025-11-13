//
//  AuthorizationRequest.swift
//  altb
//
//  Created by Raju Panwar on 29/09/22.
//

import Foundation

class AuthorizationRequest {
	
	static func createAuthorizationToken( completion: @escaping () -> Void) {

        let url = MasterApiData.auth_access_token
		let auth = Constants.auth.key
		HTTP.doGet(urlString: url, authorization: auth) { (response, error) in

            print("createAuthorizationToken code - \(response?.code ?? 0)")
			print("createAuthorizationToken result - \(response?.result ?? "")")
			print("createAuthorizationToken error - \(response?.error ?? "")")
			if let token = response?.result {
				Globals.userAuth = token
                UserDefaults.standard.set(token, forKey: "key_auth_token")

			}
			completion()
		}
	}
	
   
	static func createAuthorizationToken2() {
		
        let url = MasterApiData.catlist
		let auth = "ZXlKaGJHY2lPaUpJVXpJMU5pSXNJblI1Y0NJNklrcFhWQ0o5LmV5SmhkWFJvYjNKcGVtVmtJanAwY25WbExDSmxlSEFpT2pFMk5qUTRNVEEyT1RZc0luUnZhMlZ1SWpvaU4wZHpOMHhpUVUxM2FFTnlXbU15SWl3aWRYTmxjbTVoYldVaU9pSmtaV1poZFd4MFgyRmtiV2x1SW4wLjVpLUR6YUY3RzhydWhDdWJKOTFnc1Z4UEt1OUlxakNqdTV1Q0NfN2ZZYzA="
        
		HTTP.doGet(urlString: url, authorization: auth) { (response, error) in
            if Globals.kDebugLoggingEnable {
                
                print("code - \(response!.code)")
                print("result - \(response!.result)")
                print("error - \(response!.error ?? "")")
            }
			if let res = response!.result {
				
				let decript = AESCBC.decrypt128Hex(key: Constants.decryptKeys.key, ivString: Constants.decryptKeys.iv, cipherText: res)
                if Globals.kDebugLoggingEnable {
                    
                    print("DECRIPT - \(decript)")
                }
			}
		}
	}
}
