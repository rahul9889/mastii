//
//  ModelContinueWatching.swift
//  altb
//
//  Created by Raju Panwar on 13/11/22.
//

import Foundation

class ModelContinueWatching : APIResponse {
	
	var content = Array<ModelContentRecommended>()
	
	private enum CodingKeys: String, CodingKey {
			case content = "content"
		}
	
	init(content : Array<ModelContentRecommended>, category : Array<ModelWatchListCategory>) {
		self.content = content
		super.init()
	}
	
	required init(from decoder: Decoder) throws {
			let container = try decoder.container(keyedBy: CodingKeys.self)
		content = try container.decode(Array<ModelContentRecommended>.self, forKey: .content)

			try super.init(from: decoder)
		}
}
