//
//  SearchContent.swift
//  altb
//
//  Created by Rajeev Sharma on 06/10/22.
//

import Foundation

class ModelSearchData : APIResponse {
    
    var search_content = Array<ModelSearchContent>()
    var offset = 0
    var totalCount = 0
    
    private enum CodingKeys: String, CodingKey {
            case search_content = "content"
            case offset = "offset"
            case totalCount = "totalCount"
    }
    
    init(search_content : Array<ModelSearchContent>, offset : Int, totalCount : Int) {
        self.search_content = search_content
        self.offset = offset
        self.totalCount = totalCount
        super.init()

    }
    
    required init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
        search_content = try container.decode(Array<ModelSearchContent>.self, forKey: .search_content)
        offset = try container.decode(Int.self, forKey: .offset)
        totalCount = try container.decode(Int.self, forKey: .totalCount)
        try super.init(from: decoder)
    }
}

struct ModelPriceData: Decodable {
    
    let amount: String?
    let currency: String?
    let discount_amt: String?
    let duration: String?
    let duration_type: String?
    let type: String?
}

class ModelThumbs : Decodable, Encodable {
    
    var name : String = ""
    var thumb : String = ""
    
    init(name : String, slider : String, thumb : String) {
        self.name = name
        self.thumb = thumb
    }
}

struct ModelGroupInfo: Decodable {
    
    let id: String?
    let name: String?
    let thumbs: Array<ModelThumbs>?
}

class ModelSearchContent: Decodable {
    var id: String = ""
    var uid: String?
    var free_preview: String?
    var permalink: String = ""
    var title: String = ""
    var des: String = ""
    var bcid: String?
    var media_type: String = ""
    var source: String = ""
    var watch: String = ""
    var favorite_count :String = ""
    var like_count :String?
    var comment_count :String?
    var duration :String = ""
    var mature_content :String = ""
    var created :String = ""
    var genre : [ModelGenre]?
    //var thumbs :Array<ModelHomeContentThumbs>?
    var layout_thumbs : Array<ModelHomeContentLayoutThumbs>?
	var multiple_layout : Array<ModelMultipleLayout>?
    var category_ids :[String]?
    var categories :String = ""
    var price :[ModelPriceData]?
    var access_type: String = ""
//    var meta_info: String?
    var plot: String?
    var doc_url :String?
    var is_group :String = ""
    var season_id :String = ""
    var groupInfo : ContentGroupInfo?
    var is_ad: String?
    var ad_url: String?
//    var groupInfo :ModelGroupInfo?
    var banner_url :String = ""
    var url :String = ""
    var play_duration :String = ""
	var year: String?
	var language : String?
    var content_publish : Array<ContentPublishItem>?

    //genre:[String]
    init(id : String, free_preview : String, permalink : String, uid : String?, title : String, des : String, bcid : String, media_type : String, source : String, favorite_count : String,like_count:String, comment_count:String, duration : String, mature_content: String, created:String,
         category_ids :[String], categories: String, price:[ModelPriceData], access_type:String, plot:String, doc_url:String, is_group:String, season_id:String, banner_url:String, url:String, play_duration:String, layout_thumbs : Array<ModelHomeContentLayoutThumbs>, multiple_layout : Array<ModelMultipleLayout>, groupInfo : ContentGroupInfo, content_publish: Array<ContentPublishItem>, year : String?, is_ad: String?, ad_url: String?) {
    
        self.id = id
        self.free_preview = free_preview
        self.permalink = permalink
        self.uid = uid
        self.title = title
        self.des = des
        self.bcid = bcid
        self.media_type = media_type
        self.source = source
        self.favorite_count = favorite_count
        self.access_type = access_type
        self.created = created
        self.like_count = like_count
        self.comment_count = comment_count
        self.duration = duration
       // self.genre = genre
        self.mature_content = mature_content
        self.category_ids = category_ids
        self.categories = categories
        self.price = price
        self.access_type = access_type
        self.plot = plot
        self.doc_url = doc_url
        self.is_group = is_group
        self.season_id = season_id
        self.banner_url = banner_url
        self.url = url
        self.des = des
        self.play_duration = play_duration
        self.duration = duration
        self.favorite_count = favorite_count
        self.is_ad = is_ad
        self.ad_url = ad_url
        //self.thumbs = thumbs
        self.layout_thumbs = layout_thumbs
		self.multiple_layout = multiple_layout
        self.groupInfo = groupInfo
        self.content_publish = content_publish
        self.year = year ?? ""
    }
}
extension ModelSearchContent: Equatable {
    static func == (lhs: ModelSearchContent, rhs: ModelSearchContent) -> Bool {
        // Implement the logic to compare ModelSearchContent instances for equality
        return lhs.id == rhs.id
    }
}
