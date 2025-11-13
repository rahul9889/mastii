//
//  FullScreenPlayer.swift
//  altb
//
//  Created by Raju Panwar on 10/12/22.
//

import Foundation
import UIKit
import AVKit
import YouboraLib
import YouboraAVPlayerAdapter

class FullScreenPlayer : UIViewController {
	
	@IBOutlet weak var optionsBg: UIView!
	@IBOutlet weak var playButton: UIButton!
	@IBOutlet weak var speakerButton: UIButton!
	@IBOutlet weak var fullScreenButton: UIButton!
    @IBOutlet weak var sliderSeekbar: UISlider!{
        didSet {
            self.sliderSeekbar.addTarget(self, action: #selector(onTapToSlide), for: .touchDragInside)
        }
    }
    @IBOutlet weak var volumeSlider: UISlider!
    
    @IBOutlet weak var titleLbl: UILabel!
    
    @IBOutlet weak var ageLbl: UILabel!
    
    @IBOutlet weak var genreLbl: UILabel!
    
    @IBOutlet weak var imgThumnail: UIImageView!
    
    @IBOutlet weak var sliderStackView: UIStackView!
    
    @IBOutlet weak var durationLbl: UILabel!
    @IBOutlet weak var timerLbl: UILabel!
    
    let options = YBOptions()
    var plugin = YBPlugin(options: nil)
	var player: AVPlayer?
	var contentId: String?
	var avPlayerLayer : AVPlayerLayer!
    var lastVolume = 0.0
    fileprivate let seekDuration = 10.0
    var optionsTimer : Timer?
    var leaveFullScreen: ((_ player: AVPlayer?, _ playerLayer: AVPlayerLayer?)->())?
    var ageRating : String = ""
    var agegroup_player_title : String = ""
    var titleStr : String = ""
    var genreStr : String = ""
    var spriteImageUrl : String = ""
    private var thumanilImage : UIImage? = nil
    
	override func viewDidLoad() {
        self.setData()
        self.downlodThumnailImage()
        NotificationCenter.default.addObserver(self, selector: #selector(volumeChangeNotificationReceived(_:)), name: NSNotification.Name(rawValue: "setPlayerAudioValue"), object: nil)
        self.showItems()
//        volumeSlider.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
      
        volumeSlider.setThumbImage(UIImage(named: "slider_thumb"), for: .normal)

    }
    
    @IBAction func backClicked(_ sender: Any) {
        self.leaveScreen()
    }
    
    
    @objc func volumeChangeNotificationReceived(_ notification: NSNotification) {
        print("playerFirst:-")
        if let audioValue = notification.userInfo?["playerAudioValue"] as? Float {
            print("playerAudio:-", audioValue)
            self.volumeSlider.value = audioValue
            
            if audioValue <= 0.0 {
                speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
            }  else {
                speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
                
            }
        }
    }

   
    private func downlodThumnailImage() {
        if self.thumanilImage == nil {
            if let url = URL(string: self.spriteImageUrl) {
                let urlRequest = URLRequest(url: url)
                URLSession.shared.dataTask(with: urlRequest) { data, response, error in
                    DispatchQueue.main.async {
                        if let data = data {
                            print("Image is Downloaded")
                            self.thumanilImage = UIImage(data: data)
                            self.imgThumnail.image = self.thumanilImage
                        }
                    }
                }.resume()
            }
        }
    }
    
    private func scribingAndPositioning(show : Bool) {
      
        let trackRec = self.sliderSeekbar.trackRect(forBounds: self.sliderSeekbar.bounds)
        let thumbRect = self.sliderSeekbar.thumbRect(forBounds: self.sliderSeekbar.bounds, trackRect: trackRec, value: self.sliderSeekbar.value)
        if show == true {
            self.imgThumnail.isHidden = false
            
            let x = thumbRect.origin.x + self.sliderSeekbar.frame.origin.x + 30
            let y = self.sliderStackView.frame.origin.y - 45
            self.imgThumnail.center = CGPoint(x: x, y: y)
        } else {
            self.imgThumnail.isHidden = true
        }
    }
    
    private func setThumnailToImage() {
        DispatchQueue.main.async {
            if let duration = self.player?.currentItem?.duration {
                let value = Float64(self.sliderSeekbar.value)
//                * CMTimeGetSeconds(duration)
                self.setSpriteImage(position: value * 1000)
            }
        }
    }
    
    private var isThumbSeek : Bool = false
    
    @objc private func onTapToSlide() {
        self.isThumbSeek = true
        if self.sliderSeekbar.isTracking == true {
            self.setThumnailToImage()
            self.scribingAndPositioning(show: true)
        } else {
            guard let duration = self.player?.currentItem?.duration else { return }
            let value = Float64(self.sliderSeekbar.value) * CMTimeGetSeconds(duration)
            if value.isNaN == false {
                let seekTime = CMTime(value: CMTimeValue(value), timescale: 1)
                self.player?.seek(to: seekTime, completionHandler: { completed in
                    if completed {
                        self.isThumbSeek = false
                        self.scribingAndPositioning(show: false)
                    }
                })
            }
        }
    }
    
    private func setSpriteImage(position : Double)  {
        if let thumanilImage = thumanilImage {
            let interval = 5 * 1000
           // let row = 29
            let coulmn = 10
            let height = 127
            let width = 224
            
            var x = 0
            var y = 0
        
            
            let square = Int(position) / interval
            y = square / coulmn  // 0
            x = square % coulmn //0
            
            UIGraphicsBeginImageContext(CGSize(width: width, height: height))
            let xCrop = CGFloat(x) * CGFloat(width) * thumanilImage.scale
            let yCrop = CGFloat(y) * CGFloat(height) * thumanilImage.scale
            
            let wCrop = CGFloat(width) * thumanilImage.scale
            let hCrop = CGFloat(height) * thumanilImage.scale
            
            if let croppedImage = self.thumanilImage?.cgImage?.cropping(to: CGRect.init(x: xCrop, y: yCrop, width: wCrop, height: hCrop)) {
                let newImage  = UIImage.init(cgImage: croppedImage)
                self.imgThumnail.image = newImage
            }
            UIGraphicsEndImageContext()
        }
    }

    
    func setData() {
        self.titleLbl.text = self.titleStr
        
//        if ageRating == "999" {
//            self.ageLbl.text = "U"
//        } else if ageRating == "-1" {
//            self.ageLbl.text = "A"
//        } else if ageRating == "16" {
//            self.ageLbl.text = "U/A 16+"
//        } else if ageRating == "18" {
//            self.ageLbl.text = "U/A 18+"
//        } else {
//            self.ageLbl.text = " U/A"
//        }
        self.ageLbl.text = "  \(self.agegroup_player_title)  "

        self.ageLbl.layer.cornerRadius = 8
        self.ageLbl.layer.masksToBounds = true

        // Set the border width and color
        self.ageLbl.layer.borderWidth = 1
        self.ageLbl.layer.borderColor = UIColor.white.cgColor
        
        
        self.genreLbl.text = self.genreStr
    }

    
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		
		AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.landscape, andRotateTo: UIInterfaceOrientation.landscapeLeft)
		self.navigationController?.setNavigationBarHidden(true, animated: true)
       
	}
    override func viewDidAppear(_ animated: Bool) {
        self.scribingAndPositioning(show: false)
    }
	
	override func viewDidLayoutSubviews() {
		super.viewDidLayoutSubviews()
		if let layer = avPlayerLayer {
			layer.frame = self.view.bounds
		}
	}
	
    @IBAction func playerSeekBarUpdate(slider: UISlider) {
        
        print("playerSeekBarUpdate - ", slider.value)
        self.imgThumnail.isHidden = true
            var seekToPosition = CMTimeGetSeconds((self.player?.currentItem!.duration)!)
            seekToPosition = seekToPosition * Float64(slider.value)
            let cmTime = CMTimeMake(value: Int64(slider.value), timescale: 1)
            self.player?.seek(to: cmTime, toleranceBefore: CMTime.zero, toleranceAfter: .zero, completionHandler: { (isFinished:Bool) in

            })
            
    }
    
    
    @IBAction func volumeChanged(slider: UISlider) {
        
        print("volumeUpdate - ", slider.value)
//        restartOptionsTimer()
        self.player?.volume = slider.value
        if ( slider.value < 0.01 ) {
            self.player?.isMuted = false
        }
        else {
            self.player?.isMuted = true
        }
       // switchPlayerMute()
        if let p = player {
            
            if ( p.isMuted ) {
                p.isMuted = false
     
                speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
            }
            else {
                p.isMuted = true

                speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
            }
        }
    }
    
    func setTotalDuration() {
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.0, execute: {[weak self] in
            guard let self = self else {return}
            let totalDuration = self.player!.currentItem!.asset.duration.seconds
            if !totalDuration.isNaN {
                self.durationLbl.text = "\((Utils.getHoursMinutesSeconds(seconds: totalDuration)))"
                self.sliderSeekbar.maximumValue = Float(Int(totalDuration))
            }
            else {
                print("totalDuration = \(totalDuration)")
            }
            
            
            
//            self.volumeSlider.value = self.player!.volume
        })
    }
    
    func addNPaw(){
        let options = YBOptions()
        options.contentResource = "http://example.com"
        options.accountCode = "multitv"
        options.contentIsLive = NSNumber(value: false)
//        GlobalsDummy.ybPlugin = YBPlugin(options: options)
//        GlobalsDummy.ybPlugin?.adapter = YBAVPlayerAdapterSwiftTranformer.transform(from: YBAVPlayerAdapter(player: self.player!))
    }
    
    func addPlayer(player: AVPlayer, playerLayer: AVPlayerLayer) {
        self.player = player
//        self.addNPaw()
        avPlayerLayer = playerLayer
        avPlayerLayer.frame = self.view.bounds
        avPlayerLayer.videoGravity = .resizeAspect
        view.layer.insertSublayer(avPlayerLayer, at: 0)
        DispatchQueue.main.async {[weak self] in
            guard let self = self else {return}
            
            self.player?.play()
            lastVolume = Double(player.volume)
            if ( player.isMuted ) {
                speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
            }else {
                speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
            }
        }
        
        self.player?.addPeriodicTimeObserver(forInterval: CMTimeMake(value: 1, timescale: 1), queue: nil, using: {[weak self] cmTime in
            print("addPeriodicTimeObserver - \(cmTime)")
            self?.setTotalDuration()
            DispatchQueue.main.async {
                let currentDuration = cmTime.seconds
                self?.timerLbl.text = "\(Utils.getHoursMinutesSeconds(seconds: currentDuration))"
                UIView.animate(withDuration: 0.95, animations: {[weak self] in
                    self?.sliderSeekbar.value = Float(Int(currentDuration))
                })
            }
        })
        
        NotificationCenter.default.addObserver(self, selector: #selector(playerEndPlay), name: .AVPlayerItemDidPlayToEndTime, object: nil)
        
        do{
            try AVAudioSession.sharedInstance().setActive(true)
            //            try AVAudioSession.sharedInstance().setCategory(.ambient)
        }
        catch{
            print(error.localizedDescription)
        }
    }
	
	func playVideoWithFileName(_ fileName: String, ctntId: String, offline: Bool = false) {
		
		self.contentId = ctntId
		
		print("playVideoWithFileName - \(fileName)")
        
		if ( offline ){
			let videoURL = URL(fileURLWithPath: fileName)
			let playerItem = AVPlayerItem(url: videoURL)
			player?.replaceCurrentItem(with: playerItem)
			player?.play()
//            DispatchQueue.main.async {
//                let currentDuration = self.player?.currentItem!.asset.duration.seconds
//                self.timerLbl.text = "\(Utils.getHoursMinutesSeconds(seconds: currentDuration ?? 0))"
//            }
            self.setTotalDuration()
		}
		else if let videoURL = URL(string: fileName) {
			let playerItem = AVPlayerItem(url: videoURL)
			player?.replaceCurrentItem(with: playerItem)
			player?.play()
			showItems()
			switchSpeaker(button: self.speakerButton)
            self.setTotalDuration()
		}
		else {
			print("Invalid video url - \(fileName)")
		}
	}
	
	@objc func playerEndPlay() {
		print("Player ends playing video")
		let time2 = CMTimeMake(value: Int64(0), timescale: 1000)
		player?.seek(to: time2)
		playButton.setImage(UIImage(named: "ic_play_1"), for: .normal)
		self.leaveScreen()
	}
	
		@IBAction func tapGestureDetected(gesture: UITapGestureRecognizer) {
	
			print("tapGestureDetected event - \(gesture)")
	
			if ( optionsBg.isHidden ) {
				showItems()
			}
			else {
				hideItems()
			}
		}
	
	func showItems() {
		
		optionsBg.isHidden = false
		self.optionsBg.backgroundColor = UIColor.clear
		UIView.animate(withDuration: 0.3, delay: 0, options: UIView.AnimationOptions.transitionCrossDissolve) {
			
			self.optionsBg.backgroundColor = UIColor.black.withAlphaComponent(0.0)
		} completion: { yes in
			if ( yes ) {
			}
		}
        self.restartOptionsTimer()
        
	}
    func restartOptionsTimer() {
        
        if let timer = optionsTimer {
            if timer.isValid {
                timer.invalidate()
            }
            optionsTimer = nil
        }
        optionsTimer = Timer.scheduledTimer(timeInterval: 10, target: self, selector: #selector(hideItems), userInfo: nil, repeats: false)
    }
	
    @objc func hideItems() {
		
		UIView.animate(withDuration: 0.1, delay: 0, options: UIView.AnimationOptions.transitionCrossDissolve) {

			self.optionsBg?.backgroundColor = UIColor.black.withAlphaComponent(0.0)
		} completion: { yes in
			if ( yes ) {
				self.optionsBg?.isHidden = true
			}
		}
	}
	
	
	@IBAction func playPauseVideo(button : UIButton) {
		
		if ( player?.rate == 0) {
			playVideo()
		}
		else {
			pauseVideo()
		}
	}
	
	func playVideo() {
		player?.play()
		playButton.setImage(UIImage(named: "ic_pause"), for: .normal)
	}
	
	func pauseVideo() {
		
		player?.pause()
		playButton?.setImage(UIImage(named: "ic_play_1"), for: .normal)
		
//		self.sendPlayDurationUpdate()
	}
	
    func restartPlayer(){
        if let timer = optionsTimer {
            if timer.isValid {
                timer.invalidate()
            }
            optionsTimer = nil
        }
    }
	
	@IBAction func switchSpeaker(button : UIButton) {
        restartPlayer()
        self.setSpeaker()
	}
	
    func setSpeaker(){
        if let p = player {
            if ( p.isMuted ) {
                p.isMuted = false
//                self.volumeSlider.value = Float(lastVolume)
//                p.volume = Float(lastVolume)
                speakerButton.setImage(UIImage(named: "ic_speaker"), for: .normal)
            }
            else {
                p.isMuted = true
                speakerButton.setImage(UIImage(named: "ic_speaker_off"), for: .normal)
                lastVolume = Double(self.volumeSlider.value)
//                self.volumeSlider.value = 0.0
//                p.volume = 0.0
            }
        }
        
    }
    
    
    @IBAction func forwardVideo(button : UIButton) {
        
        restartPlayer()
        if let duration  = player?.currentItem?.duration  {
            
            if let player = player {
                
                let playerCurrentTime = CMTimeGetSeconds(player.currentTime())
                let newTime = playerCurrentTime + seekDuration

                if newTime < CMTimeGetSeconds(duration) {

                    let time2 = CMTimeMake(value: Int64(newTime * 1000), timescale: 1000)
                    player.seek(to: time2)
                    
//                    DispatchQueue.main.async {
//                        let contentInfo = ["New state" : "Player Forward"]
//                        Globals.convivaVideoAnalytic.reportPlaybackEvent("Forward", withAttributes: contentInfo as [AnyHashable : Any])
//                    }
                }
            }
        }
    }
    
    @IBAction func backwardVideo(button : UIButton) {
        
        restartPlayer()
        if let player = player {
            
            let playerCurrentTime = CMTimeGetSeconds(player.currentTime())
            let newTime = playerCurrentTime - seekDuration

            if newTime > 0 {

                let time2 = CMTimeMake(value: Int64(newTime * 1000), timescale: 1000)
                player.seek(to: time2)
                
//                DispatchQueue.main.async {
//                    
//                    let contentInfo = ["New state" : "Player Backward"]
//                    Globals.convivaVideoAnalytic.reportPlaybackEvent("Backward", withAttributes: contentInfo as [AnyHashable : Any])
//                }
            }
        }
    }
	
	@IBAction func leaveFullScreen(button : UIButton) {
		self.leaveScreen()
	}
	
	func leaveScreen() {
		
		pauseVideo()
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)
        leaveFullScreen?(player, avPlayerLayer)
		AppDelegate.AppUtility.lockOrientation(UIInterfaceOrientationMask.portrait, andRotateTo: UIInterfaceOrientation.portrait)
		self.dismiss(animated: true) {
			
			self.navigationController?.setNavigationBarHidden(false, animated: true)
		}
	}
    
 
}
