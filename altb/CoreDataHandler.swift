//
//  CoreDataHandler.swift
//  altb
//
//  Created by Mukul Chauhan  on 12/06/23.
//

import Foundation
import CoreData
import UIKit

class CoreDataHandler: NSObject {
    
    private var managedContext  = NSManagedObjectContext(concurrencyType: NSManagedObjectContextConcurrencyType.privateQueueConcurrencyType)
    
    private var downloadedData = [NSManagedObject]()
    var dataArray = [DownloadContentModel]()
    
    override init() {
        super.init()
        self.setupContext()
    }
    
    func setupContext() {
        DispatchQueue.main.async{
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            self.managedContext = appDelegate.persistentContainer.viewContext
        }
        
    }
    
    func saveDownloadedUrl(_ url: String, contentId: String, seasonId: String, seasonName: String, seasonTitle: String, desc: String, title: String, meta: String, mediaThumb: String, mediaDuration: String, langId: String, lang: String, is_group: String, ageRated: String, type: String, contentDetails: ModelContentDetail, episodeData: ModelSeasonEpisode, seriesTitle: String, episodeNumber: String) {
        
        let strContentDetailsName = UUID().uuidString
        let strSeasonEpisodeName = UUID().uuidString
        
        encodetoModelContentDetailDocumentDirectory(dictionary: contentDetails, strNameOfFile: strContentDetailsName)
        encodetoModelSeasonEpisodeDocumentDirectory(dictionary: episodeData, strNameOfFile: strSeasonEpisodeName)

        
        let appDelegate    = UIApplication.shared.delegate as? AppDelegate
        let managedContext = appDelegate?.persistentContainer.viewContext
        
        let entity = NSEntityDescription.entity(forEntityName: "DownloadContentModel", in: managedContext!)
        let person = NSManagedObject(entity: entity!, insertInto: managedContext)
        person.setValue(url, forKey: "url")
        person.setValue(contentId, forKey: "contentId")
        person.setValue(seasonId, forKey: "seasonId")
        person.setValue(seasonName, forKey: "seasonName")
        person.setValue(seasonTitle, forKey: "seasonTitle")
        person.setValue(title, forKey: "title")
        person.setValue(desc, forKey: "desc")
        person.setValue(meta, forKey: "meta")
        person.setValue(mediaThumb, forKey: "mediaThumb")
        person.setValue(mediaDuration, forKey: "mediaDuration")
        person.setValue(langId, forKey: "langId")
        person.setValue(lang, forKey: "lang")
        person.setValue(is_group, forKey: "is_group")
        person.setValue(ageRated, forKey: "ageRated")
        person.setValue(type, forKey: "type")
//        person.setValue(contentDetails, forKey: "contentDetails")
//        person.setValue(episodeData, forKey: "episodeData")
        person.setValue(seriesTitle, forKey: "seriesTitle")
        person.setValue(episodeNumber, forKey: "episodeNumber")
        person.setValue(strContentDetailsName, forKey: "modelContentDetail")
        person.setValue(strSeasonEpisodeName, forKey: "modelSeasonEpisode")

        do {
            try managedContext?.save()
        } catch {
            print("Download Error Display",error)
        }
        downloadedData.append(person)
    }
    
    func decodeModelContentDetailDictionary(fileName: String) -> ModelContentDetail? {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsDirectory.appendingPathComponent(fileName)
        let data = try? Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        let dictionary = try? decoder.decode(ModelContentDetail.self, from: data!)
        return dictionary
    }
    
    func decodeModelModelSeasonEpisodeDictionary(fileName: String) -> ModelSeasonEpisode? {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsDirectory.appendingPathComponent(fileName)
        let data = try? Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        let dictionary = try? decoder.decode(ModelSeasonEpisode.self, from: data!)
        return dictionary
    }
    
    func encodetoModelContentDetailDocumentDirectory(dictionary : ModelContentDetail, strNameOfFile : String) {
        let encodedData = try? JSONEncoder().encode(dictionary)
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsDirectory.appendingPathComponent(strNameOfFile)
        do {
            try? encodedData?.write(to: fileURL)
        }
    }
    
   func encodetoModelSeasonEpisodeDocumentDirectory(dictionary : ModelSeasonEpisode, strNameOfFile : String) {
        let encodedData = try? JSONEncoder().encode(dictionary)
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsDirectory.appendingPathComponent(strNameOfFile)
        do {
            try? encodedData?.write(to: fileURL)
        }
    }
    
//    func fetchDownloadedUrl(_ entityName: String) -> [DownloadContentModel] {
//        let appDelegate  = UIApplication.shared.delegate as! AppDelegate
//        let managedContext = appDelegate.persistentContainer.viewContext
//        let fetchRequest  = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
//        fetchRequest.returnsObjectsAsFaults = false
//        do {
//            let fetchedResult = try managedContext.fetch(fetchRequest) as? [DownloadContentModel]
//            if let results = fetchedResult {
//                dataArray = results
//            } else {
//            }
//        } catch {
//        }
//        return dataArray
//    }
    func fetchDownloadedUrl(_ entityName: String, completion: @escaping ([DownloadContentModel]) -> Void) {
           DispatchQueue.main.async {
               let appDelegate = UIApplication.shared.delegate as! AppDelegate
               let managedContext = appDelegate.persistentContainer.viewContext
               let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
               fetchRequest.returnsObjectsAsFaults = false
               
               do {
                   let fetchedResult = try managedContext.fetch(fetchRequest) as? [DownloadContentModel]
                   if let results = fetchedResult {
                       completion(results)
                   } else {
                       completion([])
                   }
               } catch {
                   print("Failed to fetch data: \(error.localizedDescription)")
                   completion([])
               }
           }
       }
    
    
    func removeDownloadedVideo(strAssetsStreamName : String) {
        let appDelegate  = UIApplication.shared.delegate as! AppDelegate
        let managedContext = appDelegate.persistentContainer.viewContext
        let fetchRequest: NSFetchRequest<ContentDownloadList> = ContentDownloadList.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "strAssetsStreamName == %@", strAssetsStreamName)
        
        do {
            let matchingPersons = try managedContext.fetch(fetchRequest)
            
            if let personToDelete = matchingPersons.first {
                managedContext.delete(personToDelete)
                
                // Save the changes after deletion
                try managedContext.save()
            }
        } catch {
            print("Error deleting person: \(error)")
        }
    }
    
    func removeAllDownloadedVideo() {
        let appDelegate  = UIApplication.shared.delegate as! AppDelegate
        let managedContext = appDelegate.persistentContainer.viewContext
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "DownloadContentModel")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try managedContext.execute(deleteRequest)
            try managedContext.save()
        } catch let error as NSError {
            // TODO: handle the error
            print(error.localizedDescription)
        }
    }

    
    func fetchDownloadingContents(_ entityName: String) -> [ContentDownloadList] {
        let appDelegate  = UIApplication.shared.delegate as! AppDelegate
        let managedContext = appDelegate.persistentContainer.viewContext
        let fetchRequest  = NSFetchRequest<NSFetchRequestResult>(entityName: "ContentDownloadList")
        fetchRequest.returnsObjectsAsFaults = false
        var aryDownloadingContent = [ContentDownloadList]()
        do {
            let fetchedResult = try managedContext.fetch(fetchRequest) as? [ContentDownloadList]
            if let results = fetchedResult {
                aryDownloadingContent = results
            } else {
            }
        } catch {
        }
        return aryDownloadingContent
    }
    
    func deleteDownloadedData(_ entity: String, objc: DownloadContentModel) {

        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        let managedContext = appDelegate.getContext()
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
        fetchRequest.returnsObjectsAsFaults = false
        let objects = try! managedContext.fetch(fetchRequest)
        for obj in objects {
            if objc.value(forKey: "contentId") as? String == (obj as? DownloadContentModel)?.value(forKey: "contentId") as? String{
                managedContext.delete(obj as! NSManagedObject)
            }
        }

        do {
            try managedContext.save() // <- remember to put this :)
        } catch {
            // Do something... fatalerror
        }
    }
    
    func updateDownloadedData(){
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        let managedContext = appDelegate.persistentContainer.viewContext
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DownloadContentModel")
        fetchRequest.returnsObjectsAsFaults = false

        let objects = try! managedContext.fetch(fetchRequest)
    }
    func deleteDownloadedUrl(by contentId: String) {
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            let managedContext = appDelegate.persistentContainer.viewContext
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DownloadContentModel")
            fetchRequest.predicate = NSPredicate(format: "contentId == %@", contentId)

            do {
                if let fetchedResults = try managedContext.fetch(fetchRequest) as? [NSManagedObject] {
                    for object in fetchedResults {
                        managedContext.delete(object)
                    }
                    try managedContext.save()
                }
            } catch {
                print("Error deleting download with contentId \(contentId): \(error)")
            }
        }
}
