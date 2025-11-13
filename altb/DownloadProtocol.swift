//
//  DownloadProtocol.swift
//  altb
//
//  Created by MTV on 09/07/24.
//

import Foundation

protocol DownloadManagerDelegate: AnyObject {
    func downloadStateChanged(url: URL, state: DownloadOperation.DownloadState)
    func downloadProgressChanged(url: URL, progress: Float)

}

class DownloadOperation: Operation {
    var segmentURL: URL
    var localURL: URL?
    weak var delegate: DownloadManagerDelegate?
    
    private var task: URLSessionDownloadTask?
       private var progress = Progress()
       
       
    
    enum DownloadState {
        case queued
        case downloading
        case completed
        case failed(Error?)
    }

    init(segmentURL: URL) {
        self.segmentURL = segmentURL
    }

    override func main() {
           guard !isCancelled else { return }
           
           delegate?.downloadStateChanged(url: segmentURL, state: .queued)
           
           let downloadTask = URLSession.shared.downloadTask(with: segmentURL) { [weak self] (url, response, error) in
               guard let self = self else { return }
               
               defer {
                   self.task = nil
               }
               
               if let error = error {
                   self.delegate?.downloadStateChanged(url: self.segmentURL, state: .failed(error))
               } else if let url = url {
                   let destinationURL = self.getDocumentsDirectory().appendingPathComponent(self.segmentURL.lastPathComponent)
                   
                   do {
                       try FileManager.default.moveItem(at: url, to: destinationURL)
                       self.localURL = destinationURL
                       self.delegate?.downloadStateChanged(url: self.segmentURL, state: .completed)
                   } catch {
                       self.delegate?.downloadStateChanged(url: self.segmentURL, state: .failed(error))
                   }
               }
           }
           
           // Track progress
           downloadTask.observe(\.progress, options: [.new]) { [weak self] (task, observedChange) in
               guard let self = self else { return }
               
               // Update progress
               let progress = Float(task.progress.fractionCompleted)
               print(progress)
               self.delegate?.downloadProgressChanged(url: self.segmentURL, progress: progress)
           }
           
           self.task = downloadTask
           downloadTask.resume()
           delegate?.downloadStateChanged(url: segmentURL, state: .downloading)
       }
    
    
    func getDocumentsDirectory() -> URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
