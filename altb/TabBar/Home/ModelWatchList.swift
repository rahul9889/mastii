//
//  ModelWatchList.swift
//  altb
//
//  Created by Rajeev on 10/11/22.
//

import UIKit


class ModelWatchList : APIResponse {
    
    var category = Array<ModelWatchListCategory>()
    var content = Array<ModelContentRecommended>()
    
    private enum CodingKeys: String, CodingKey {
            case content = "content"
            case category = "category"
        }
    
    init(content : Array<ModelContentRecommended>, category : Array<ModelWatchListCategory>) {
        self.content = content
        self.category = category
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
        content = try container.decode(Array<ModelContentRecommended>.self, forKey: .content)
        category = try container.decode(Array<ModelWatchListCategory>.self, forKey: .category)

            try super.init(from: decoder)
        }
}

class ModelWatchListCategory : Decodable {
    
    var id : String = ""
    var title : String = ""
    
    init(id : String, title : String) {
        self.id = id
        self.title = title
    }
}

class ModelWatchListContent : Decodable {
    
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
    var category_ids = Array<String>()
    var genre : Array<ModelGenreList>?
    var layout_thumbs = Array<ModelHomeContentLayoutThumbs>()
    
    init(access_type : String, categories : String, created : String, des : String,  duration : String, id : String, permalink : String, season_id : String, title : String, url : String,  category_ids : Array<String>, layout_thumbs : Array<ModelHomeContentLayoutThumbs>, genre:Array<ModelGenreList>) {
        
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
        self.genre = genre
    }
}
