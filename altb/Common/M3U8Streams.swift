//
//  M3U8Streams.swift
//  altb
//
//  Created by Raju Panwar on 03/11/22.
//

import Foundation

class M3U8Stream {
	
	func getStreamIds(url: String, completion: @escaping (Playlist?) -> Void) {
		
		let parser = PlaylistParser()
		if let url = URL(string: url) {
			parser.parse(url) { result in
				switch result {
				case .success(let playlist):
					completion(playlist)
				case .failure(let error):
					print("getStreamIds error - \(error)")
					completion( nil)
				}
			}
		}
		else {
			completion( nil)
		}
	}
	
	
	func getStreamQualities(url: String, completion: @escaping (Dictionary<String, Playlist.Media>) -> Void) {
		
		let parser = PlaylistParser()
		if let url = URL(string: url) {
			parser.parse(url) { result in
				switch result {
				case .success(let playlist):
					completion(self.parsePlaylist(playlist: playlist))
				case .failure(let error):
					print("getStreamIds error - \(error)")
					completion(Dictionary<String, Playlist.Media>())
				}
			}
		}
		else {
			completion(Dictionary<String, Playlist.Media>())
		}
	}
	
	private func parsePlaylist(playlist: Playlist) -> Dictionary<String, Playlist.Media> {
		
		print("parsePlaylist - \(playlist)")
		
		let sds = playlist.medias.filter { media in
			if let resolution = media.attributes.resoltion {
				if let resStr = resolution.split(separator: "x").first {
					if let res = Int(resStr) {
						if ( res <= 600 ) {
							return true
						}
					}
				}
			}
			return false
		}
		
		let hds = playlist.medias.filter { media in
			if let resolution = media.attributes.resoltion {
				if let resStr = resolution.split(separator: "x").first {
					if let res = Int(resStr) {
						if ( res > 600 ) {
							return true
						}
					}
				}
			}
			return false
		}
		
//		var streams = Array<Playlist.Media>()
		var streams = Dictionary<String, Playlist.Media>()
		
		if let sd = sds.first {
			streams["SD"] = sd
		}
		if let hd = hds.first {
			streams["HD"] = hd
		}
		print("streams - \(streams)")
		return streams
	}
}


//let url = "https://d1zvhyk7cpwavs.cloudfront.net/911/911_6345452d14283/911_6345452d14283_master.m3u8"
//let raw = """
//  #EXTM3U
//  #EXT-X-STREAM-INF:PROGRAM-ID=1,BANDWIDTH=300000,RESOLUTION=426x240,CODECS="mp4a.40.2, avc1.42e00d"
//  911_6345452d14283_300k.m3u8
//  #EXT-X-STREAM-INF:PROGRAM-ID=1,BANDWIDTH=400000,RESOLUTION=640x360,CODECS="mp4a.40.2, avc1.42e00d"
//  911_6345452d14283_400k.m3u8
//  #EXT-X-STREAM-INF:PROGRAM-ID=1,BANDWIDTH=700000,RESOLUTION=854x480,CODECS="mp4a.40.2, avc1.42e00d"
//  911_6345452d14283_700k.m3u8
//  #EXT-X-STREAM-INF:PROGRAM-ID=1,BANDWIDTH=1500000,RESOLUTION=1280x720,CODECS="mp4a.40.2, avc1.42e00d"
//  911_6345452d14283_1500k.m3u8
//"""
