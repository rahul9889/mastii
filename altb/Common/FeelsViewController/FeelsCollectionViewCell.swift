//
//  FeelsCollectionViewCell.swift
//  altb
//
//  Created by Santanu's MacBook Air on 07/04/25.
//

import UIKit
import AVFoundation

class FeelsCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var playPauseButton: UIButton!
    @IBOutlet weak var thumbnailImageView: UIImageView!
    @IBOutlet weak var playerContainerView: UIView!
    @IBOutlet weak var controlsView: UIView!

    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var hideTimer: Timer?
    
    @IBOutlet weak var CrownsLbl : UILabel!
    @IBOutlet weak var CrownButton: UIButton!
    var isPlaying = false
    var content: Contents?
    var viewController: UIViewController?
    var storyBoard: UIStoryboard?

    override func awakeFromNib() {
        super.awakeFromNib()
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        longPressGesture.minimumPressDuration = 0
        playerContainerView.addGestureRecognizer(longPressGesture)
        playPauseButton.addTarget(self, action: #selector(didTapDown), for: .touchDown)
        playPauseButton.addTarget(self, action: #selector(didTapUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        setupPlayerLayer()
        setupTapGesture()
        controlsView.isUserInteractionEnabled = true
        
        if Globals.isSubscribe{
            self.CrownsLbl.isHidden = true
            self.CrownButton.isHidden = true
        }
        else{
            self.CrownsLbl.isHidden = false
            self.CrownButton.isHidden = false
        }
    }
    @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            pause()
        case .ended, .cancelled, .failed:
            play()
        default:
            break
        }
    }

    private func setupPlayerLayer() {
        playerLayer = AVPlayerLayer()
        playerLayer?.videoGravity = .resizeAspect
        playerContainerView.layer.addSublayer(playerLayer!)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = playerContainerView.bounds
    }

    func configure(with url: URL, placeholderURL: URL?, content: Contents) {
        self.content = content
        stop()
        player = AVPlayer(url: url)
        playerLayer?.player = player
        thumbnailImageView.isHidden = false
        isPlaying = false // Start as paused

        if let placeholderURL = placeholderURL {
            loadImage(from: placeholderURL)
        }

        addLoopObserver()
    }

    private func loadImage(from url: URL) {
        DispatchQueue.global().async {
            if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self.thumbnailImageView.image = image
                }
            }
        }
    }
    
    
    @IBAction func SubscribeCrownButtonTapped(_ sender: UIButton) {
        let _ = Utils.checkUserSubscribeVaildityPush(viewController: self.viewController ?? UIViewController())
        
    }
    

    private func setupTapGesture() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleCellTap))
        controlsView.addGestureRecognizer(tap)
    }

    @objc private func handleCellTap() {
        showPlayPauseButton()
    }

    @IBAction func playPauseButtonTapped(_ sender: UIButton) {
        togglePlayback()
    }

    private func togglePlayback() {
        guard let player = player else { return }

        if isPlaying {
            pause()
        } else {
            play()
        }
    }

    @objc func didTapDown() {
        pause()
    }

    @objc func didTapUp() {
        play()
    }
    @IBAction func showButtonTapped(_ sender: UIButton) {
        if let mapping_id = content?.mapping_id {
            if mapping_id != ""{
                let storyboard = UIStoryboard(name: "Home", bundle: nil)
                if let contentDetailVC = storyboard.instantiateViewController(withIdentifier: "ContentDetailViewController") as? ContentDetailViewController {
                    contentDetailVC.contentId = mapping_id
                    viewController?.hidesBottomBarWhenPushed = true
                    viewController?.navigationController?.pushViewController(contentDetailVC, animated: true)
                }
                
            }
            else{
                Toast.showToast(message: "Content is not Available", controller: self.viewController ?? UIViewController())
            }
            
        }
    }

    @IBAction func shareButtonTapped(_ button: UIButton) {
        
        self.pause()
        print("Share Button tapped")
        if let contentt = content, let shareURL = URL(string: contentt.share_url ?? "") {
            let activityVC = UIActivityViewController(activityItems: [shareURL], applicationActivities: nil)
            activityVC.completionWithItemsHandler = { activityType, completed, returnedItems, error in
                self.play()
            }
            activityVC.popoverPresentationController?.sourceView = button
            viewController?.present(activityVC, animated: true, completion: nil)
        } else {
            print("Invalid Share URL: \(String(describing: content?.share_url))")
        }
    }
    
  

    func play() {
        player?.play()
        isPlaying = true
//        playPauseButton.setImage(UIImage(named: "ic_pause"), for: .normal)
        showPlayPauseButton()
        startHideTimer()
    }

    func stop() {
        player?.pause()
        isPlaying = false
        player?.seek(to: .zero)
        playPauseButton.isHidden = false
        hideTimer?.invalidate()
    }

    func pause() {
        player?.pause()
        isPlaying = false
//        playPauseButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
        playPauseButton.isHidden = false
        hideTimer?.invalidate() // Stop the auto-hide timer when paused
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        stop()
        playerLayer?.player = nil
        player = nil
        thumbnailImageView.isHidden = false
        thumbnailImageView.image = nil
        hideTimer?.invalidate()
    }

    private func showPlayPauseButton() {
        playPauseButton.isHidden = false
        startHideTimer() // Reset timer on interaction
    }

    private func startHideTimer() {
        hideTimer?.invalidate()
        hideTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { [weak self] _ in
            if self?.isPlaying == true {
                self?.playPauseButton.isHidden = true
            }
        }
    }

    private func addLoopObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(playerDidFinishPlaying),
                                               name: .AVPlayerItemDidPlayToEndTime, object: player?.currentItem)
    }

    @objc private func playerDidFinishPlaying() {
        player?.seek(to: .zero)
        play()
    }
}
