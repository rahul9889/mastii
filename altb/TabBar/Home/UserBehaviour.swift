//
//  UserBehaviour.swift
//  altb
//
//  Created by Rajeev on 10/11/22.
//

/*
 {"behaviour":{"likes":"0","is_disliked":"0","favorite":"1","is_playback_allowed":"0","abused":"0","is_subscriber":"0","notification":"1","modified_date":"0"}}
 */
class ModelUserBehaviour : APIResponse {
    
    var behaviour : ModelBehaviour?
    
    private enum CodingKeys: String, CodingKey {
            case behaviour = "behaviour"
        }
    
    init(behaviour : ModelBehaviour) {
        self.behaviour = behaviour
        super.init()
    }
    
    required init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
        behaviour = try container.decode(ModelBehaviour.self, forKey: .behaviour)

            try super.init(from: decoder)
        }
}

class ModelBehaviour : Decodable {
    
    var likes : String = ""
    var is_disliked : String = ""
    var favorite : String = ""
    var is_playback_allowed : String = ""
    var abused : String = ""
    var is_subscriber : String = ""
    var notification : String = ""
    var modified_date : String = ""
    
    init(likes : String, is_disliked : String, favorite : String, is_playback_allowed:String, abused:String, is_subscriber:String, notification: String,modified_date:String) {
        self.likes = likes
        self.is_disliked = is_disliked
        self.favorite = favorite
        self.is_playback_allowed = is_playback_allowed
        self.abused = abused
        self.is_subscriber = is_subscriber
        self.notification = notification
        self.modified_date = modified_date
    }
}
