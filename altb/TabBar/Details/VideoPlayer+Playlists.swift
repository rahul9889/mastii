//
//  VideoPlayer+Episodes.swift
//  altb
//
//  Created by Sasikumar D on 03/07/23.
//

import UIKit

extension VideoPlayer {
    func getEpisodesWithSeasonId(_ seasonId: String,
                                 offSet: Int = 0) {
        DispatchQueue.global().async {
            HomeRequest().getEpisodesForSeason(seasonId: seasonId, maxCount: "15", offSet: "\(offSet)") { response, error in
                DispatchQueue.main.async {
                    if let res = response as? ModelSeasonEpisodes {
                        if offSet == 0 {
                            self.playlistItems = [ModelSeasonEpisode]()
                        }
                        if res.content.isEmpty == false {
                            self.playlistItems.append(contentsOf: res.content)
                        }
                        self.didPlaylistReceived = true
                    }
                }
            }
        }
    }
    func fetchNextContent(_ currentContentId: String?) -> ModelSeasonEpisode? {
        guard let contentId = currentContentId else { return nil }
        if let index = self.playlistItems.lastIndex(where: { (item) -> Bool in
            return item.id == contentId
        }), index + 1 <= self.playlistItems.count {
            return index + 1 == self.playlistItems.count ? nil : self.playlistItems[safe: index + 1]
        }
        return nil
    }
    func removeDidFinishPlaybackObserver() {
        
    }
}
