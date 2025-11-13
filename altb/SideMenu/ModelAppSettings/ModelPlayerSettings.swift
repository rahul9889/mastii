//
//  ModelPlayerSettings.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation


class ModelPlayerSettings: Encodable, Decodable {
	
	var subtitle = 0
	var auto_play_feature = 0
	var auto_play_detail = 0
	var auto_playassets = 0
	var watermarking = Array<Watermark>()
	var free_preview = Array<FreePreview>()
    var player_live_img: PlayerLiveImage?
    var UA_setting: UA_setting?
    var google_ads: Google_Ads_Data?
}

struct Google_Ads_Data: Codable {
    var is_allow: Int?
    var guest: Int?  // Change to Int
    var registered: Int?  // Change to Int
    var subscriber: Int?  // Change to Int
    
    enum CodingKeys: String, CodingKey {
        case is_allow = "is_allow"
        case guest
        case registered
        case subscriber
    }
}


struct PlayerLiveImage: Codable {
    let isAllow: Int?
    let url: String?

    enum CodingKeys: String, CodingKey {
        case isAllow = "is_allow"
        case url
    }
}

class Watermark: Encodable, Decodable {
	
	var is_allow = 0
	var image = ""
	var color = ""
	var disclaimer : String?
	var font = ""
	var position = ""
	var type = ""
}

class FreePreview: Encodable, Decodable {
	
	var is_allow = 0
	var free_preview_duration : String?
}

struct UA_setting: Codable {
    let isAllow: Int?
    let duration_in_sec: Int?
    enum CodingKeys: String, CodingKey {
        case isAllow = "is_allow"
        case duration_in_sec
    }
}
