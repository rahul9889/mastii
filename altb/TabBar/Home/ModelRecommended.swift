//
//  ModelRecommended.swift
//  altb
//
//  Created by Raju Panwar on 13/10/22.
//

import Foundation


class ModelRecommended : APIResponse {
	
	var content = Array<ModelContentRecommended>()
	
	private enum CodingKeys: String, CodingKey {
        case content = "content"
    }
	
	init(content : Array<ModelContentRecommended>) {
		self.content = content
		super.init()
	}
	
	required init(from decoder: Decoder) throws {
			let container = try decoder.container(keyedBy: CodingKeys.self)
		content = try container.decode(Array<ModelContentRecommended>.self, forKey: .content)
			try super.init(from: decoder)
    }
}

class ModelContentRecommended : Decodable {
	
	var access_type : String = ""
	var categories : String = ""
	var created : String = ""
	var des : String = ""
	var duration : String = ""
	var id : String = ""
	var permalink : String = ""
	var season_id : String = ""
	var title : String = ""
	var url : String = ""
    var category_ids : Array<String>?
    var genre : Array<ModelGenreList>?
	var play_duration : String? = ""
    var layout_thumbs : Array<ModelHomeContentLayoutThumbs>?
    var global_thumbs : Array<ModelHomeContentLayoutThumbs>?
    var is_group :String = ""
    var groupInfo : ContentGroupInfo?
    var season_des : String?
    var season_number : String?
    var season_thumbs : String?
    var season_title : String?
    var series_des : String?
    var series_id : String?
    var series_title : String?
    var short_desc : String?
    var age_group: String?
    var agegroup_description: String?
    
    init(access_type : String, categories : String, created : String, des : String,  duration : String, id : String, permalink : String, season_id : String, title : String, url : String,  category_ids : Array<String>, layout_thumbs : Array<ModelHomeContentLayoutThumbs>, genre:Array<ModelGenreList>, play_duration : String?, is_group:String, groupInfo: ContentGroupInfo,season_des : String, season_number : String,  season_thumbs : String, season_title : String, series_des : String, series_id : String, series_title : String, short_desc : String, age_group : String, agegroup_description : String) {
		
		self.access_type = access_type
		self.categories = categories
		self.created = created
		self.des = des
		self.duration = duration
		self.id = id
		self.permalink = permalink

		self.season_id = season_id
		self.title = title
		self.url = url
		self.category_ids = category_ids
		self.layout_thumbs = layout_thumbs
//		self.thumbs = thumbs
        self.genre = genre
		self.play_duration = play_duration
        self.is_group = is_group
        self.groupInfo = groupInfo
        self.season_des = season_des
        self.season_number = season_number
        self.season_thumbs = season_thumbs
        self.season_title = season_title
        self.series_des = series_des
        self.series_title = series_title
        self.short_desc = short_desc
        self.age_group = age_group
        self.agegroup_description = agegroup_description
        
	}
}
