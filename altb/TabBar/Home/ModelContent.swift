//
//  ModelContent.swift
//  altb
//
//  Created by Raju Panwar on 13/10/22.
//

import Foundation
import UIKit

class ModelContent : APIResponse {
    
    var content : ModelContentDetail
    
    private enum CodingKeys: String, CodingKey {
            case content = "content"
        }
    
    init(content : ModelContentDetail) {
        self.content = content
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
        content = try container.decode(ModelContentDetail.self, forKey: .content)
            try super.init(from: decoder)
        }
}


class ModelContentDetail : NSObject, Decodable, Encodable {
    
    var access_type : String = ""
    var age_group : String = ""
    var agegroup_description : String = ""
    var agegroup_player_title : String = ""
    var categories : String = ""
    var cid : String = ""
    var created : String = ""
    var des : String = ""
    var season_number : String = ""
    var dislike_count : String = ""
    var download_expiry : String = ""
    var download_path : String = ""
    var duration : String = ""
    var play_duration : String = ""
    var episode_number : String = ""
    var id : String = ""
    var permalink : String = ""
    var publish_date : String = ""
    var rating : Int = 0
    var season_id : String = ""
    var share_url : String = ""
    var title : String = ""
    var trailer_url : String? = ""
    var url : String = ""
    var likes_count : String = ""
    var short_desc : String = ""
    var content_advisory : String = ""
    var is_group = ""
    var is_live: Int? = 0
    let groupInfo : ModelSessionInfo?
    var category_ids: Array<String>? = []
    let meta : ModelContentDetailMeta?
    var thumbs : Array<ModelHomeContentThumbs>?
    var media_type : String?
    var skip_duration : Array<SkipDuration>?
    var ad_url :String?
    var ad_tag : Array<adsTags>?
    var hls_url : String = ""
    var is_watchlist :String = ""
    var replay : String = ""
    var context : String = ""
    var theme : String = ""
    var impact : String = ""
    var target_audience : String = ""
    var series_title : String = ""
    var season_des : String = ""
    var season_title : String = ""
    var sprite_url : video_SpriteUrl?
    var genre: [Genre] = []
    var layout_thumbs: [ModelHomeContentLayoutThumbs]?

    override init() {
        access_type = ""
        age_group = ""
        agegroup_description = ""
        agegroup_player_title = ""
        categories = ""
        cid = ""
        created = ""
        des = ""
        season_number = ""
        dislike_count = ""
        download_expiry = ""
        download_path = ""
        duration = ""
        play_duration = ""
        episode_number = ""
        id = ""
        permalink = ""
        publish_date = ""
        rating = 0
        season_id = ""
        share_url = ""
        title = ""
        trailer_url = ""
        url = ""
        likes_count = ""
        short_desc = ""
        content_advisory = ""
        is_group = ""
        is_live = 0
        groupInfo = ModelSessionInfo()
        category_ids = []
        meta = nil
        thumbs = Array<ModelHomeContentThumbs>()
        media_type = ""
        skip_duration = Array<SkipDuration>()
        ad_url = ""
        genre = Array<Genre>()
        ad_tag = Array<adsTags>()
        hls_url = ""
        is_watchlist = ""
        replay = ""
        context = ""
        theme = ""
        impact = ""
        target_audience = ""
        series_title = ""
        season_des = ""
        season_title = ""
        sprite_url = video_SpriteUrl()
        super.init()
    }

    
}
class Genre: Decodable, Encodable {
    let genre_name: String
    let id: String
    
}

class adsTags : Decodable, Encodable {
    
    var Network : String?
    var skip : String?
    var skip_duration : String?
    var url : String?
    var type : String?
    var tags : Array<String>?
}

class SkipDuration : Decodable, Encodable {
    
    var end = ""
    var start = ""
    var title = ""
}

class ModelGenreList : Decodable, Encodable {
    
    var id = ""
    var genre_name = ""
}

class ModelSessionInfo : Decodable, Encodable {
    
    var id = ""
    var name = ""
   // var global_thumb = Array<ModelImages>()
    var child: Array<ModelSessionChild>? = Array<ModelSessionChild>()
}

class ModelImages: Decodable, Encodable {
    
    var layout : String?
    var image_size : Array<ModelThumbImageSize>?
    var platform = ""
    
    init(layout : String, image_size : Array<ModelThumbImageSize>, platform: String) {
        
        self.layout = layout
        self.image_size = image_size
        self.platform = platform
    }
}

class ModelSessionChild : Decodable, Encodable {
    
    var id = ""
    var title = ""
    var banner : [ModelImages]?
//    var thumbs = Array<ModelThumbs>()
    var episode_arrays = Array<ModelEpisode>()
    var total_episode = 0
}

class ModelEpisode : Decodable, Encodable {
    
    var limit = ""
    var long_title = ""
    var offset = ""
    var short_title = ""
}


class ModelContentDetailMeta : Decodable, Encodable {
    
    let all_cast : Array<ModelContentDetailActor>?
    var award : String = ""
    var country : String = ""
    var director : String = ""
    var drm : String = ""
    var episodnumber : String = ""
    var Imdb_rating : String = ""
    var imbd_id : String = ""
    var language : String = ""
    var music_director : String = ""
    var producer : String = ""
    var production : String = ""
    var released : String = ""
    var star_cast : String = ""
    var type : String = ""
    var writer : String = ""
    var year : String = ""
    var genre : String = ""
    var plot : String = ""
    
    init(all_cast : Array<ModelContentDetailActor>, award : String, country : String, director : String, drm : String, episodnumber : String, Imdb_rating : String, imbd_id : String, language : String, music_director : String, producer : String, production : String, released : String, star_cast : String, type : String, writer : String, year : String, genre : String, plot : String) {
        
        self.all_cast = all_cast
        self.award = award
        self.country = country
        self.director = director
        self.drm = drm
        self.episodnumber = episodnumber
        self.Imdb_rating = Imdb_rating
        self.imbd_id = imbd_id
        self.language = language
        self.music_director = music_director
        self.producer = producer
        self.production = production
        self.released = released
        self.star_cast = star_cast
        self.type = type
        self.writer = writer
        self.year = year
        self.genre = genre
        self.plot = plot
    }
}

class ModelContentDetailActor : Decodable, Encodable {
    
    var image : String = ""
    var name : String = ""
    var type : String = ""
    var description : String = ""
    
    init(image : String, name : String, type : String, description: String) {
        
        self.image = image
        self.name = name
        self.type = type
        self.description = description
    }
}
