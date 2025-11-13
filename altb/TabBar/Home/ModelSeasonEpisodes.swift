//
//  ModelSeasonEpisodes.swift
//  altb
//
//  Created by Raju Panwar on 03/11/22.
//

import Foundation

class ModelSeasonEpisodes : APIResponse {
    
    var content = Array<ModelSeasonEpisode>()
    
    private enum CodingKeys: String, CodingKey {
            case content = "content"
        }
    
    init(content : Array<ModelSeasonEpisode>) {
        self.content = content
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
        content = try container.decode([ModelSeasonEpisode].self, forKey: .content)
            try super.init(from: decoder)
        }
}



class ModelSeasonEpisode : NSObject, Decodable, Encodable {
    
    var access_type : String = ""
    var age_group : String = ""
    var categories : String = ""
    var created : String = ""
    var des : String = ""
    var duration : String = ""
    var episode_number : String = ""
    var season_number : String = ""
    var id : String = ""
    var language : String = ""
    var permalink : String = ""
    var season_id : String = ""
    var title : String = ""
    var trailer_url : String? = ""
    var share_url : String = ""
    var url : String = ""
    var hls_url : String = ""
    var is_ad : String = ""
    var ad_url : String = ""
    var season_des: String = ""
    var short_desc : String = ""
    var content_advisory : String = ""
    var is_group = ""
    let groupInfo : ModelSessionInfo?
    var category_ids = Array<String>()
    var thumbs : Array<ModelHomeContentThumbs>?
    var layout_thumbs : Array<ModelHomeContentLayoutThumbs> = Array<ModelHomeContentLayoutThumbs>()
    var download_path : String?
    var fltDownloadProgress : Float? = 0.0
    var sprite_url: video_SpriteUrl?
    var agegroup_description: String = ""
    var agegroup_player_title: String = ""
    
    var is_new_release: String?
    var new_release_name: String?
    var new_release_date: String?

    override init() {
        fltDownloadProgress? = 0.0
        access_type = ""
        age_group = ""
        categories = ""
        created = ""
        des = ""
        ad_url = ""
        duration = ""
        episode_number = ""
        season_number = ""
        id = ""
        language = ""
        permalink = ""
        season_id = ""
        title = ""
        trailer_url = ""
        share_url = ""
        url = ""
        is_ad = ""
        hls_url = ""
        season_des = ""
        short_desc = ""
        content_advisory = ""
        is_group = ""
        groupInfo = ModelSessionInfo()
        category_ids = Array<String>()
        thumbs = Array<ModelHomeContentThumbs>()
        layout_thumbs = Array<ModelHomeContentLayoutThumbs>()
        download_path = ""
        agegroup_description = ""
        agegroup_player_title = ""
        is_new_release = ""
        new_release_name = ""
        new_release_date = ""
        super.init()
    }

}
