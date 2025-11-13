//
//  DownloadController.swift
//  altb
//
//  Created by Raju Panwar on 01/11/22.
//

import Foundation

class DownloadController {
	
	func downloadContent(urlString : String, path: String) {
		
		if let url = URL(string: urlString) {
			
			var request = URLRequest(url: url)
			request.httpMethod = "GET"
			
			let session = URLSession(configuration: URLSessionConfiguration.default, delegate: nil, delegateQueue: nil)
			
			session.downloadTask(with: request) { data, response, error in
				
				if let err = error {
					print("File download filed.... \(err)")
				}
				else if let d = data {
					do {
						let fileUrl = URL(fileURLWithPath: path)
//						try d.write(to: fileUrl)
						do {
							try FileManager.default.moveItem(at: d, to: URL(fileURLWithPath: path))
							print("File downloaded at path - \(fileUrl)")
						} catch  {
							print("after download error in moving file to documents - \(error)")
						}
					} catch  {
						print("File create failed after download... \(error)")
					}
				}
			}.resume()
		}
	}
	
	func documentDirPath(type : String, name: String) -> String {
		
		let fileManager = FileManager.default
		do {
			let documentDirectory = try fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor:nil, create:false)
			var fileURL = documentDirectory.appendingPathComponent(type)
			if (!fileManager.fileExists(atPath: fileURL.path)) {
				do {
					try fileManager.createDirectory(at: fileURL, withIntermediateDirectories: true, attributes: nil)
				} catch  {
					print("File create failed... \(error)")
				}
			}
			fileURL = fileURL.appendingPathComponent(name)
			return fileURL.path
		} catch {
			print(error)
		}
		return ""
	}
	
	func getDownloadedContent() -> ModelDownloads? {
		
		if let path = pathToDownloadsPlist() {
			
			print("Downloads path.absoluteString - \(path.path)")
			if ( FileManager.default.fileExists(atPath: path.path)) {
				
				if let data = try? Data(contentsOf: path) {
				  let decoder = PropertyListDecoder()
					do {
						let downlaods = try decoder.decode(ModelDownloads.self, from: data)
						print("Downloads from local - \(downlaods.movie)")
						print("Downloads from local - \(downlaods.comedy)")
						print("Downloads from local - \(downlaods.shows)")
                        print("Downloads from local - \(downlaods.episode)")

						return downlaods
					} catch  {
						print("Downloads from local - \(error)")
					}
				}
			}
			else {
				createBlankDownloadsPlist()
				return getDownloadedContent()
			}
			
		}
		else {
			print("No download path ????????")
		}
		return nil
	}
	
	func replaceDownloadData(downloads : ModelDownloads, tryAgain : Bool = true) {
		
		if let path = pathToDownloadsPlist() {
			
			if ( FileManager.default.fileExists(atPath: path.path) ) {
				
				let encoder = PropertyListEncoder()
				do {
					let encoded = try encoder.encode(downloads)
					do {
						try encoded.write(to: path)
					} catch  {
						print("Error in writing blank download data - \(error)")
					}
				} catch  {
					print("Error in encoding blank download data - \(error)")
				}
			}
			else {
				if ( tryAgain ) {
					createBlankDownloadsPlist()
					replaceDownloadData(downloads: downloads, tryAgain: false)
				}
			}
		}
	}
	
	
	func createBlankDownloadsPlist() {
		
		if let path = pathToDownloadsPlist() {
			
			if ( !FileManager.default.fileExists(atPath: path.path) ) {
				
				print("Creating blank plist for downloads....")
				let blankDownloads = ModelDownloads(movie: [], comedy: [], shows: [], episode: [])
				let encoder = PropertyListEncoder()
				do {
					let encoded = try encoder.encode(blankDownloads)
					do {
						try encoded.write(to: path)
						print("blank plist created at path - \(path)")
					} catch  {
						print("Error in writing blank download data - \(error)")
					}
				} catch  {
					print("Error in encoding blank download data - \(error)")
				}
			}
		}
	}
	
	func pathToDownloadsPlist() -> URL? {
		
		do {
			let documentDirectory = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor:nil, create:false)
			let fileURL = documentDirectory.appendingPathComponent("downloads.plist")
			
			print("pathToDownloadsPlist - \(fileURL)")
			return fileURL
		} catch {
			print("documentPlistPath ERROR - \(error)")
		}
		return nil
	}
    
    func removeContent(contentId: String, contentCategory:String)->Bool {
        let type = contentCategory.lowercased()
        if let down = DownloadController().getDownloadedContent() {
            switch type {
            case "shows":
                let count = down.shows.count
                let d = down.shows.filter { $0.cid != contentId }
                down.shows = d
                if down.shows.count < count {
                    DownloadController().replaceDownloadData(downloads: down)
                    return true
                }
            case "movies":
                let count = down.movie.count
                let pets = down.movie.filter { $0.cid != contentId }
                down.movie = pets
                if down.movie.count < count {
                    DownloadController().replaceDownloadData(downloads: down)
                    return true
                }
            case "comedy":
                let count = down.comedy.count
                let pets = down.comedy.filter { $0.cid != contentId }
                down.comedy = pets
                if down.comedy.count < count {
                    DownloadController().replaceDownloadData(downloads: down)
                    return true
                }
            case "episode":
                let count = down.episode.count
                let pets = down.episode.filter { $0.id != contentId }
                down.episode = pets
                if down.episode.count < count {
                    DownloadController().replaceDownloadData(downloads: down)
                    return true
                }
            default:
                print("UNKnown type")
            }
            
            return false
        }
        else {
            return false
        }
    }
	
    func isContentDownloadedEpisode(contentId: String, contentCategory:String) -> String {
        
        var path = ""
            
        let type = contentCategory.lowercased()
        if let downloads = DownloadController().getDownloadedContent() {
            switch type {
            case "shows":
                path = self.contentExistInDownloads(downloads.shows, contId: contentId)
            case "movies":
                path = self.contentExistInDownloads(downloads.movie, contId: contentId)
            case "comedy":
                path = self.contentExistInDownloads(downloads.comedy, contId: contentId)
            case "episode":
                path = self.contentEpisodeExistInDownloads(downloads.episode, contId: contentId)

            default:
                print("UNKnown type")
            }
        }
        return path;
    }
    
	
	func isContentDownloaded(content: ModelContentDetail) -> String {
		
		var path = ""
			
		let type = content.categories.lowercased()
		if let downloads = DownloadController().getDownloadedContent() {
			switch type {
			case "shows":
				path = self.contentExistInDownloads(downloads.shows, contId: content.id)
			case "movies":
				path = self.contentExistInDownloads(downloads.movie, contId: content.id)
			case "comedy":
				path = self.contentExistInDownloads(downloads.comedy, contId: content.id)
            case "episode":
                path = self.contentEpisodeExistInDownloads(downloads.episode, contId: content.id)

			default:
				print("UNKnown type")
			}
		}
		return path;
	}
    
    private func contentEpisodeExistInDownloads(_ list : [ModelSeasonEpisode], contId:String) -> String
    {
        let results = list.filter { $0.id == contId }
        if let downloadPath = results.first?.download_path{
            return downloadPath
        }
        else {
            return ""
        }
    }
	
	private func contentExistInDownloads(_ list : [ModelContentDetail], contId:String) -> String
	{
		let results = list.filter { $0.id == contId }
		if let downloadPath = results.first?.download_path{
			return downloadPath
		}
		else {
			return ""
		}
//		let exists = results.isEmpty == false
//		return exists
	}
}




