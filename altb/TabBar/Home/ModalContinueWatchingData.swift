//
//  ModalContinueWatchingData.swift
//  altb
//
//  Created by Multi TV on 05/07/23.
//

import Foundation

class ModalContinueWatchingData : APIResponse {
    var _id : String?
//    var content : [modalContinueWatchingContent]?
//    var content : [ModelHomeCategoryContent]?
    var content : Array<ModelHomeCategoryContent>?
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

class ModalGenreData : APIResponse {
    var id : String?
    var genre_name : String?
    var index : String?
    var thumb : String?
    var content : Array<ModelHomeCategoryContent>?
    
    private  enum CodingKeys: String, CodingKey {
        
        case id = "id"
        case genre_name = "genre_name"
        case index = "index"
        case content = "content"
        case thumb = "thumb"
    }
    
    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(String.self, forKey: .id)
        genre_name = try values.decode(String.self, forKey: .genre_name)
        index = try values.decodeIfPresent(String.self, forKey: .index)
        thumb = try values.decodeIfPresent(String.self, forKey: .thumb)
        content = try values.decode([ModelHomeCategoryContent].self, forKey: .content)
        try super.init(from: decoder)
    }
    
}

class modalContinueWatchingContent : Decodable {
    
    var access_type : String = ""
    var age_group : String = ""
    var audio_type : String = ""
    var banner_url : String = ""
    var cat_thumb : String = ""
    var categories : String = ""
    var category_ids : [String]?
    var content_advisory : String = ""
    var content_publish = Array<ModalContentPublish>()
    var created : String = ""
    var des : String = ""
    var drm : String = ""
    var duration : String = ""
    var episode_number : String = ""
    var favorite_count : String = ""
    var genre  = Array<ModelContinueWatchingGenre>()
    var gif : String = ""
//    var groupInfo : ContinueWatchingGroupInfo?
    var hls_url : String = ""
    var id : String = ""
    var is_favourite : String = ""
    var is_group : String = ""
    var is_live : Int = 0
    var k_id : String = ""
    var layout_thumbs = Array<ModelContinueWatchingContentLayoutThumbs>()
    var layout_thumbs1 : String?
    var likes_count : String = ""
    var mature_content : String = ""
    var media_type : String = ""
    var meta_genre : String = ""
    var meta_language : String = ""
    var meta_year : String = ""
    var multiple_layout : String?
    var partner_id : String = ""
    var permalink : String = ""
    var play_duration : String = ""
    var price = Array<ModalContinueWatchingPrice>()
    var rating : String = ""
    var season_des : String = ""
    var season_id : String = ""
    var season_number : String = ""
    var season_title : String = ""
    var series_des : String = ""
    var series_id : String = ""
    var series_title : String = ""
    var short_desc : String = ""
    var source : String = ""
    var sprite_url : ModalContinueWatchingSpriteUrl?
//    var thumbs = Array< ModelContinueWatchingContentThumbs>()
    var title : String = ""
    var trailer_url : String = ""
    var url : String = ""
    var watch : String = ""
    var webgif_thumbs : String?


    init(access_type : String, age_group : String, audio_type : String, banner_url : String, cat_thumb : String, categories : String, category_ids : [String], content_advisory : String, content_publish : Array<ModalContentPublish>, created : String, des : String, drm : String, duration : String, episode_number : String, favorite_count : String, genre : Array<ModelContinueWatchingGenre>, gif: String, groupInfo : ContinueWatchingGroupInfo, hls_url : String, id : String, is_favourite : String, is_group : String, is_live : Int, k_id : String, layout_thumbs : Array<ModelContinueWatchingContentLayoutThumbs>, layout_thumbs1 : String, likes_count : String, mature_content : String, media_type : String, meta_genre : String, meta_language : String, meta_year : String, multiple_layout : String, partner_id : String, permalink : String, play_duration : String, price : Array<ModalContinueWatchingPrice>, rating : String, season_des : String, season_id : String, season_number : String, season_title : String, series_des : String, series_id : String, series_title : String, short_desc : String, source : String, sprite_url : ModalContinueWatchingSpriteUrl, thumbs : Array<ModelContinueWatchingContentThumbs>, title : String, trailer_url : String, url : String, watch : String,webgif_thumbs : String ) {
        
        self.access_type = access_type
        self.age_group = age_group
        self.audio_type = audio_type
        self.banner_url = banner_url
        self.cat_thumb = cat_thumb
        self.categories = categories
        self.category_ids = category_ids
        self.content_advisory = content_advisory
        self.content_publish = content_publish
        self.created = created
        self.des = des
        self.drm = drm
        self.duration = duration
        self.episode_number = episode_number
        self.favorite_count = favorite_count
        self.category_ids = category_ids
        self.genre = genre
        self.gif = gif
//        self.groupInfo = groupInfo
        self.hls_url = hls_url
        self.id = id
        self.is_favourite = is_favourite
        self.is_group = is_group
        self.is_live = is_live
        self.k_id = k_id
        self.layout_thumbs = layout_thumbs
        self.layout_thumbs1 = layout_thumbs1
        self.likes_count = likes_count
        self.mature_content = mature_content
        self.media_type = media_type
        self.meta_genre = meta_genre
        self.meta_language = meta_language
        self.meta_year = meta_year
        self.multiple_layout = multiple_layout
        self.partner_id = partner_id
        self.permalink = permalink
        self.play_duration = play_duration
        self.price = price
        self.rating = rating
        self.season_des = season_des
        self.season_id = season_id
        self.season_number = season_number
        self.season_title = season_title
        self.series_des = series_des
        self.series_id = series_id
        self.series_title = series_title
        self.short_desc = short_desc
        self.source = source
        self.sprite_url = sprite_url
//        self.thumbs = thumbs
        self.title = title
        self.trailer_url = trailer_url
        self.url = url
        self.watch = watch
       self.webgif_thumbs = webgif_thumbs
        
    }
    
}

class ModalContentPublish : Decodable {
    var country_code : String = ""
    var country_name : String = ""
    var expiry : String = ""
    var publish : String = ""
    
    init(country_code : String, country_name : String, expiry : String, publish : String) {
        self.country_code = country_code
        self.country_name = country_name
        self.expiry = expiry
        self.publish = publish
    }
}
class ModalContinueWatchingPrice : Decodable {
    
    var amount : String = ""
    var currency : String = ""
    var discount_amt : String = ""
    var duration : String = ""
    var duration_type : String = ""
    var type : String = ""
    
    init(amount : String, currency : String, discount_amt : String, duration : String, duration_type : String, type : String) {
        self.amount = amount
        self.currency = currency
        self.discount_amt = discount_amt
        self.duration = duration
        self.duration_type = duration_type
        self.type = type
    }
    
}
class ModalContinueWatchingSpriteUrl : Decodable {
    let tv : String?
    let web : String?
        
    init(tv : String, web : String) {
        self.tv = tv
        self.web = web
    }
    
}
class ModelContinueWatchingGenre : Decodable, Encodable {
    var genre_name = ""
    var id = ""
    
    init(genre_name : String, id : String) {
        self.genre_name = genre_name
        self.id = id
    }
}

class ContinueWatchingGroupInfo : Decodable, Encodable {
    
//    var child  = Array<ContinueWatchingChild>()
    var episode : String = ""
    var global_thumb : Array<ModelContinueWatchingContentLayoutThumbs>?
    var id : String = ""
    var name : String?
    var season_banner : Array<ModelContinueWatchingContentLayoutThumbs>?
    var season_number : String = ""
    var thumbs : Array<ModelHomeContentLayoutThumbs>?

    
    init(child : Array<ContinueWatchingChild>, episode : String, global_thumb :Array<ModelContinueWatchingContentLayoutThumbs>?, id : String, name : String, season_banner :Array<ModelContinueWatchingContentLayoutThumbs>?, season_number : String, thumbs : Array<ModelHomeContentLayoutThumbs>?) {
//        self.child = child
        self.episode = episode
        self.global_thumb = global_thumb
        self.id = id
        self.name = name
        self.season_banner = season_banner
        self.season_number = season_number
        self.thumbs = thumbs
        
    }
}
class ModelContinueWatchingContentLayoutThumbs : Decodable, Encodable {
    var id : String?
    var platform : String?
    var layout : String?
    var image_size : Array<ModelContinueWatchingThumbImageSize>?
    
    init(id : String, platform : String, layout : String, image_size : Array<ModelContinueWatchingThumbImageSize>) {
        self.id = id
        self.platform = platform
        self.layout = layout
        self.image_size = image_size
    }
}

class ModelContinueWatchingThumbImageSize : Decodable, Encodable {
    
    var height : String = ""
    var identifier : String = ""
    var url : String = ""
    var width : String = ""
    
    init(height : String, identifier : String, url : String, width : String) {
        
        self.height = height
        self.identifier = identifier
        self.url = url
        self.width = width
    }
}
class ModelContinueWatchingThumbs : Decodable, Encodable {
    
    var name : String?
    var thumb  : ContinueWatchingThumb?
   
    init(name : String, thumb : ContinueWatchingThumb?) {
       self.name = name
        self.thumb = thumb
    
    }
}

class ContinueWatchingThumb : Decodable, Encodable {
    var large : String = ""
    var medium : String = ""
    var small : String = ""
    
    init(large : String, medium : String, small :String) {
        self.large = large
        self.medium = medium
        self.small = small
    }
}

class ContinueWatchingChild : Decodable, Encodable {
    var banner = Array<ContinueWatchingBanner>()
    var episode_arrays = Array<ContinueWatchingEpisode>()
    var id : String = ""
    var season_number : String = ""
    var thumbs = Array< ModelContinueWatchingContentThumbs>()
    var title : String = ""
    var total_episode : Int = 0

    init(banner : Array<ContinueWatchingBanner>, episode_arrays : Array<ContinueWatchingEpisode>, id : String, season_number : String, thumbs : Array<ModelContinueWatchingContentThumbs>, title : String, total_episode : Int) {
        self.banner = banner
        self.episode_arrays = episode_arrays
        self.id = id
        self.season_number = season_number
        self.thumbs = thumbs
        self.title = title
        self.total_episode = total_episode
        
        
    }
}

class ContinueWatchingBanner : Decodable, Encodable {
    var id : String = ""
    var image_size : Array<ModelContinueWatchingThumbImageSize>?
    var layout : String = ""
    var platform : String = ""
    
    
    init(id : String, image_size : Array<ModelContinueWatchingThumbImageSize>, layout : String, platform : String) {
        self.id = id
        self.image_size = image_size
        self.layout = layout
        self.platform = platform
    }
}

class ContinueWatchingEpisode : Decodable, Encodable {
    var limit : String = ""
    var long_title : String = ""
    var offset : String = ""
    var short_title : String = ""
    
    init(limit : String, long_title : String, offset : String, short_title : String) {
        self.limit = limit
        self.long_title = long_title
        self.offset = offset
        self.short_title = short_title
    }
}


class ModelContinueWatchingContentThumbs : Decodable, Encodable {
    
    var name : String?
    var thumb : ModelHomeContentThumb
    
    init(name : String, slider : String, thumb : ModelHomeContentThumb) {
        self.name = name
        self.thumb = thumb
    }
}
