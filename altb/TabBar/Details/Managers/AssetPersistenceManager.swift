///*
//See LICENSE folder for this sample’s licensing information.
//
//Abstract:
//`AssetPersistenceManager` is the main class in this sample that demonstrates how to
// manage downloading HLS streams.  It includes APIs for starting and canceling downloads,
// deleting existing assets off the users device, and monitoring the download progress.
//*/
//
//import Foundation
//import AVFoundation
//
///// - Tag: AssetPersistenceManager
//class AssetPersistenceManager: NSObject {
//    // MARK: Properties
//
//    /// Singleton for AssetPersistenceManager.
//    static let sharedManager = AssetPersistenceManager()
//
//    /// Internal Bool used to track if the AssetPersistenceManager finished restoring its state.
//    private var didRestorePersistenceManager = false
//
//    /// The AVAssetDownloadURLSession to use for managing AVAssetDownloadTasks.
//    fileprivate var assetDownloadURLSession: AVAssetDownloadURLSession!
//
//    /// Internal map of AVAggregateAssetDownloadTask to its corresponding Asset.
//    fileprivate var activeDownloadsMap = [AVAggregateAssetDownloadTask: Asset]()
//
//    /// Internal map of AVAggregateAssetDownloadTask to download URL.
//    fileprivate var willDownloadToUrlMap = [AVAggregateAssetDownloadTask: URL]()
//
//    // MARK: Intialization
//    public var pendingDownloadsQueue = [Asset]()
//    override private init() {
//
//        super.init()
//
//        // Create the configuration for the AVAssetDownloadURLSession.
////        let backgroundConfiguration = URLSessionConfiguration.background(withIdentifier: "AAPL-Identifier")
//        let backgroundConfiguration = URLSessionConfiguration.background(withIdentifier: Bundle.main.bundleIdentifier!)
//        
//        // Create the AVAssetDownloadURLSession using the configuration.
//        assetDownloadURLSession =
//            AVAssetDownloadURLSession(configuration: backgroundConfiguration,
//                                      assetDownloadDelegate: self, delegateQueue: OperationQueue.main)
//    }
//    
//    // MARK: Implement By OWN
//
//    func pauseOrResumeDownload(for asset: Asset, isPauseDownload : Bool = true) {
//        for taskValue in activeDownloadsMap {
//            if taskValue.value.stream.name == asset.stream.name {
//                isPauseDownload ? taskValue.key.suspend() : taskValue.key.resume()
//            }
//        }
//    }
//
//    func restoreRemainingDownload() {
//        assetDownloadURLSession.getAllTasks { tasksArray in
//            // For each task, restore the state in the app by recreating Asset structs and reusing existing AVURLAsset objects.
//            for task in tasksArray {
//                
//                task.resume()
////                guard let assetDownloadTask = task as? AVAggregateAssetDownloadTask, let assetName = task.taskDescription else { break }
//                
//                
//                print("progress", task.progress)
//                print("taskDescription", task.taskDescription)
//                print("state", task.state)
//                print("countOfBytesReceived", task.countOfBytesReceived)
//                print("countOfBytesReceived", task.countOfBytesReceived)
////                print("countOfBytesClientExpectsToReceive", task.)
//                guard let assetDownloadTask = task as? AVAggregateAssetDownloadTask else { break }
//                
//                
////                NotificationCenter.default.post(name: .AssetPersistenceManagerResumeDownload, object: nil)
//                
//                
////                guard let assetDownloadTask = task as? AVAggregateAssetDownloadTask, let assetName = task.taskDescription else { break }
////
////                let stream = StreamListManager.shared.stream(withName: assetName)
////
////                let urlAsset = assetDownloadTask.urlAsset
////
////                let asset = Asset(stream: stream, urlAsset: urlAsset)
////
////                self.activeDownloadsMap[assetDownloadTask] = asset
//            }
//            
////            NotificationCenter.default.post(name: .AssetPersistenceManagerDidRestoreState, object: nil)
//        }
//    }
//    
//    
//    
//    
//    /// Restores the Application state by getting all the AVAssetDownloadTasks and restoring their Asset structs.
//    func restorePersistenceManager() {
//        guard !didRestorePersistenceManager else { return }
//        
//        didRestorePersistenceManager = true
//        
//        // Grab all the tasks associated with the assetDownloadURLSession
//        assetDownloadURLSession.getAllTasks { tasksArray in
//            // For each task, restore the state in the app by recreating Asset structs and reusing existing AVURLAsset objects.
//            for task in tasksArray {
//                guard let assetDownloadTask = task as? AVAggregateAssetDownloadTask, let assetName = task.taskDescription else { break }
//                
////                let stream = StreamListManager.shared.stream(withName: assetName)
////                
////                let urlAsset = assetDownloadTask.urlAsset
////                
////                let asset = Asset(stream: stream, urlAsset: urlAsset)
////                
////                self.activeDownloadsMap[assetDownloadTask] = asset
//            }
//            
//            NotificationCenter.default.post(name: .AssetPersistenceManagerDidRestoreState, object: nil)
//        }
//    }
//
//    /// Triggers the initial AVAssetDownloadTask for a given Asset.
//    /// - Tag: DownloadStream
//    func downloadStream(for asset: Asset) {
//
//        // Get the default media selections for the asset's media selection groups.
//        let preferredMediaSelection = asset.urlAsset.preferredMediaSelection
//
//        /*
//         Creates and initializes an AVAggregateAssetDownloadTask to download multiple AVMediaSelections
//         on an AVURLAsset.
//         
//         For the initial download, we ask the URLSession for an AVAssetDownloadTask with a minimum bitrate
//         corresponding with one of the lower bitrate variants in the asset.
//         */
//        guard let task =
//            assetDownloadURLSession.aggregateAssetDownloadTask(with: asset.urlAsset,
//                                                               mediaSelections: [preferredMediaSelection],
//                                                               assetTitle: asset.stream.name,
//                                                               assetArtworkData: nil,
//                                                               options:
//                [AVAssetDownloadTaskMinimumRequiredMediaBitrateKey: 265_000]) else { return }
//
//        // To better track the AVAssetDownloadTask, set the taskDescription to something unique for the sample.
//        task.taskDescription = asset.stream.name
//
//        activeDownloadsMap[task] = asset
//
//        task.resume()
//
//        var userInfo = [String: Any]()
//        userInfo[Asset.Keys.name] = asset.stream.name
//        userInfo[Asset.Keys.downloadState] = Asset.DownloadState.downloading.rawValue
//        userInfo[Asset.Keys.downloadSelectionDisplayName] = displayNamesForSelectedMediaOptions(preferredMediaSelection)
////        userInfo[Asset.Keys.localPath] = willDownloadToUrlMap[aggregateAssetDownloadTask]
//        NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
//    }
//
//    /// Returns an Asset given a specific name if that Asset is associated with an active download.
//    func assetForStream(withName name: String) -> Asset? {
//        var asset: Asset?
//
//        for (_, assetValue) in activeDownloadsMap where name == assetValue.stream.name {
//            asset = assetValue
//            break
//        }
//
//        return asset
//    }
//    
//    /// Returns an Asset pointing to a file on disk if it exists.
//    func localAssetForStream(withName name: String) -> Asset? {
//        let userDefaults = UserDefaults.standard
//        guard let localFileLocation = userDefaults.value(forKey: name) as? Data else { return nil }
//        
//        var asset: Asset?
//        var bookmarkDataIsStale = false
//        do {
//            let url = try URL(resolvingBookmarkData: localFileLocation,
//                                    bookmarkDataIsStale: &bookmarkDataIsStale)
//
//            if bookmarkDataIsStale {
//                fatalError("Bookmark data is stale!")
//            }
//            
////            let urlAsset = AVURLAsset(url: url)
////            let stream = StreamListManager.shared.stream(withName: name)
////            
////            asset = Asset(stream: stream, urlAsset: urlAsset)
//            
//            return asset
//        } catch {
//            fatalError("Failed to create URL from bookmark with error: \(error)")
//        }
//    }
//
//    /// Returns the current download state for a given Asset.
////    func downloadState(for asset: Asset) -> Asset.DownloadState {
////        // Check if there is a file URL stored for this asset.
////        if let localFileLocation = localAssetForStream(withName: asset.stream.name)?.urlAsset.url {
////            // Check if the file exists on disk
////            if FileManager.default.fileExists(atPath: localFileLocation.path) {
////                return .downloaded
////            }
////        }
////
////        // Check if there are any active downloads in flight.
////        for (_, assetValue) in activeDownloadsMap where asset.stream.name == assetValue.stream.name {
////            return .downloading
////        }
////
////        return .notDownloaded
////    }
//    func downloadState(for contentId: String, completion: @escaping (Asset.DownloadState) -> Void) {
//        CoreDataHandler().fetchDownloadedUrl("DownloadContentModel") { [weak self] localAssets in
//            guard let self = self else { return }
//
//            // Check if there is a file URL stored for this asset in Core Data
//            for content in localAssets {
//                if let strContentId = content.value(forKey: "contentId") as? String, strContentId == contentId {
//                    completion(.downloaded)
//                    return
//                }
//            }
//
//            // Check if the asset is currently being downloaded
//            if self.activeDownloadsMap.contains(where: { $0.value.stream.strContentId == contentId }) {
//                completion(.downloading)
//                return
//            }
//
//            // Check if the asset is in the queue
//            if self.pendingDownloadsQueue.contains(where: { $0.stream.strContentId == contentId }) {
//                completion(.queued)
//                return
//            }
//
//            completion(.notDownloaded)
//        }
//    }
//    func cancelDownloadWithContentId(_ strContentId: String) {
//            // Check active downloads
//            if let taskEntry = activeDownloadsMap.first(where: { $0.value.stream.strContentId == strContentId }) {
//                let asset = taskEntry.value
//                print("strAssetsStreamPlayListUrl", asset.stream.playlistURL)
//                print("strAssetsStreamName", asset.stream.name)
//                print("Cancelling active download for asset: \(asset.stream.strContentId)")
//                cancelDownload(for: asset)
//            }
//            // Check pending downloads
//            else if let pendingAsset = pendingDownloadsQueue.first(where: { $0.stream.strContentId == strContentId }) {
//                print("Cancelling pending download for asset: \(pendingAsset.stream.strContentId)")
//                cancelPendingDownload(for: pendingAsset)
//            } else {
//                print("No download found for content ID: \(strContentId)")
//            }
//        }
//    
//    func cancelPendingDownload(for asset: Asset) {
//            if let index = pendingDownloadsQueue.firstIndex(of: asset) {
//                pendingDownloadsQueue.remove(at: index)
//                print("Cancelled pending download for asset: \(asset.stream.strContentId)")
//            }
//        }
//    func isAnyDownloadInProgress() -> Bool {
//        return !activeDownloadsMap.isEmpty
//    }
//    func pauseOrResumeDownloadWithContentId(_ strContentId: String, shouldPause: Bool) {
//        guard let taskEntry = activeDownloadsMap.first(where: { $0.value.stream.strContentId == strContentId }) else {
//            print("No active download found for content ID: \(strContentId)")
//            return
//        }
//
//        let asset = taskEntry.value
//
//        print("strAssetsStreamPlayListUrl", asset.stream.playlistURL)
//        print("strAssetsStreamName", asset.stream.name)
//        
//        pauseOrResumeDownload(for: asset, isPauseDownload: shouldPause)
//    }
//    
//    
//    
//    /// Deletes an Asset on disk if possible.
//    /// - Tag: RemoveDownload
//    func deleteAsset(_ asset: Asset) {
//        let userDefaults = UserDefaults.standard
//
//        do {
//            if let localFileLocation = localAssetForStream(withName: asset.stream.name)?.urlAsset.url {
//                try FileManager.default.removeItem(at: localFileLocation)
//
//                userDefaults.removeObject(forKey: asset.stream.name)
//
//                var userInfo = [String: Any]()
//                userInfo[Asset.Keys.name] = asset.stream.name
//                userInfo[Asset.Keys.downloadState] = Asset.DownloadState.notDownloaded.rawValue
//
//                
//                NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil,
//                                                userInfo: userInfo)
//            }
//        } catch {
//            print("An error occured deleting the file: \(error)")
//        }
//    }
//
//    /// Cancels an AVAssetDownloadTask given an Asset.
//    /// - Tag: CancelDownload
//    func cancelDownload(for asset: Asset) {
//        var task: AVAggregateAssetDownloadTask?
//
//        for (taskKey, assetVal) in activeDownloadsMap where asset == assetVal {
//            task = taskKey
//            break
//        }
//
//        task?.cancel()
//    }
//}
//
///// Return the display names for the media selection options that are currently selected in the specified group
//func displayNamesForSelectedMediaOptions(_ mediaSelection: AVMediaSelection) -> String {
//
//    var displayNames = ""
//
//    guard let asset = mediaSelection.asset else {
//        return displayNames
//    }
//
//    // Iterate over every media characteristic in the asset in which a media selection option is available.
//    for mediaCharacteristic in asset.availableMediaCharacteristicsWithMediaSelectionOptions {
//        /*
//         Obtain the AVMediaSelectionGroup object that contains one or more options with the
//         specified media characteristic, then get the media selection option that's currently
//         selected in the specified group.
//         */
//        guard let mediaSelectionGroup =
//            asset.mediaSelectionGroup(forMediaCharacteristic: mediaCharacteristic),
//            let option = mediaSelection.selectedMediaOption(in: mediaSelectionGroup) else { continue }
//
//        // Obtain the display string for the media selection option.
//        if displayNames.isEmpty {
//            displayNames += " " + option.displayName
//        } else {
//            displayNames += ", " + option.displayName
//        }
//    }
//
//    return displayNames
//}
//
///**
// Extend `AssetPersistenceManager` to conform to the `AVAssetDownloadDelegate` protocol.
// */
//extension AssetPersistenceManager: AVAssetDownloadDelegate {
//
//    /// Tells the delegate that the task finished transferring data.
//    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
//        let userDefaults = UserDefaults.standard
//
//        /*
//         This is the ideal place to begin downloading additional media selections
//         once the asset itself has finished downloading.
//         */
//        guard let task = task as? AVAggregateAssetDownloadTask,
//            let asset = activeDownloadsMap.removeValue(forKey: task) else { return }
//
//        guard let downloadURL = willDownloadToUrlMap.removeValue(forKey: task) else { return }
//
//        // Prepare the basic userInfo dictionary that will be posted as part of our notification.
//        var userInfo = [String: Any]()
//        userInfo[Asset.Keys.name] = asset.stream.name
//
//        if let error = error as NSError? {
//            switch (error.domain, error.code) {
//            case (NSURLErrorDomain, NSURLErrorCancelled):
//                /*
//                 This task was canceled, you should perform cleanup using the
//                 URL saved from AVAssetDownloadDelegate.urlSession(_:assetDownloadTask:didFinishDownloadingTo:).
//                 */
//                guard let localFileLocation = localAssetForStream(withName: asset.stream.name)?.urlAsset.url else { return }
//
//                do {
//                    try FileManager.default.removeItem(at: localFileLocation)
//
//                    userDefaults.removeObject(forKey: asset.stream.name)
//                } catch {
//                    print("An error occured trying to delete the contents on disk for \(asset.stream.name): \(error)")
//                }
//
//                userInfo[Asset.Keys.downloadState] = Asset.DownloadState.notDownloaded.rawValue
//
//            case (NSURLErrorDomain, NSURLErrorUnknown):
//                fatalError("Downloading HLS streams is not supported in the simulator.")
//
//            default:
////                fatalError("An unexpected error occured \(error.domain)")
//                print("An unexpected error occured \(error.domain)")
//            }
//        } else {
//            do {
//                let bookmark = try downloadURL.bookmarkData()
//
//                userDefaults.set(bookmark, forKey: asset.stream.name)
//            } catch {
//                print("Failed to create bookmarkData for download URL.")
//            }
//
//            userInfo[Asset.Keys.downloadState] = Asset.DownloadState.downloaded.rawValue
//            userInfo[Asset.Keys.downloadSelectionDisplayName] = ""
//        }
//
//        NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
//    }
//
//    /// Method called when the an aggregate download task determines the location this asset will be downloaded to.
//    func urlSession(_ session: URLSession, aggregateAssetDownloadTask: AVAggregateAssetDownloadTask,
//                    willDownloadTo location: URL) {
//
//        /*
//         This delegate callback should only be used to save the location URL
//         somewhere in your application. Any additional work should be done in
//         `URLSessionTaskDelegate.urlSession(_:task:didCompleteWithError:)`.
//         */
//        
//        willDownloadToUrlMap[aggregateAssetDownloadTask] = location
////        var userInfo = [String: Any]()
////        userInfo[Asset.Keys.localPath] = location
////
////        NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
//        
//    }
//
//    /// Method called when a child AVAssetDownloadTask completes.
//    func urlSession(_ session: URLSession, aggregateAssetDownloadTask: AVAggregateAssetDownloadTask,
//                    didCompleteFor mediaSelection: AVMediaSelection) {
//        /*
//         This delegate callback provides an AVMediaSelection object which is now fully available for
//         offline use. You can perform any additional processing with the object here.
//         */
//
//        guard let asset = activeDownloadsMap[aggregateAssetDownloadTask] else { return }
//
//        // Prepare the basic userInfo dictionary that will be posted as part of our notification.
//        var userInfo = [String: Any]()
//        userInfo[Asset.Keys.name] = asset.stream.name
//
//        aggregateAssetDownloadTask.taskDescription = asset.stream.name
//
//        aggregateAssetDownloadTask.resume()
//
//        userInfo[Asset.Keys.downloadState] = Asset.DownloadState.downloading.rawValue
//        userInfo[Asset.Keys.downloadSelectionDisplayName] = displayNamesForSelectedMediaOptions(mediaSelection)
//        userInfo[Asset.Keys.localPath] = willDownloadToUrlMap[aggregateAssetDownloadTask]
//        NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
//    }
//
//    /// Method to adopt to subscribe to progress updates of an AVAggregateAssetDownloadTask.
//    func urlSession(_ session: URLSession, aggregateAssetDownloadTask: AVAggregateAssetDownloadTask,
//                    didLoad timeRange: CMTimeRange, totalTimeRangesLoaded loadedTimeRanges: [NSValue],
//                    timeRangeExpectedToLoad: CMTimeRange, for mediaSelection: AVMediaSelection) {
//
//        // This delegate callback should be used to provide download progress for your AVAssetDownloadTask.
//        guard let asset = activeDownloadsMap[aggregateAssetDownloadTask] else { return }
//
//        var percentComplete = 0.0
//        for value in loadedTimeRanges {
//            let loadedTimeRange: CMTimeRange = value.timeRangeValue
//            percentComplete +=
//                loadedTimeRange.duration.seconds / timeRangeExpectedToLoad.duration.seconds
//        }
//
//        var userInfo = [String: Any]()
//        userInfo[Asset.Keys.name] = asset.stream.name
//        userInfo[Asset.Keys.strContentId] = asset.stream.strContentId
//        userInfo[Asset.Keys.percentDownloaded] = percentComplete
//
//        NotificationCenter.default.post(name: .AssetDownloadProgress, object: nil, userInfo: userInfo)
//    }
//}
//
//extension Notification.Name {
//    /// Notification for when download progress has changed.
//    static let AssetDownloadProgress = Notification.Name(rawValue: "AssetDownloadProgressNotification")
//    
//    /// Notification for when the download state of an Asset has changed.
//    static let AssetDownloadStateChanged = Notification.Name(rawValue: "AssetDownloadStateChangedNotification")
//    
//    /// Notification for when AssetPersistenceManager has completely restored its state.
//    static let AssetPersistenceManagerDidRestoreState = Notification.Name(rawValue: "AssetPersistenceManagerDidRestoreStateNotification")
//    
//    static let AssetPersistenceManagerResumeDownload = Notification.Name(rawValue: "AssetPersistenceManagerResumeDownload")
//}







//MARK: -=-=-=-=-=-=-=-=-=-=-=-=-=-






import Foundation
import AVFoundation

class AssetPersistenceManager: NSObject {
    static let sharedManager = AssetPersistenceManager()

    fileprivate var assetDownloadURLSession: AVAssetDownloadURLSession!
    fileprivate var activeDownloadsMap = [AVAggregateAssetDownloadTask: Asset]()
    fileprivate var willDownloadToUrlMap = [AVAggregateAssetDownloadTask: URL]()
    public var pendingDownloadsQueue = [Asset]()
    fileprivate var activeDownloadsSet = Set<Asset>()
    private let maxConcurrentDownloads = 5

    override private init() {
        super.init()
        let backgroundConfiguration = URLSessionConfiguration.background(withIdentifier: Bundle.main.bundleIdentifier!)
        assetDownloadURLSession = AVAssetDownloadURLSession(configuration: backgroundConfiguration, assetDownloadDelegate: self, delegateQueue: OperationQueue.main)
    }

    func pauseOrResumeDownload(for asset: Asset, isPauseDownload: Bool = true) {
        for taskValue in activeDownloadsMap {
            if taskValue.value.stream.strContentId == asset.stream.strContentId {
                isPauseDownload ? taskValue.key.suspend() : taskValue.key.resume()
            }
        }
    }

    func restoreRemainingDownload() {
        assetDownloadURLSession.getAllTasks { tasksArray in
            for task in tasksArray {
                task.resume()
                guard let assetDownloadTask = task as? AVAggregateAssetDownloadTask else { break }
                guard let asset = self.activeDownloadsMap[assetDownloadTask] else { continue }
                self.startDownload(for: asset)
            }
        }
    }

    func restorePersistenceManager() {
        assetDownloadURLSession.getAllTasks { tasksArray in
            for task in tasksArray {
                guard let assetDownloadTask = task as? AVAggregateAssetDownloadTask, let assetName = task.taskDescription else { break }
            }
            NotificationCenter.default.post(name: .AssetPersistenceManagerDidRestoreState, object: nil)
        }
    }

    func downloadStream(for asset: Asset) {
        if pendingDownloadsQueue.contains(asset) || activeDownloadsSet.contains(asset) {
            return
        }

        if activeDownloadsSet.count < maxConcurrentDownloads {
            startDownload(for: asset)
        } else {
            pendingDownloadsQueue.append(asset)
        }
    }

    func startDownload(for asset: Asset) {
        let preferredMediaSelection = asset.urlAsset.preferredMediaSelection

        guard let task = assetDownloadURLSession.aggregateAssetDownloadTask(
            with: asset.urlAsset,
            mediaSelections: [preferredMediaSelection],
            assetTitle: asset.stream.name,
            assetArtworkData: nil,
            options: [AVAssetDownloadTaskMinimumRequiredMediaBitrateKey: 120_807]
        ) else { return }

        task.taskDescription = asset.stream.strContentId

        activeDownloadsMap[task] = asset
        activeDownloadsSet.insert(asset)

        print("Added task for asset: \(asset.stream.strContentId)")
        task.resume()

        var userInfo = [String: Any]()
        userInfo[Asset.Keys.strContentId] = asset.stream.strContentId
        userInfo[Asset.Keys.downloadState] = Asset.DownloadState.downloading.rawValue
        userInfo[Asset.Keys.downloadSelectionDisplayName] = displayNamesForSelectedMediaOptions(preferredMediaSelection)
        NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
    }

    func handleNextInQueue() {
        if let nextAsset = pendingDownloadsQueue.first {
            pendingDownloadsQueue.removeFirst()
            startDownload(for: nextAsset)
        }
    }

    func isAssetInQueue(contentId: String) -> Bool {
        // Check if any asset in the pending downloads queue or active downloads set has the same contentId
        for asset in pendingDownloadsQueue {
            if asset.stream.strContentId == contentId {
                return true
            }
        }
        for asset in activeDownloadsSet {
            if asset.stream.strContentId == contentId {
                return true
            }
        }
        return false
    }

    func displayNamesForSelectedMediaOptions(_ mediaSelection: AVMediaSelection) -> String {
        var displayNames = ""

        guard let asset = mediaSelection.asset else {
            return displayNames
        }

        // Iterate over every media characteristic in the asset in which a media selection option is available.
        for mediaCharacteristic in asset.availableMediaCharacteristicsWithMediaSelectionOptions {
            guard let mediaSelectionGroup = asset.mediaSelectionGroup(forMediaCharacteristic: mediaCharacteristic),
                  let option = mediaSelection.selectedMediaOption(in: mediaSelectionGroup) else { continue }

            // Obtain the display string for the media selection option.
            if displayNames.isEmpty {
                displayNames += " " + option.displayName
            } else {
                displayNames += ", " + option.displayName
            }
        }

        return displayNames
    }

    func assetForStream(withName name: String) -> Asset? {
        var asset: Asset?
        for (_, assetValue) in activeDownloadsMap where name == assetValue.stream.strContentId {
            asset = assetValue
            break
        }
        return asset
    }

    func localAssetForStream(withName name: String) -> Asset? {
        let userDefaults = UserDefaults.standard
        guard let localFileLocation = userDefaults.value(forKey: name) as? Data else { return nil }
        
        var bookmarkDataIsStale = false
        do {
            let url = try URL(resolvingBookmarkData: localFileLocation, bookmarkDataIsStale: &bookmarkDataIsStale)
            
            if bookmarkDataIsStale {
                fatalError("Bookmark data is stale!")
            }

            // Return the asset with the resolved URL
            // You need to update this to return an appropriate asset object
            // For now, just creating a dummy asset to demonstrate
            let asset = Asset(stream: Stream(name: name, playlistURL: "", strContentId: ""), urlAsset: AVURLAsset(url: url))
            return asset
        } catch {
            fatalError("Failed to create URL from bookmark with error: \(error)")
        }
    }

    func downloadState(for contentId: String, completion: @escaping (Asset.DownloadState) -> Void) {
        CoreDataHandler().fetchDownloadedUrl("DownloadContentModel") { [weak self] localAssets in
            guard let self = self else { return }

            // Check if there is a file URL stored for this asset in Core Data
            for content in localAssets {
                if let strContentId = content.value(forKey: "contentId") as? String, strContentId == contentId {
                    completion(.downloaded)
                    return
                }
            }
            if let task = self.activeDownloadsMap.first(where: { $0.value.stream.strContentId == contentId }) {
                let taskKey = task.key
                completion(taskKey.state == .suspended ? .Paused : .downloading)
                return
            }

            // Check if the asset is currently being downloaded
            if self.activeDownloadsMap.contains(where: { $0.value.stream.strContentId == contentId }) {
                completion(.downloading)
                return
            }

            // Check if the asset is in the queue
            if self.pendingDownloadsQueue.contains(where: { $0.stream.strContentId == contentId }) {
                completion(.queued)
                return
            }

            completion(.notDownloaded)
        }
    }

    func deleteAsset(_ asset: Asset) {
        let userDefaults = UserDefaults.standard
        do {
            if let localFileLocation = localAssetForStream(withName: asset.stream.name)?.urlAsset.url {
                try FileManager.default.removeItem(at: localFileLocation)
                userDefaults.removeObject(forKey: asset.stream.strContentId)
                var userInfo = [String: Any]()
                userInfo[Asset.Keys.strContentId] = asset.stream.strContentId
                userInfo[Asset.Keys.downloadState] = Asset.DownloadState.notDownloaded.rawValue
                NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
            }
        } catch {
            print("An error occurred deleting the file: \(error)")
        }
    }
    
    func pauseOrResumeDownloadWithContentId(_ strContentId: String, shouldPause: Bool) {
        guard let taskEntry = activeDownloadsMap.first(where: { $0.value.stream.strContentId == strContentId }) else {
            print("No active download found for content ID: \(strContentId)")
            return
        }

        let asset = taskEntry.value

        print("strAssetsStreamPlayListUrl", asset.stream.playlistURL)
        print("strAssetsStreamName", asset.stream.name)
        
        pauseOrResumeDownload(for: asset, isPauseDownload: shouldPause)
        
        var userInfo = [String: Any]()
        userInfo[Asset.Keys.strContentId] = asset.stream.strContentId
        userInfo[Asset.Keys.downloadState] = shouldPause ? Asset.DownloadState.Paused.rawValue : Asset.DownloadState.downloading.rawValue
        
        NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
    }

    func cancelDownloadWithContentId(_ strContentId: String) {
            // Check active downloads
            if let taskEntry = activeDownloadsMap.first(where: { $0.value.stream.strContentId == strContentId }) {
                let asset = taskEntry.value
                print("strAssetsStreamPlayListUrl", asset.stream.playlistURL)
                print("strAssetsStreamName", asset.stream.name)
                print("Cancelling active download for asset: \(asset.stream.strContentId)")
                cancelDownload(for: asset)
            }
            // Check pending downloads
            else if let pendingAsset = pendingDownloadsQueue.first(where: { $0.stream.strContentId == strContentId }) {
                print("Cancelling pending download for asset: \(pendingAsset.stream.strContentId)")
                cancelPendingDownload(for: pendingAsset)
            } else {
                print("No download found for content ID: \(strContentId)")
            }
        }
    
    func cancelPendingDownload(for asset: Asset) {
            if let index = pendingDownloadsQueue.firstIndex(of: asset) {
                pendingDownloadsQueue.remove(at: index)
                print("Cancelled pending download for asset: \(asset.stream.strContentId)")
            }
        }

        func cancelDownload(for asset: Asset) {
            print("Attempting to cancel download for asset: \(asset.stream.name)")

            if let index = pendingDownloadsQueue.firstIndex(of: asset) {
                pendingDownloadsQueue.remove(at: index)
                return
            }

            var task: AVAggregateAssetDownloadTask?
            
            for (taskKey, assetVal) in activeDownloadsMap {
                print("Checking task for asset: \(assetVal.stream.strContentId)")
                if asset.stream.strContentId == assetVal.stream.strContentId {
                    task = taskKey
                    break
                } else {
                    print("Asset does not match. Searched: \(asset.stream.strContentId), Found: \(assetVal.stream.strContentId)")
                }
            }
            
            if let task = task {
                print("Cancelling task for asset: \(asset.stream.strContentId)")
                task.cancel()
                
                activeDownloadsMap.removeValue(forKey: task)
                activeDownloadsSet.remove(asset)
                
                var userInfo = [String: Any]()
                userInfo[Asset.Keys.strContentId] = asset.stream.strContentId
                userInfo[Asset.Keys.downloadState] = Asset.DownloadState.notDownloaded.rawValue
                
                NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
                
                handleNextInQueue()
            } else {
                print("No task found for asset: \(asset.stream.strContentId)")
            }
        }

    func isAnyDownloadInProgress() -> Bool {
        return !activeDownloadsMap.isEmpty
    }
    
    func updateDownloadProgress(for asset: Asset, progress: Double) {
        NotificationCenter.default.post(name: .AssetDownloadProgress, object: nil, userInfo: [
            Asset.Keys.strContentId: asset.stream.strContentId,
            Asset.Keys.percentDownloaded: progress
        ])
            }
        }

        extension AssetPersistenceManager: AVAssetDownloadDelegate {
            func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
                guard let task = task as? AVAggregateAssetDownloadTask, let asset = activeDownloadsMap.removeValue(forKey: task) else { return }

                activeDownloadsSet.remove(asset)
                guard let downloadURL = willDownloadToUrlMap.removeValue(forKey: task) else { return }

                var userInfo = [String: Any]()
                userInfo[Asset.Keys.strContentId] = asset.stream.strContentId

                if let error = error as NSError? {
                    switch (error.domain, error.code) {
                    case (NSURLErrorDomain, NSURLErrorCancelled):
                        guard let localFileLocation = localAssetForStream(withName: asset.stream.strContentId)?.urlAsset.url else { return }

                        do {
                            try FileManager.default.removeItem(at: localFileLocation)
                        } catch {
                            print("An error occurred trying to delete the contents on disk for \(asset.stream.strContentId): \(error)")
                        }

                        userInfo[Asset.Keys.downloadState] = Asset.DownloadState.notDownloaded.rawValue

                    case (NSURLErrorDomain, NSURLErrorUnknown):
                        fatalError("Downloading HLS streams is not supported in the simulator.")

                    default:
                        print("An unexpected error occurred \(error.domain)")
                    }
                } else {
                    do {
                        let bookmark = try downloadURL.bookmarkData()
                        let userDefaults = UserDefaults.standard
                        userDefaults.set(bookmark, forKey: asset.stream.strContentId)
                    } catch {
                        print("Failed to create bookmarkData for download URL.")
                    }
                    userInfo[Asset.Keys.localPath] = downloadURL
                    userInfo[Asset.Keys.downloadState] = Asset.DownloadState.downloaded.rawValue
                    userInfo[Asset.Keys.downloadSelectionDisplayName] = ""
                }

                NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
                handleNextInQueue()
            }

            func urlSession(_ session: URLSession, aggregateAssetDownloadTask: AVAggregateAssetDownloadTask, willDownloadTo location: URL) {
                willDownloadToUrlMap[aggregateAssetDownloadTask] = location
            }

            func urlSession(_ session: URLSession, aggregateAssetDownloadTask: AVAggregateAssetDownloadTask, didCompleteFor mediaSelection: AVMediaSelection) {
                guard let asset = activeDownloadsMap[aggregateAssetDownloadTask] else { return }

                var userInfo = [String: Any]()
                userInfo[Asset.Keys.strContentId] = asset.stream.strContentId

                aggregateAssetDownloadTask.taskDescription = asset.stream.strContentId

                aggregateAssetDownloadTask.resume()

                userInfo[Asset.Keys.downloadState] = Asset.DownloadState.downloading.rawValue
                userInfo[Asset.Keys.downloadSelectionDisplayName] = displayNamesForSelectedMediaOptions(mediaSelection)
                userInfo[Asset.Keys.localPath] = willDownloadToUrlMap[aggregateAssetDownloadTask]
                NotificationCenter.default.post(name: .AssetDownloadStateChanged, object: nil, userInfo: userInfo)
            }

            func urlSession(_ session: URLSession, aggregateAssetDownloadTask: AVAggregateAssetDownloadTask, didLoad timeRange: CMTimeRange, totalTimeRangesLoaded loadedTimeRanges: [NSValue], timeRangeExpectedToLoad: CMTimeRange, for mediaSelection: AVMediaSelection) {
                guard let asset = activeDownloadsMap[aggregateAssetDownloadTask] else { return }

                var percentComplete = 0.0
                for value in loadedTimeRanges {
                    let loadedTimeRange: CMTimeRange = value.timeRangeValue
                    percentComplete += loadedTimeRange.duration.seconds / timeRangeExpectedToLoad.duration.seconds
                }

                var userInfo = [String: Any]()
                userInfo[Asset.Keys.name] = asset.stream.name
                userInfo[Asset.Keys.strContentId] = asset.stream.strContentId
                userInfo[Asset.Keys.percentDownloaded] = percentComplete

                NotificationCenter.default.post(name: .AssetDownloadProgress, object: nil, userInfo: userInfo)
            }
        }

        extension Notification.Name {
            static let AssetDownloadProgress = Notification.Name(rawValue: "AssetDownloadProgressNotification")
            static let AssetDownloadStateChanged = Notification.Name(rawValue: "AssetDownloadStateChangedNotification")
            static let AssetPersistenceManagerDidRestoreState = Notification.Name(rawValue: "AssetPersistenceManagerDidRestoreStateNotification")
            static let AssetPersistenceManagerResumeDownload = Notification.Name(rawValue: "AssetPersistenceManagerResumeDownload")
        }
