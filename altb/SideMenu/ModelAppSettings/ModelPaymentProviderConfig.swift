//
//  ModelPaymentProviderConfig.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation

class ModelPaymentProviderConfig : Encodable, Decodable {
	
	var is_allow = 0
	var ios = ""
	var tv = ""
	var title = ""
	var payment_method = ""
	var link_url : String? = ""
	var link_title : String? = ""
	var description : String? = ""
	
}
