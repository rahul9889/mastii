//
//  NewContantDetailModal.swift
//  altb
//
//  Created by Multi TV on 16/07/23.
//

import Foundation
import UIKit
//
//class NewContentDetailModal : APIResponse {
//
//    let code : Int?
//    let result  : NewContentDetail?
//
//    private enum CodingKeys: String, CodingKey {
//        case code = "code"
//        case result = "result"
//    }
//
//    init(code : Int, result : NewContentDetail) {
//        self.code = code
//        self.result = result
//        super.init()
//    }
//
//    required init(from decoder: Decoder) throws {
//        let container = try decoder.container(keyedBy: CodingKeys.self)
//        code = try container.decodeIfPresent(Int.self, forKey: .code)
//        result = try container.decode(NewContentDetail.self, forKey: .result)
//        try super.init(from: decoder)
//    }
//
//}


class NewContentDetailModal : APIResponse {
    
    var content_watched : [ContentDetailContent_watched]?
    var favroite_content : ContentDetailFavroite_content?
    
    private enum CodingKeys: String, CodingKey {
        case content_watched = "content_watched"
        case favroite_content = "favroite_content"
    }
    
    init(content_watched : [ContentDetailContent_watched]?, favroite_content : ContentDetailFavroite_content) {
        self.content_watched = content_watched
        self.favroite_content = favroite_content
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        content_watched = try container.decode([ContentDetailContent_watched]?.self, forKey: .content_watched)
        favroite_content = try container.decode(ContentDetailFavroite_content.self, forKey: .favroite_content)
        try super.init(from: decoder)
    }
    
    
}

class ContentDetailContent_watched : Decodable, Encodable {
    
    var duration : Int?
    var id : Int?
    
    
}
class ContentDetailFavroite_content : Decodable, Encodable {
    
    var content_id : [String]?
    var totalcount : Int?
    
    
}
