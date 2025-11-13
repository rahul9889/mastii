//
//  ModelHomeCategory.swift
//  altb
//
//  Created by Raju Panwar on 02/10/22.
//

import Foundation
import UIKit

class HomeCategoryList : Decodable{
	
	var categories : [ModelHomeCategory1]
}

class ModelHomeCategory1 : Decodable {
	
	let categoryName : String
	let layout : String
	let content : [ModelHomeCategoryContent1]
}


class ModelHomeCategoryContent1 : Decodable {
	
	let accessType : String
}



let homeContentJson = """
{
	"categories": [{
		"categoryName": "Entertainment",
		"layout": "verticle_rectangle",
		"content": [{
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}, {
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}]
	}, {
		"categoryName": "Originals",
		"layout": "horizontal_rectangle",
		"content": [{
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}, {
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}]
	}, {
		"categoryName": "Trending",
		"layout": "verticle_rectangle",
		"content": [{
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}, {
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}]
	}, {
		"categoryName": "New Arrivals",
		"layout": "verticle_rectangle",
		"content": [{
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}, {
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}]
	}, {
		"categoryName": "Feel the Thrills",
		"layout": "horizontal_rectangle",
		"content": [{
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}, {
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}]
	}, {
		"categoryName": "Movies",
		"layout": "verticle_rectangle",
		"content": [{
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}, {
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}]
	}, {
		"categoryName": "Music Videos",
		"layout": "horizontal_rectangle",
		"content": [{
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}, {
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}]
	}, {
		"categoryName": "Upcoming",
		"layout": "horizontal_rectangle",
		"content": [{
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}, {
			"accessType": "free"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "premium"
		}, {
			"accessType": "free"
		}]
	}]
}
"""
