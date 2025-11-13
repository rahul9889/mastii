//
//  ModelStream.swift
//  altb
//
//  Created by Mukul Chauhan  on 17/08/23.
//

import Foundation
import UIKit

class ModelStreamResult : APIResponse {
    
    var drm: String = ""
    var id: String = ""
    var k_id: String = ""
    var played_duration: Int = 0
    var price_type: String = ""
    var url: String = ""
    
    private enum CodingKeys: String, CodingKey {
        case drm = "drm"
        case id = "id"
        case k_id = "k_id"
        case played_duration = "played_duration"
        case price_type = "price_type"
        case url = "url"
    }
    
    init(drm:String, id:String, k_id:String, played_duration:Int, price_type:String, url:String) {
        self.drm = drm
        self.id = id
        self.k_id = k_id
        self.played_duration = played_duration
        self.price_type = price_type
        self.url = url
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        drm = try container.decode(String.self, forKey: .drm)
        id = try container.decode(String.self, forKey: .id)
        k_id = try container.decode(String.self, forKey: .k_id)
        played_duration = try container.decode(Int.self, forKey: .played_duration)
        price_type = try container.decode(String.self, forKey: .price_type)
        url = try container.decode(String.self, forKey: .url)
        try super.init(from: decoder)
    }
}
