# Uncomment the next line to define a global platform for your project
# platform :ios, '9.0'

target 'altb' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for altb

  pod 'CryptoSwift', '~> 1.4.0'
  pod 'VKPinCodeView'
  pod 'GoogleSignIn'
#  pod 'FacebookLogin'
  pod 'WLM3U'
  pod "GCDWebServer"
  pod "mobile-ffmpeg-full"
  pod 'IQKeyboardManagerSwift'
  pod 'CountryPickerView'
  pod 'SwiftyGif', '~> 5.4'
  pod 'YouboraLib'
  pod 'YouboraAVPlayerAdapter'
  pod 'AppsFlyerFramework'
  pod "CenteredCollectionView"
  pod 'Google-Mobile-Ads-SDK'
  pod "Deviice"
  pod 'GoogleAds-IMA-iOS-SDK'
  pod 'Alamofire'
  pod 'AlamofireImage' #,# '~> 4.1'
  pod 'SVGKit'

  # Add the Firebase pod for Google Analytics
  pod 'FBSDKCoreKit'
  pod 'FBSDKLoginKit'
  
  pod 'FirebaseAnalytics'
  pod 'Firebase/Crashlytics'
  pod 'CarbonKit'
  pod 'Firebase/Messaging'
  pod 'Kingfisher'
#end

#
#target 'ServiceExtension' do
#  use_frameworks!
#
#  pod 'WebEngageBannerPush'
#end
#post_install do |installer|
#  installer.generated_projects.each do |project|
#    project.targets.each do |target|
#      target.build_configurations.each do |config|
#        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
#      end
#    end
#  end
#end
#
#end


post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['LD_RUNPATH_SEARCH_PATHS'] = ['$(FRAMEWORK_SEARCH_PATHS)']
      config.build_settings['ENABLE_BITCODE'] = 'NO'
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.1'
    end
  end
  installer.pods_project.build_configurations.each do |config|
    config.build_settings.delete('CODE_SIGNING_ALLOWED')
    config.build_settings.delete('CODE_SIGNING_REQUIRED')
  end
end
end
