//
//  ModelContentDetail.swift
//  altb
//
//  Created by Raju Panwar on 02/10/22.
//

import Foundation
import UIKit

class ModelContentDetail : Decodable {
	
	let detail : String
	let synopsis : String
	let staring : [ModelContentDetailStar]
	let similar : [ModelContentDetailSimilar]
	let recommended : [ModelContentDetailRecommended]
}

class ModelContentDetailStar : Decodable {
	
	let accessType : String
}

class ModelContentDetailSimilar : Decodable {
	
	let accessType : String
}

class ModelContentDetailRecommended : Decodable {
	
	let accessType : String
}



let contentDetailJson = """
{
	"detail": "free",
	"synopsis": "Call this method to selectively reload only the items in the specified sections. This causes the collection view to discard any cells associated with those items and redisplay them. This method also discards any placeholders in the specified sections. A Boolean value that indicates whether the collection view contains drop placeholders or is reordering its items as part of handling a drop. Once you have removed your cell you need to notify your manager.movie_List array too. So, remove the selectedIndex data from array and then try it out!",
	"staring": [{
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
	}],
	"similar": [{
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
	}, {
		"accessType": "free"
	}, {
		"accessType": "premium"
	}, {
		"accessType": "free"
	}],
	"recommended": [{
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
}
"""
