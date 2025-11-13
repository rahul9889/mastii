//
//  SignUpConfig.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation

class SignUpConfig : Encodable, Decodable {
	
	var title = ""
	var email = SignUpEmail()
	var password = SignUpPassword()
    var dob = dateOfBirth()
	var age_restriction = SignUpAge()
	var sms_email_updates = SignUpSMSEmailUpdate()
	var term_condition = SignUpTerms()
}

class SignUpEmail : Encodable, Decodable {
	
	var is_allow = 0
	var placeholder = ""
	var ios = ""
}

class SignUpPassword : Encodable, Decodable {
	
	var is_allow = 0
	var placeholder = ""
	var invisible_ios = ""
	//var invisible_tv = ""
	var visible_ios = ""
	//var visible_tv = ""
}

class dateOfBirth : Encodable, Decodable {
    
    var is_allow = 0
    var placeholder = ""
    var ios = ""
}

class SignUpAge : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}

class SignUpSMSEmailUpdate : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}

class SignUpTerms : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}
