//
//  HomeLanguageModal.swift
//  altb
//
//  Created by Multi TV on 06/07/23.
//

import Foundation

class ModalHomeLanguageData : APIResponse {
    var _id : String?
//    var content : [modalContinueWatchingContent]?
    var content : [ModelHomeCategoryContent]?
    var user_id : String?
    
    private  enum CodingKeys: String, CodingKey {
        
        case _id = "_id"
        case content = "content"
        case user_id = "user_id"
    }
    
    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        _id = try values.decodeIfPresent(String.self, forKey: ._id)
        content = try values.decode([ModelHomeCategoryContent].self, forKey: .content)
        user_id = try values.decodeIfPresent(String.self, forKey: .user_id)
        
        try super.init(from: decoder)
    }
}


class ModelShowResult : APIResponse {
    var code : Int = 0
//    var content : [modalContinueWatchingContent]?
    var result: ModelShowData?
    
    private  enum CodingKeys: String, CodingKey {
        
        case code = "code"
        case result = "result"
    }
    
    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        code = try values.decode(Int.self, forKey: .code)
        result = try values.decode(ModelShowData.self, forKey: .result)
        try super.init(from: decoder)
    }
    
}

class ModelShowData : APIResponse {
    var content = [ModelHomeCategoryContent]()
    var offset: Int = 0
    var totalCount: Int = 0
    
    private  enum CodingKeys: String, CodingKey {
        
        case content = "content"
        case offset = "offset"
        case totalCount = "totalCount"
    }
    
    init(content : [ModelHomeCategoryContent], offset: Int, totalCount: Int) {
        
        self.content = content
        self.offset = offset
        self.totalCount = totalCount
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        offset = try values.decode(Int.self, forKey: .offset)
        totalCount = try values.decode(Int.self, forKey: .totalCount)
        content = try values.decode([ModelHomeCategoryContent].self, forKey: .content)
        try super.init(from: decoder)
    }
    
}
