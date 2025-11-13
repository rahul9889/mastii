//
//  SignInConfig.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation

class SignInConfig : Decodable, Encodable {
	
	var title : String?
    var forgot_password : Int?
	var logo = SignInLogo()
	var mobile_login = MobileLogin()
	var email_login = EmailLogin()
	var social_login = SocialLogin()
	var term_conditon = LoginTerms()
}

class SignInLogo : Decodable, Encodable {
	
    var is_allow : Int?
    var ios : String?
    var tv : String?
}

class MobileLogin : Decodable, Encodable {
	
    var is_allow : Int?
	var placeholder : String?
	var ios : String?
}

class EmailLogin : Decodable, Encodable {
	
    var is_allow : Int?
	var placeholder : String?
	var ios : String?
    var password_placeholder: String?
	var visible_ios : String?
	var invisible_ios : String?
}

class SocialLogin : Decodable, Encodable {
	
    var is_allow : Int?
	var social = Array<SocialItem?>()
    var device_allow = deviceAllow()
}

class deviceAllow : Decodable, Encodable {
    var ios : Int?
    
}
class SocialItem : Decodable, Encodable {
	
    var is_allow : Int?
	var ios : String?
	var name : String?
	var tv : String?
	var key : String?
}

class LoginTerms : Decodable, Encodable {
	
    var is_allow : Int?
	var text : String?
}


