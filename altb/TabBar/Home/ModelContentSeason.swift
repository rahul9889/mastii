//
//  ModelContentSeason.swift
//  altb
//
//  Created by Raju Panwar on 31/01/23.
//

import Foundation


class ModelContentSeason : APIResponse {
    
    let content : [ModelContentSeasonDetail]
    
    private enum CodingKeys: String, CodingKey {
            case content = "content"
        }
    
    init(content : [ModelContentSeasonDetail]) {
        self.content = content
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
        content = try container.decode([ModelContentSeasonDetail].self, forKey: .content)
            try super.init(from: decoder)
        }
}




class ModelContentSeasonDetail : Decodable, Encodable {
    
    var access_type : String = ""
    var age_group : String = ""
    var categories : String = ""
//    var cid : String = ""
    var created : String = ""
    var des : String = ""
//    var dislike_count : String = ""
    var download_expiry : String = ""
//    var download_path : String = ""
    var duration : String = ""
    var episode_number : String = ""
    var season_desc = ""
    var id : String = ""
    var permalink : String = ""
    var publish_date : String = ""
    var rating : Int = 0
    var season_id : String = ""
    var share_url : String = ""
    var title : String = ""
    var trailer_url : String? = ""
    var url : String = ""
//    var likes_count : String = ""
    var short_desc : String = ""
    var content_advisory : String = ""
    var is_group = ""
    let groupInfo : ModelSessionInfo?
    var category_ids = Array<String>()
    let meta : ModelContentDetailMeta?
    var thumbs : Array<ModelHomeContentThumbs>?
    var hls_url : String = ""
}
