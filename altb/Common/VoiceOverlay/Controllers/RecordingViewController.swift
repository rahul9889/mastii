//
//  ListeningViewController.swift
//  VoiceUI
//
//  Created by Guy Daher on 25/06/2018.
//  Copyright © 2018 Algolia. All rights reserved.
//

import UIKit

@available(iOS 10.0, *)
class InputViewController: UIViewController {
  @IBOutlet weak var viewTextBg : UIView!
  @IBOutlet weak var viewInfoBg : UIView!
  @IBOutlet weak var infoButton : UIButton!

  @IBOutlet weak var recordingButton : RecordingButton!
  @IBOutlet weak var dotImageView : UIImageView!
  @IBOutlet weak var tryAgainLabel : UILabel!
  var speechController: Recordable?
  
  var speechTextHandler: SpeechTextHandler?
  var speechErrorHandler: SpeechErrorHandler?
  var speechResultScreenHandler: SpeechResultScreenHandler?
  weak var delegate: VoiceOverlayDelegate?
  
//  let titleLabel = UILabel()
//  let subtitleLabel = UILabel()
//  let subtitleBulletLabel = UILabel()
  let closeView = CloseView()
  //
  
  var isRecording: Bool = false
  var autoStopTimer: Timer = Timer()
  
  var speechText: String?
  var customData: Any?
  var speechError: Error?
  
  var constants: InputScreenConstants!
  var settings: VoiceUISettings!
  
  //var resultViewController: ResultViewController?
  
  var dismissHandler: ((Bool) -> ())? = nil
  var resultScreentimer: Timer?
  
  override func viewDidLoad() {
    super.viewDidLoad()

    view.backgroundColor = constants.backgroundColor
    
    let tap = UITapGestureRecognizer(target: self, action: #selector(closeButtonTapped(_:)))
      self.view.addGestureRecognizer(tap)
    
    //recordingButton.addTarget(self, action: #selector(recordingButtonTapped), for: .touchUpInside)

    if settings.autoStart {
      toggleRecording(recordingButton)
    }
      
      let c1 = UIColor(red: 0.0 / 255.0, green: 0.0 / 255.0, blue: 0.0/255.0, alpha: 0)
      let c2 = UIColor(red: 0.0 / 255.0, green: 0.0 / 255.0, blue: 0.0/255.0, alpha: 0.66)
      let c3 = UIColor(red: 0.0 / 255.0, green: 0.0 / 255.0, blue: 0.0/255.0, alpha: 1)
      let l1 = [NSNumber(0.0), NSNumber(0.1), NSNumber(0.4)]
      configureGradientLayer(view: self.view, colors: [c1.cgColor, c2.cgColor, c3.cgColor], locations: l1)
      
      viewTextBg.layer.cornerRadius = 24
      
      let lay = CAReplicatorLayer()
      lay.frame = CGRect(x: (self.dotImageView.frame.width - 15)/2, y: 8, width: 15, height: 7) //yPos == 12
             
      let circle = CALayer()
      circle.frame = CGRect(x: 0, y: 0, width: 7, height: 7)
      circle.cornerRadius = circle.frame.width / 2
      circle.backgroundColor = UIColor(red: 110/255.0, green: 110/255.0, blue: 110/255.0, alpha: 1).cgColor//lightGray.cgColor //UIColor.black.cgColor
      lay.addSublayer(circle)
      lay.instanceCount = 3
      lay.instanceTransform = CATransform3DMakeTranslation(10, 0, 0)
      let anim = CABasicAnimation(keyPath: #keyPath(CALayer.opacity))
      anim.fromValue = 1.0
      anim.toValue = 0.2
      anim.duration = 1
      anim.repeatCount = .infinity
      circle.add(anim, forKey: nil)
      lay.instanceDelay = anim.duration / Double(lay.instanceCount)
      
      dotImageView.layer.addSublayer(lay)
  }
          
  func configureGradientLayer(view : UIView, colors: Array<CGColor>, locations :Array<NSNumber> ){
      
      view.backgroundColor = .clear
          let gradient = CAGradientLayer()
      gradient.colors = colors
      gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
      gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
      gradient.locations = locations
      print("bounds - \(view.bounds)")
      gradient.frame = view.bounds
      print("frame - \(gradient.frame)")
      view.layer.insertSublayer(gradient, at: 0)
  }
 
    @IBAction func showInfoViewButtonPressed(_ button : UIButton) {
        
        viewTextBg.isHidden = true
        viewInfoBg.isHidden = false
        infoButton.isHidden = true
    }
    
    @IBAction func hideInfoViewButtonPressed(_ button : UIButton) {
        viewTextBg.isHidden = false
        viewInfoBg.isHidden = true
        infoButton.isHidden = false
    }
  
  // This is a fix for labels not always showing the current intrinsic multiline height
  public override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    self.view.layoutIfNeeded()
  }
  
  @objc func recordingButtonTapped() {
    if isRecording {
      speechController?.stopRecording()
    } else {
      toggleRecording(recordingButton)
    }
  }
  
  @objc func closeButtonTapped(_ sender: UITapGestureRecognizer) {
    self.delegate = nil
    self.speechTextHandler = nil
    self.speechErrorHandler = nil
    self.speechResultScreenHandler = nil
    speechController?.stopRecording()
    dismissMe(animated: true) {
      self.dismissHandler?(false)
    }
  }
  
  func toggleRecording(_ recordingButton: RecordingButton, dismiss: Bool = true) {
    isRecording = !isRecording
    recordingButton.animate(isRecording)
    recordingButton.setimage(isRecording)
    
    if isRecording {
      tryAgainLabel.text = ""
    } else {
      speechController?.stopRecording()
      self.delegate?.recording(text: self.speechText, final: true, error: self.speechError)
      
      if let speechText = self.speechText {
        self.speechTextHandler?(speechText, true, self.customData)
      } else {
        self.speechErrorHandler?(self.speechError)
      }
      if dismiss {
        if settings.showResultScreen {
          speechController = nil
        } else {
          dismissMe(animated: true) {
            self.dismissHandler?(false)
          }
        }
      }
      return
    }
    
    // TODO: Playing sound is crashing. probably because we re not stopping play, or interfering with speech controller, or setActive true/false in playSound
    //recordingButton.playSound(with: isRecording ? .startRecording : .endRecording)
    
    speechController?.startRecording(textHandler: {[weak self] (text, final, customData) in
      guard let strongSelf = self else { return }
      
      strongSelf.speechText = text
      strongSelf.customData = customData
      strongSelf.speechError = nil
      if final {
        strongSelf.autoStopTimer.invalidate()
        strongSelf.toggleRecording(recordingButton)
        return
      } else {
        if strongSelf.isRecording {
          strongSelf.delegate?.recording(text: text, final: final, error: nil)
          strongSelf.speechTextHandler?(text, final, customData)
        }
      }

      if strongSelf.settings.autoStop && !text.isEmpty {
        strongSelf.autoStopTimer.invalidate()
        strongSelf.autoStopTimer = Timer.scheduledTimer(withTimeInterval: strongSelf.settings.autoStopTimeout, repeats: false, block: { (_) in
          strongSelf.toggleRecording(recordingButton)
        })
      }
      
      }, errorHandler: { [weak self] error in
        guard let strongSelf = self else { return }
        
        strongSelf.speechText = nil
        strongSelf.customData = nil
        strongSelf.speechError = error
        strongSelf.delegate?.recording(text: nil, final: nil, error: error)
        strongSelf.speechErrorHandler?(error)
        strongSelf.handleVoiceError(error)
    })
  }

  func handleVoiceError(_ error: Error?) {
    tryAgainLabel.text = constants.errorHint
    toggleRecording(recordingButton, dismiss: false)
  }
}
