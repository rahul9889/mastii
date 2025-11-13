////
////  DownloadManager.swift
////  altb
////
////  Created by Saeculum Solutions on 09/08/23.
////
//
//import Foundation
//
//class DownloadManager : NSObject {
//    
//    static let downloadManager = DownloadManager()
//    
//    private override init() {}
//    
//    
//    
//    
//    
//}







//
//  DownloadManager.swift
//  altb
//
//  Created by MTV on 09/07/24.
//

import Foundation
import CoreData



@objc(Media)
public class Media: NSManagedObject {

}
class DownloadManager : NSObject {
    static let shared = DownloadManager()
    private let queue = OperationQueue()
    weak var delegate: DownloadManagerDelegate?
    var context: NSManagedObjectContext!
    var mediaDataArray = [Media]()
    
    
    
    
    
    override init() {
        queue.maxConcurrentOperationCount = 3 // Adjust based on your needs
    }
    
    func downloadM3U8(url: URL, completion: @escaping (URL?) -> Void) {
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil,
                  let m3u8String = String(data: data, encoding: .utf8) else {
                completion(nil)
                return
            }
            let downloadManager = DownloadManager()
            // Parse the m3u8 file
            let lines = m3u8String.split(separator: "\n")
            var segmentURLs = [URL]()
            
            for line in lines {
                if line.hasPrefix("#") {
                    continue
                }
                if let segmentURL = URL(string: String(line)) {
                    segmentURLs.append(segmentURL)
                }
            }
            
            // Download segments
            var downloadedSegments = [URL]()
            let group = DispatchGroup()
            
            for segmentURL in segmentURLs {
                group.enter()
                let operation = DownloadOperation(segmentURL: segmentURL)
                operation.delegate = self.delegate
                operation.completionBlock = {
                    if let localURL = operation.localURL {
                        downloadedSegments.append(localURL)
                        
                        
                    }
                    group.leave()
                }
                
                
                self.queue.addOperation(operation)
            }
            
            
            
            group.notify(queue: .main) {
                // Create local m3u8 file
                let localM3U8URL = self.createLocalM3U8(segments: downloadedSegments)
                completion(localM3U8URL)
            }
            
        }.resume()
    }
    
    func createLocalM3U8(segments: [URL]) -> URL {
        let m3u8Content = segments.map { $0.absoluteString }.joined(separator: "\n")
        let localM3U8URL = getDocumentsDirectory().appendingPathComponent("local_playlist.m3u8")
        try? m3u8Content.write(to: localM3U8URL, atomically: true, encoding: .utf8)
        return localM3U8URL
    }
    
    func getDocumentsDirectory() -> URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    func saveToCoreData(mediaDataArray: [MediaData]) {
        for mediaData in mediaDataArray {
            let entity = NSEntityDescription.entity(forEntityName: "Media", in: context)!
            let media = NSManagedObject(entity: entity, insertInto: context)
            
            media.setValue(mediaData.id, forKey: "id")
            media.setValue(mediaData.title, forKey: "title")
            media.setValue(mediaData.genre, forKey: "genre")
            media.setValue(mediaData.desc, forKey: "desc")
            media.setValue(mediaData.path, forKey: "path")
            media.setValue(mediaData.category, forKey: "category")
        }
        
        do {
            try context.save()
        } catch {
            print("Failed to save: \(error.localizedDescription)")
        }
    }
    
    func fetchMediaData() {
        let fetchRequest: NSFetchRequest<Media> = Media.fetchRequest()
        
        do {
            mediaDataArray = try context.fetch(fetchRequest)
        } catch {
            print("Failed to fetch media data: \(error.localizedDescription)")
        }
    }
    
}



struct MediaData {
    let id: String
    let title: String
    let genre: String
    let desc: String
    let path: String
    let category: String
}

extension Media {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Media> {
        return NSFetchRequest<Media>(entityName: "Media")
    }

    @NSManaged public var id: String?
    @NSManaged public var title: String?
    @NSManaged public var genre: String?
    @NSManaged public var desc: String?
    @NSManaged public var path: String?
    @NSManaged public var category: String?
}



   
