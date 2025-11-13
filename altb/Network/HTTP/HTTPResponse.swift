//
//  HTTPResponse.swift
//  altb
//
//  Created by Raju Panwar on 29/09/22.
//

import Foundation


class APIResponse: Decodable {
    
    init() {
        
    }
}

class HTTPResponse: APIResponse {
    
    let code: Int
    let result: String?
    let error: String?
    let msg : String?
    let user_id : Int?
    
    private enum CodingKeys: String, CodingKey {
        case code = "code"
        case result = "result"
        case error = "error"
        case msg = "msg"
        case user_id = "user_id"
    }
    
    init(user_id : Int, code : Int, result : String, error : String, msg : String) {
        self.code = code
        self.result = result
        self.error = error
        self.msg = msg
        self.user_id = user_id
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        code = try container.decode(Int.self, forKey: .code)
        result = try? container.decode(String.self, forKey: .result)
        error = try? container.decode(String.self, forKey: .error)
        msg = try? container.decode(String.self, forKey: .msg)
        user_id = try? container.decode(Int.self, forKey: .user_id)
        try super.init(from: decoder)
    }
}

struct ModelTransactions: Decodable {
    var billing_history : [ModelTransactionHistory]?
   
    init(billing_history : [ModelTransactionHistory]) {
        self.billing_history = billing_history
    }
}


struct ModelTransactionHistory: Decodable {
    var created : String = ""
    var order_id: String = ""
    var package_title: String = ""
    var payment_mode: String = ""
    var exp_date: String = ""
    var item_id: String = ""
    var invoice_link: String = ""
    var amount: String = ""
    var currency: String = ""
    var transaction_id: String = ""
    var payment_status: String = ""
    var start_date: String = ""
    var pg_ref_id: String = ""
    var auto_renew: String = ""
    var is_cancelled: String = ""
    var status: String = ""
    
    init(created : String, order_id : String, package_title : String, payment_mode : String, exp_date : String, item_id : String, package_mode : String, invoice_link:String, amount:String, currency: String, transaction_id:String, payment_status:String, start_date:String, pg_ref_id:String, auto_renew:String, is_cancelled:String, status:String) {
    
        self.created = created
        self.order_id = order_id
        self.package_title = package_title
        self.payment_status = payment_status
        self.payment_mode = payment_mode
        self.exp_date = exp_date
        self.item_id = item_id
        self.invoice_link = invoice_link
        self.amount = amount
        self.currency = currency
        self.transaction_id = transaction_id
        self.start_date = start_date
        self.pg_ref_id = pg_ref_id
        self.auto_renew = auto_renew
        self.is_cancelled = is_cancelled
        self.status = status
    }
}
