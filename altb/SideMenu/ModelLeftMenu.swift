//
//  ModelLeftMenu.swift
//  altb
//
//  Created by Raju Panwar on 27/10/22.
//

import Foundation

class ModelLeftMenu : APIResponse {
	
	let cat : ModelLeftMenuCat
	
	init(cat : ModelLeftMenuCat) {
		
		self.cat = cat
		super.init()
	}
	
	private enum CodingKeys: String, CodingKey {
		case cat = "cat"
	}
	
	required init(from decoder: Decoder) throws {
		
		let container = try decoder.container(keyedBy: CodingKeys.self)
		cat = try container.decode(ModelLeftMenuCat.self, forKey: .cat)
		try super.init(from: decoder)
	}
}

class ModelLeftMenuCat : Decodable {
	
	var vod = Array<ModelLeftMenuResultCatVod>()
	
	init(vod : Array<ModelLeftMenuResultCatVod>) {
		
		self.vod = vod
	}
}

class ModelLeftMenuResultCatVod : Decodable {
	
	var id : String = ""
	var name : String = ""
	var permalink : String = ""
//    var category_type : String = ""
	
	init(id : String, name : String, permalink : String) {
//        init(id : String, name : String, permalink : String, category_type : String) {
		
		self.id = id
		self.name = name
		self.permalink = permalink
//        self.category_type = category_type
	}
}





class SideMenuAppOption {
	let icon: String
	let title: String
	
	init(icon: String, title: String) {
		self.icon = icon
		self.title = title
	}
}

//class LeftMenuItem {
//
//	var catOptions = Array<ModelLeftMenuResultCatVod>()
//	var appOptions : Array<SideMenuAppOption> = [
//
//		SideMenuAppOption(icon: "", title: "Subscribe"),
//		SideMenuAppOption(icon: "", title: "Notifications"),
//		SideMenuAppOption(icon: "", title: "Downloads"),
//		SideMenuAppOption(icon: "", title: "Settings"),
//		SideMenuAppOption(icon: "", title: "FAQS / Contact Us"),
//		SideMenuAppOption(icon: "", title: "About")
//	]
//}


class LeftMenuItem {
	
	var catOptions = Array<ModelLeftMenuResultCatVod>()
	var appOptions = Array<MenuItem>()
}
