//
//  ShortContentResponse.swift
//  altb
//
//  Created by Santanu's MacBook Air on 07/04/25.
//

import Foundation


class ShortContentResponse : APIResponse {
    let code : Int?
    let result : ShortContentResult?

    enum CodingKeys: String, CodingKey {

        case code = "code"
        case result = "result"
    }

    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        code = try values.decodeIfPresent(Int.self, forKey: .code)
        result = try values.decodeIfPresent(ShortContentResult.self, forKey: .result)
        try super.init(from: decoder)
    }
    
    init(code:Int,result: ShortContentResult ) {
        self.code = code
        self.result = result
        super.init()
    }

}

class ShortContentResult : APIResponse {
    let content : [Contents]?
    let offset : Int?
    let totalCount : Int?
    let totalRecord : Int?
    let version : String?

    enum CodingKeys: String, CodingKey {

        case content = "content"
        case offset = "offset"
        case totalCount = "totalCount"
        case totalRecord = "totalRecord"
        case version = "version"
    }

    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        content = try values.decodeIfPresent([Contents].self, forKey: .content)
        offset = try values.decodeIfPresent(Int.self, forKey: .offset)
        totalCount = try values.decodeIfPresent(Int.self, forKey: .totalCount)
        totalRecord = try values.decodeIfPresent(Int.self, forKey: .totalRecord)
        version = try values.decodeIfPresent(String.self, forKey: .version)
        super.init()
    }

    
   
}


class Contents : APIResponse {
   
    let hls_url : String?
    var id : String?
    let layout_thumbs : [ModelHomeContentLayoutThumbs]?
    let share_url : String?
    let title : String?
    let mapping_id : String?
   

    enum CodingKeys: String, CodingKey {

        
        case hls_url = "hls_url"
        case id = "id"
        case layout_thumbs = "layout_thumbs"
        case title = "title"
        case share_url = "share_url"
        case trailer_url = "trailer_url"
        case mapping_id = "mapping_id"
       
    }

    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        hls_url = try values.decodeIfPresent(String.self, forKey: .hls_url)
        id = try values.decodeIfPresent(String.self, forKey: .id)
        layout_thumbs = try values.decodeIfPresent([ModelHomeContentLayoutThumbs].self, forKey: .layout_thumbs)
        share_url = try values.decodeIfPresent(String.self, forKey: .share_url)
        title = try values.decodeIfPresent(String.self, forKey: .title)
        mapping_id = try values.decodeIfPresent(String.self, forKey: .mapping_id)
        super.init()
        
    }

}

