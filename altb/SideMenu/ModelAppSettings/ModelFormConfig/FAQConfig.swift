//
//  FAQConfig.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation

class FAQConfig: Encodable, Decodable {
	
	var is_allow = 0
	var ios = ""
	var tv = ""
	var type = ""
	var data = Array<FAQListItem>()
}

class FAQListItem: Encodable, Decodable {
	
	var question = ""
	var answer = ""
	var status = 0
}
