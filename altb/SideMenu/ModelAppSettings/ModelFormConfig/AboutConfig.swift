//
//  AboutConfig.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation

class AboutConfig : Encodable, Decodable {
	
	var term_of_use = TermsUse()
	var privacy_policy = Policy()
}

class TermsUse : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}

class Policy : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}
