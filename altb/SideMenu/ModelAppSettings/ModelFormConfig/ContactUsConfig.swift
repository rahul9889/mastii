//
//  ContactUsConfig.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation

class ContactUsConfig : Encodable, Decodable {
	
	var logo = ContactUsLogo()
	var heading1 = ContactUsHeading1()
	var heading2 = ContactUsHeading2()
	var payment_subscription = ContactUsSubscription()
	var other = ContactUsOthers()
}

class ContactUsLogo : Encodable, Decodable {
	
	var is_allow = 0
	var ios = ""
	var tv = ""
}

class ContactUsHeading1 : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}

class ContactUsHeading2 : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}

class ContactUsSubscription : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
	var query_dropdown = ContactUsQuery()
	var payment_dropdown = ContactUsPayment()
	var other_payment_dropdown = ContactUsOtherDropDown()
	var attach_screenshot = ContactUsScreenShot()
	var question = ContactUsQuestion()
}

class ContactUsQuery : Encodable, Decodable {
	
	var is_allow = 0
	var placeholder = ""
	var dropdown = ContactUsQueryDropDown()
}

class ContactUsQueryDropDown : Encodable, Decodable {
	
	var is_allow = 0
    var values : [String]?
}

class ContactUsQueryDropDownItem : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}



class ContactUsPayment : Encodable, Decodable {
	
	var is_allow = 0
	var placeholder = ""
	var dropdown = ContactUsPaymentDropDown()
}

class ContactUsPaymentDropDown : Encodable, Decodable {
	
	var is_allow = 0
    var values : [String]?
}

class ContactUsPaymentDropDownItem : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}



class ContactUsOtherDropDown : Encodable, Decodable {
	
	var is_allow = 0
    var placeholder = ""
    var values : [String]?
}

class ContactUsOtherDropDownItem : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}



class ContactUsScreenShot : Encodable, Decodable {
	
	var is_allow = 0
    var no_of_attachment = 0
	var placeholder = ""
}


class ContactUsQuestion : Encodable, Decodable {
	
	var is_allow = 0
	var placeholder = ""
    var word_limit = "0"
}



class ContactUsOthers : Encodable, Decodable {
	
    var is_allow = 0
    var text = ""
    var query_dropdown = ContactUsOthersQuery()
    var email = ContactUsEmail()
    var attach_screenshot = ContactUsOtherScreenShot()
    var question = ContactUsOtherQuestion()
    var disclaimer = ContactUsOtherQueryDropDownItem()
}

class ContactUsOthersQuery : Encodable, Decodable {
	
	var is_allow = 0
	var placeholder = ""
	var dropdown = ContactUsOtherQueryDropDown()
}

class ContactUsOtherQueryDropDown : Encodable, Decodable {
	
	var is_allow = 0
	var values = Array<ContactUsOtherQueryDropDownItem>()
}

class ContactUsOtherQueryDropDownItem : Encodable, Decodable {
	
	var is_allow = 0
	var text = ""
}

class ContactUsEmail : Encodable, Decodable {
    var is_allow = 0
    var placeholder = ""
}

class ContactUsOtherScreenShot : Encodable, Decodable {
	
	var is_allow = 0
	var placeholder = ""
}


class ContactUsOtherQuestion : Encodable, Decodable {
	
	var is_allow = 0
	var placeholder = ""
    var word_limit = "0"
}
