//
//  DownloadContentModel+CoreDataProperties.swift
//  
//
//  Created by Mukul Chauhan  on 10/06/23.
//
//

import Foundation
import CoreData


extension DownloadContentModel {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<DownloadContentModel> {
        return NSFetchRequest<DownloadContentModel>(entityName: "DownloadContentModel")
    }

    @NSManaged public var url: String?

}
