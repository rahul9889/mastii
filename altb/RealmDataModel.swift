//
//  RealmDataModel.swift
//  altb
//
//  Created by Mukul Chauhan  on 28/07/23.
//

import Foundation
//import RealmSwift
import CoreData

class DownloadModel: NSObject {
    @objc dynamic var url: String = ""
    @objc dynamic var contentId: String = ""
    @objc dynamic var seasonId: String = ""
    @objc dynamic var seasonName: String = ""
    @objc dynamic var seasonTitle: String = ""
    @objc dynamic var seriesTitle: String = ""
    @objc dynamic var episodeNumber: String = ""
    @objc dynamic var desc: String = ""
    @objc dynamic var title: String = ""
    @objc dynamic var meta: String = ""
    @objc dynamic var mediaThumb: String = ""
    @objc dynamic var mediaDuration: String = ""
    @objc dynamic var langId: String = ""
    @objc dynamic var lang: String = ""
    @objc dynamic var is_group: String = ""
    @objc dynamic var ageRated: String = ""
    @objc dynamic var type: String = ""
    var contentDetails: ModelContentDetail = ModelContentDetail()
    var episodeData: ModelSeasonEpisode = ModelSeasonEpisode()
    
    static func create(_ url: String, contentId: String, seasonId: String, seasonName: String, seasonTitle: String, desc: String, title: String, meta: String, mediaThumb: String, mediaDuration: String, langId: String, lang: String, is_group: String, ageRated: String, type: String, contentDetails: ModelContentDetail, episodeData: ModelSeasonEpisode, seriesTitle: String, episodeNumer: String) -> DownloadModel {
        let download = DownloadModel()
        download.url = url
        download.contentId = contentId
        download.seasonId = seasonId
        download.seasonName = seasonName
        download.seasonTitle = seasonTitle
        download.title = title
        download.desc = desc
        download.meta = meta
        download.mediaThumb = mediaThumb
        download.mediaDuration = mediaDuration
        download.langId = langId
        download.lang = lang
        download.is_group = is_group
        download.ageRated = ageRated
        download.type = type
        download.contentDetails = contentDetails
        download.episodeData = episodeData
        download.seriesTitle = seriesTitle
        download.episodeNumber = episodeNumer
        
        return download
    }
}
