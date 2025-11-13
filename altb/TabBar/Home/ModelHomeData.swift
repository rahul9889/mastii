//
//  ModelHomeData.swift
//  altb
//
//  Created by Raju Panwar on 12/10/22.
//

import Foundation

class ModelHomeData : APIResponse {
	
	let dashboard : ModelHomeDashboard
    var display_offset : Int = 0
    var cat_id : String?
    var display_count : Int = 0
    
	private enum CodingKeys: String, CodingKey {
			case dashboard = "dashboard"
            case display_offset = "display_offset"
            case display_count = "display_count"
            case cat_id = "cat_id"
            case rental = "rental"
		}
	
    init(dashboard : ModelHomeDashboard, display_offset:Int, cat_Id : String,display_count : Int) {
		self.dashboard = dashboard
        self.display_offset = display_offset
        self.cat_id = cat_Id
        self.display_count = display_count
		super.init()
	}
	
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        dashboard = try container.decode(ModelHomeDashboard.self, forKey: .dashboard)
        display_offset = try container.decode(Int.self, forKey: .display_offset)
        display_count = try container.decode(Int.self, forKey: .display_count)
        cat_id = try container.decode(String.self, forKey: .cat_id)

        try super.init(from: decoder)
    }
}

class ModelHomeDashboard : Decodable {
    
    var home_category = Array< ModelHomeCategory>()
    
    //	private enum CodingKeys: String, CodingKey {
    //        case home_category = "home_category"
    //        case display_offset = "display_offset"
    //    }
    //
    //    init(home_category : Array< ModelHomeCategory>, display_offset:Int) {
    //        self.home_category = home_category
    //        self.display_offset = display_offset
    //    }
    //
    //	required init(from decoder: Decoder) throws {
    //        let container = try decoder.container(keyedBy: CodingKeys.self)
    //		home_category = try container.decode([ModelHomeCategory].self, forKey: .home_category)
    //        display_offset = try container.decode(Int.self, forKey: .display_offset)
    //     }
    
}

class ModelHomeCategory : APIResponse {
	
	var cat_id : String = ""
	var cat_name : String = ""
	var category_type : String = ""
	var auto_play : String = ""
	var thumb : String = ""
	var ad_url : String = ""
	var multiple_layout = Array<ModelMultipleLayout>()
	var cat_cntn = Array<ModelHomeCategoryContent>()
    let bingeit_image: [String]
    var replay : String = ""
//	var layout_thumbs = Array<ModelHomeContentLayoutThumbs>()
    
    private enum CodingKeys: String, CodingKey {
        case cat_id = "cat_id"
        case cat_name = "cat_name"
        case category_type = "category_type"
        case auto_play = "auto_play"
        case thumb = "thumb"
        case ad_url = "ad_url"
        case multiple_layout = "multiple_layout"
        case cat_cntn = "cat_cntn"
        case bingeit_image = "bingeit_image"
        case replay = "replay"
    }
	
    init(cat_id : String, cat_name : String, category_type : String, auto_play : String, thumb : String, ad_url : String, multiple_layout : Array<ModelMultipleLayout>, cat_cntn : Array<ModelHomeCategoryContent>, bingeit_image: [String]) {
		
		self.cat_id = cat_id
		self.cat_name = cat_name
		self.category_type = category_type
		self.auto_play = auto_play
		self.thumb = thumb
		self.ad_url = ad_url
		self.multiple_layout = multiple_layout
		self.cat_cntn = cat_cntn
        self.bingeit_image = bingeit_image
        super.init()
	}
    
    required init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
        cat_id = try container.decode(String.self, forKey: .cat_id)
        cat_name = try container.decode(String.self, forKey: .cat_name)
        category_type = try container.decode(String.self, forKey: .category_type)
        auto_play = try container.decode(String.self, forKey: .auto_play)
        thumb = try container.decode(String.self, forKey: .thumb)
        ad_url = try container.decode(String.self, forKey: .ad_url)
        multiple_layout = try container.decode(Array<ModelMultipleLayout>.self, forKey: .multiple_layout)
//        if category_type != "genre"{
            cat_cntn = try container.decode(Array<ModelHomeCategoryContent>.self, forKey: .cat_cntn)
//        }
//        else{
//            cat_cntn = try container.decode(Array<ModelHomeCategoryContent>.self, forKey: .cat_cntn)
//        }
        bingeit_image = try container.decode([String].self, forKey: .bingeit_image)
        replay = try container.decode(String.self, forKey: .cat_id)
        try super.init(from: decoder)
    }
    
}


class ModelMultipleLayout : Decodable {
	
	var layout : String = ""
	var platform : String = ""
	var slider : String = ""
	
	init(layout : String, platform : String, slider : String) {
        
		self.layout = layout
		self.platform = platform
		self.slider = slider
        
	}
}

class ModelHomeCategoryContent: Decodable, Encodable {
    var id: String = ""
    var access_type: String?
    var created: String?
    var des: String?
    var age_group: String?
    var category_ids: [String]?
    var duration: String?
    var play_duration: String?
    var categories : String = ""
    var favorite_count: String?
    var is_ad: String?
    var drm : String = ""
    var ad_url: String?
    var likes_count: String?
    var mature_content: String?
    var rating: String?
    var season_id: String?
    var trailer_url: String?
    var content_publish: [ContentPublishItem]?
    var genre: [ModelGenre]?
    var thumbs: [ModelHomeContentThumbs]?
    var layout_thumbs: [ModelHomeContentLayoutThumbs]?
    var is_group: String = ""
    var groupInfo: ContentGroupInfo?
    var url: String?
    var hls_url: String?
    var season_title: String?
    var series_title: String?
    var title: String?
    var sprite_url: video_SpriteUrl?
    var agegroup_player_title: String?
    var is_new_release: String?
    var new_release_date: String?
    var new_release_name: String?

    
    private enum CodingKeys: String, CodingKey {
        case id = "id"
        case access_type = "access_type"
        case created = "created"
        case des = "des"
        case age_group = "age_group"
        case category_ids = "category_ids"
        case duration = "duration"
        case play_duration = "play_duration"
        case favorite_count = "favorite_count"
        case categories  = "categories"
        case is_ad = "is_ad"
        case drm = "drm"
        case ad_url = "ad_url"
        case likes_count = "likes_count"
        case mature_content = "mature_content"
        case rating = "rating"
        case season_id = "season_id"
        case trailer_url = "trailer_url"
        case content_publish = "content_publish"
        case genre = "genre"
        case thumbs = "thumbs"
        case layout_thumbs = "layout_thumbs"
        case is_group = "is_group"
        case groupInfo = "groupInfo"
        case url = "url"
        case hls_url = "hls_url"
        case season_title = "season_title"
        case series_title = "series_title"
        case title = "title"
        case sprite_url = "sprite_url"
        case agegroup_player_title = "agegroup_player_title"
        case is_new_release = "is_new_release"
        case new_release_date = "new_release_date"
        case new_release_name = "new_release_name"
    }
}

class video_SpriteUrl :Decodable, Encodable {
    var tv : String?
    var web : String?
}


class ModelHomeCategoryContentNew : APIResponse {
    
    var id : String = ""
    var access_type : String = ""
    var created : String = ""
    var des : String = ""
    var age_group : String = ""
    var category_ids = Array<String>()
    var duration : String = ""
    var play_duration : String = ""
    var favorite_count : String = ""
    var like_count : String = ""
    var mature_content : String = ""
//    var rating : String = ""
    var season_id : String = ""
    var trailer_url : String = ""
    var content_publish : Array<ContentPublishItem>?
    var genre : Array<ModelGenre>?
    var thumbs : Array<ModelHomeContentThumbs>?
    var layout_thumbs : Array<ModelHomeContentLayoutThumbs>?
    var is_group :String = ""
    var groupInfo : ContentGroupInfo?
    var url : String = ""
    var hls_url : String = ""
    var season_title : String = ""
    var series_title : String = ""
    var title : String = ""
    
    private  enum CodingKeys: String, CodingKey {
        
        case id = "id"
        case access_type = "access_type"
        case created  = "created"
        case des = "des"
        case age_group = "age_group"
        case category_ids = "category_ids"
        case duration = "duration"
        case play_duration = "play_duration"
        case favorite_count = "favorite_count"
        case like_count = "like_count"
        case mature_content = "mature_content"
//        case rating = "rating"
        case season_id = "season_id"
        case trailer_url = "trailer_url"
        case content_publish = "content_publish"
        case genre = "genre"
        case thumbs = "thumbs"
        case layout_thumbs = "layout_thumbs"
        case is_group = "is_group"
        case groupInfo = "groupInfo"
        case url = "url"
        case hls_url = "hls_url"
        case season_title = "season_title"
        case series_title = "series_title"
        case title = "title"
    }
    
    required init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(String.self, forKey: .id)
        access_type = try values.decode(String.self, forKey: .access_type)
        created  = try values.decode(String.self, forKey: .created)
        des = try values.decode(String.self, forKey: .des)
        age_group = try values.decode(String.self, forKey: .age_group)
        category_ids = try values.decode(Array<String>.self, forKey: .category_ids)
        duration = try values.decode(String.self, forKey: .duration)
        play_duration = try values.decode(String.self, forKey: .play_duration)
        favorite_count = try values.decode(String.self, forKey: .favorite_count)
        like_count = try values.decode(String.self, forKey: .like_count)
        mature_content = try values.decode(String.self, forKey: .mature_content)
//        rating = try values.decode(String.self, forKey: .rating)
        season_id = try values.decode(String.self, forKey: .season_id)
        trailer_url = try values.decode(String.self, forKey: .trailer_url)
        content_publish = try values.decode(Array<ContentPublishItem>.self, forKey: .content_publish)
        genre = try values.decode(Array<ModelGenre>.self, forKey: .genre)
        thumbs = try values.decode(Array<ModelHomeContentThumbs>.self, forKey: .thumbs)
        layout_thumbs = try values.decode(Array<ModelHomeContentLayoutThumbs>.self, forKey: .layout_thumbs)
        is_group = try values.decode(String.self, forKey: .is_group)
        groupInfo = try values.decode(ContentGroupInfo.self, forKey: .groupInfo)
        url = try values.decode(String.self, forKey: .url)
        hls_url = try values.decode(String.self, forKey: .hls_url)
        season_title = try values.decode(String.self, forKey: .season_title)
        series_title = try values.decode(String.self, forKey: .series_title)
        title = try values.decode(String.self, forKey: .title)
        
        try super.init(from: decoder)
    }
    
}

class ModelSkipDuration : Decodable, Encodable {
    var end :String?
    var start:String?
    var title :String?
}

class ContentGroupInfo : Decodable, Encodable {
    
    var episode :String?
    var id:String?
    var name :String?
    var season_banner :Array<ModelHomeContentLayoutThumbs>?
    //var season_number:String?
    var thumbs : Array<ModelHomeContentLayoutThumbs>?
    
    var global_thumb :Array<ModelHomeContentLayoutThumbs>?
}

class ContentPublishItem : Decodable, Encodable {
	
	var country_code = ""
    var country_name:String?
	var expiry = ""
	var publish = ""
}

class ModelGenre : Decodable, Encodable {
	var genre_name = ""
	var id = ""
	
	init(genre_name : String, id : String) {
		self.genre_name = genre_name
		self.id = id
	}
}


class ModelHomeContentThumbs : Decodable, Encodable {
	
	var name : String = ""
	var thumb : ModelHomeContentThumb
	
	init(name : String, slider : String, thumb : ModelHomeContentThumb) {
		self.name = name
		self.thumb = thumb
	}
}

class ModelHomeContentThumb : Decodable, Encodable {
	
	var large : String = ""
	var medium : String = ""
	var small : String = ""
	
	init(large : String, medium : String, small : String) {
		
		self.large = large
		self.medium = medium
		self.small = small
	}
}


class ModelHomeContentLayoutThumbs : Decodable, Encodable {
	
	var layout : String?
	var image_size : Array<ModelThumbImageSize>?
	
	init(layout : String, image_size : Array<ModelThumbImageSize>) {
		
		self.layout = layout
		self.image_size = image_size
	}
}

class ModelHomeSeasonBannerLayoutThumbs : Decodable, Encodable {
    
    var layout : String?
    var image_size : Array<ModelThumbImageSize>?
    
    init(layout : String, image_size : Array<ModelThumbImageSize>) {
        
        self.layout = layout
        self.image_size = image_size
    }
}

class ModelThumbImageSize : Decodable, Encodable {
	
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
