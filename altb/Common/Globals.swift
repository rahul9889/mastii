//
//  Globals.swift
//  altb
//
//  Created by Raju Panwar on 03/10/22.
//

import Foundation
import UIKit
import YouboraLib
import YouboraAVPlayerAdapter

enum LoggedInType: Int {
    case Email = 0
    case Phone = 1
    case Mobile = 2
    case Gmail = 3
    case Apple = 4
    case Facebook = 5
}

class GlobalsDummy{
    static var ybPlugin: YBPlugin?
}

class Globals {
    
    static var navigationFromDeepLink = false
    static var reelsFromDeeplink = false
    static var navigationFromDeepLinkUrl : String?
    static var navigationFromDeepLinkContentId = ""
    static var linkedPhoneNumber = ""
    
    static var subscriotionSharedSecrert = "73dc09be78b145c9bf76cecb6c6cfa16"
    
    static var LookUpuserId = 0
    static var CurrentPackageCount = 0
	static var userAuth = ""
	static var leftMenuSelectedIndex = IndexPath(row: 0, section: 0)
    static var loggedInUser : LoginUser? 
    //static var loggedInUserType : Int = 0
    static var isloggedIn : Bool = false
    static var isSubscribe : Bool = false
    static var activeSubscribe : ModelActivePackage?

    static var leftMeneCatVod = [ModelLeftMenuResultCatVod]()
	static var appConfig : ModelConfigurations?
    static var appInnerConfig : ModelInnerConfigurations?
    static var appConfigMessages : ModelErrorMessageConfigurations?
    static var appConfigPopups : ModelPopupConfigurations?
    static var loadTime: Int64?
    static var appStates = Array<ModelStates>()
    static var appCountries = Array<ModelCountries>()
    static var globalSettings = GlobalSetting()

    static var parentalLockPIN = ""
    static var preferredRegionalLanguage = ""
    static var isOnHDQualityVideoDownload = false
    static var isParentalLockEnabled = false
    static var isFromDownload = false
    static var isOnNotifications = false
    static var isAutoPlay = false {
        didSet {
            print("Hi")
        }
    }
    static var isDownloads = false
	
    static var isClearAll = false {
        didSet {
            print("Hi")
        }
    }

    static var cellAutoPlaying: CollectionCellHomeHorizontalRectPlayer?
//    {
//        willSet{
//
//            if newValue == nil{
//                print("abc abc abc")
//                if let player = cellAutoPlaying?.videoPlayer{
//                    player.stopPlayer()
//                }
//            }
//        }
//    }
	static var timerAutoPlaying: Timer?
	static var indexPathAutoPlaying: IndexPath?
    
    static let kDebugLoggingEnable = true
	static var locationModel: LocationModel?
    
    static var homeViewController : UIViewController?

    static var deviceAPNSToken:String?
    static var gaurav : String?
    static var selectedVideoQuality: (Int, String?, String)?
    static var selectedVideoSpeed: (Int, String?, String)?
    static var selectedAudio: (Int, String?, String)?
    
    static var noNetworkPopUpBool = false
}


var isPad = UIDevice.current.userInterfaceIdiom == .pad
var isPhone = UIDevice.current.userInterfaceIdiom == .phone
let itemsPerRow = isPad ? 5 : 3
