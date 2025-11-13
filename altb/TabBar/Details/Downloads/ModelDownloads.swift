//
//  ModelDownloads.swift
//  altb
//
//  Created by Raju Panwar on 01/11/22.
//

import Foundation

class ModelDownloads : Decodable, Encodable {
	
	var movie = Array<ModelContentDetail>()
	var comedy = Array<ModelContentDetail>()
	var shows = Array<ModelContentDetail>()
    var episode = Array<ModelSeasonEpisode>()

    init(movie: Array<ModelContentDetail>, comedy: Array<ModelContentDetail>, shows: Array<ModelContentDetail>, episode:Array<ModelSeasonEpisode>) {
		
		self.movie = movie
		self.comedy = comedy
		self.shows = shows
        self.episode = episode

	}
}


class DownloadItem : Decodable, Encodable {
	var id = ""
	var title = ""
	var genere = ""
	var desc = ""
	var path = ""
	
	init(id: String, title: String, genere: String, desc: String, path: String) {
		
		self.id = id
		self.title = title
		self.genere = genere
		self.desc = desc
		self.path = path
	}
}
