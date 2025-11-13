//
//  LoginUsser.swift
//  altb
//
//  Created by Shubhasheesh Patel on 27/10/22.
//

import Foundation

/*
 {
   "id": 850746,
   "otp": "6297",
   "username": "",
   "first_name": "",
   "last_name": "",
   "gender": "",
   "location": "",
   "address": "",
   "lat": "",
   "long": "",
   "contact_no": "",
   "dob": "11/19/2022",
   "email": "kamlesh23@gmail.com",
   "about_me": "",
   "age_group": "0-0",
   "image": "",
   "status": "active",
   "option_code": "",
   "provider": "",
   "country": "india",
   "country_code": "",
   "city": "",
   "state": "",
   "is_parental": 1,
   "restriction_level": 0,
   "check_sms": "0",
   "check_email": "0",
   "check_push": "0",
   "check_whatsapp": "0",
   "is_mail_verify": "0"
 }
 */
class LoginUser : NSObject, Encodable, Decodable, NSCoding {
    
    var id : Int64 = 0
    var otp : String = ""
    var username : String = ""
    var first_name : String = ""
    var last_name : String = ""
    var contact_no : String = ""
    var email : String = ""
    var about_me : String = ""
    var provider : String = ""
    var status : String = ""
    
    var gender :String = ""
    var location : String = ""
    var lat :String = ""
    var long :String = ""
    var dob : String?
    var age_group :String = ""
    var image :String = ""
    var option_code : String = ""
    var country : String = ""
    var country_code : String = ""
    var city : String = ""
    var state : String = ""
    var is_parental : Int = 0
    var restriction_level : Int = 0
    var restriction_title : String = ""

    var check_sms : String = ""
    var check_email : String = ""
    var check_push : String = ""
    var check_whatsapp : String = ""
    var is_mail_verify : String = ""
    
    var password : String?
    
    var login_type : String = ""

    var address: String = ""
    init(id : Int64, about_me : String, contact_no : String, email : String, first_name : String, last_name : String, username : String, otp : String, provider : String, status : String, gender :String, location : String, lat :String, long :String, dob : String, age_group :String, image :String, option_code : String, country : String, country_code : String, city : String, state : String, is_parental : Int, restriction_level : Int, check_sms : String, check_email : String, check_push : String,check_whatsapp : String,is_mail_verify : String, password:String, restriction_title : String, login_type:String) {
        
        self.id = id
        self.about_me = about_me
        self.contact_no = contact_no
        self.email = email
        self.first_name = first_name
        self.last_name = last_name
        self.otp = otp
        self.provider = provider
        self.status = status
        self.username = username
        
        self.gender = gender
        self.location = location
        self.lat = lat
        self.long = long
        self.dob = dob
        self.age_group = age_group
        self.image = image
        self.option_code = option_code
        self.country = country
        self.country_code = country_code
        self.city = city
        self.state = state
        self.is_parental = is_parental
        self.restriction_level = restriction_level
        self.check_sms = check_sms
        self.check_email = check_email
        self.check_push = check_push
        self.check_whatsapp = check_whatsapp
        self.is_mail_verify = is_mail_verify
        
        self.password = password
        self.restriction_title = restriction_title
        self.login_type = login_type
    }
    
    func encode(with coder: NSCoder) {
        
    }
    
    required init?(coder: NSCoder) {
        
    }
}
