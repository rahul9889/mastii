//
//  PlayerSettingOption.swift
//  altb
//
//  Created by Raju Panwar on 11/02/23.
//

import Foundation


struct PlayerSettingOption : Decodable {
	
	var video: [PlayerSettingOptionItem]!
	var audio: [PlayerSettingOptionItem]!
	var text: [PlayerSettingOptionItem]!
	
	struct PlayerSettingOptionItem: Decodable {
		
		var name: String!
		var value: String
	}
}


struct playerVideoSetting: Codable {
    var v_quality_index: Int
    var v_quality_value: String
}
struct playerSpeedSetting: Codable {

    var v_speed_index: Int
    var v_speed_value: String

}
struct playerAudioSetting: Codable {
    var a_index: Int
    var a_value: String
}


