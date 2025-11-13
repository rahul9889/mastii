//
//  ModelFormConfig.swift
//  altb
//
//  Created by Raju Panwar on 09/11/22.
//

import Foundation

class ModelFormConfig : Decodable, Encodable {
	var signin = SignInConfig()
	var signup = SignUpConfig()
	var about = AboutConfig()
	var contactus = ContactUsConfig()
}


class ModelInnerFormConfig : Decodable, Encodable {

    var about = InnerAboutConfig()
    var investor_relations = Array<InnerInvestorRelationsConfig>()
    var faq = Array<FAQConfig?>()
}

class set_viewing_restrictions : Decodable, Encodable {

    var logo = SignInLogo()
    var heading : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_verify_parental : Decodable, Encodable {

    var logo = SignInLogo()
    var heading : SettingPageItem?
    var pin_field : isAllowContent?
    var reset_btn : SettingPageItem?
    var auto_alert : Int?
}

class set_subtitle : Decodable, Encodable {

    var logo = SignInLogo()
    var heading : SettingPageItem?
    var languages = Array<languageDetail?>()
}

class set_subscription_recancel_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
}

class set_subscription_cancel_succcess_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
}

class set_subscription_cancel_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
    var no_btn : SettingPageItem?
    var yes_btn : SettingPageItem?

}

class set_server_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon : SignInLogo?
    var description : SettingPageItem?
    var no_btn : SettingPageItem?
    var yes_btn : SettingPageItem?
    var retry_btn : SettingPageItem?
}

class set_redeem_success_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var success_icon = SignInLogo()
    var description : SettingPageItem?
}

class set_profile_submit_alert_2 : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
}

class set_profile_submit_alert_1 : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var verify_btn : SettingPageItem?
}

class set_profileMobileVerify : Decodable, Encodable {

    var logo = SignInLogo()
    var exprire_msg : isAllowContent?
    var description : SettingPageItem?
    var resent_text : SettingPageItem?
    var resent_btn : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_profileEmailVerify : Decodable, Encodable {

    var logo = SignInLogo()
    var heading : SettingPageItem?
    var exprire_msg : isAllowContent?
    var description : SettingPageItem?
    var resent_text : SettingPageItem?
    var resent_btn : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_proceed_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var success_icon = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var yes_btn : SettingPageItem?
}

class set_payment_failed : Decodable, Encodable {

    var logo = SignInLogo()
    var heading = SignInLogo()
    var description : SettingPageItem?
    var retry_btn : SettingPageItem?
}

class set_parental_success : Decodable, Encodable {

    var logo = SignInLogo()
    var heading = SignInLogo()
    var success_msg : SuccessPageItem?
    var submit_btn : SettingPageItem?
}

class set_parentalOtpVerify : Decodable, Encodable {

    var logo = SignInLogo()
    var heading = SignInLogo()
    var timer = isAllowContent()
    var description : SettingPageItem?
    var resend_btn : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_parentalEmailVerify : Decodable, Encodable {

    var logo = SignInLogo()
    var heading = SignInLogo()
    var description : SettingPageItem?
    var email_field : SettingPageItem?
    var field_icon = SignInLogo()
    var forgot_password : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_mobileLink : Decodable, Encodable {

    var logo = SignInLogo()
    var heading = SignInLogo()
    var input_field : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_match_password : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
}

class set_logout : Decodable, Encodable {

    var logo = SignInLogo()
    var description : SettingPageItem?
    var yes_btn : SettingPageItem?
    var no_btn : SettingPageItem?
}

class set_login : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_error = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var continue_btn : SettingPageItem?
}

class languageDetail : Decodable, Encodable {
    
    var is_allow: Int?
    var name: String?
    var status: Int?
    var page_title: String?
    var selected: Bool?
}


class set_language : Decodable, Encodable {

    var logo = SignInLogo()
    var popup_allow = 0
    var description : SettingPageItem?
    var languages : [String]?
}

class set_header_scroll_logo : Decodable, Encodable {

    var is_allow : Int?
    var ios_logo : String?
    var logo : String?
    
}

class set_header_logo : Decodable, Encodable {

    var is_allow : Int?
    var android : String?
    var logo : String?
}

class set_geoLocation : Decodable, Encodable {

    var logo = SignInLogo()
    var description : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_forgot_password : Decodable, Encodable {

    var logo = SignInLogo()
    var heading = SignInLogo()
    var description : description?
    var submit_btn : SettingPageItem?
}

class description: Decodable, Encodable{
    var is_allow: Int?
    var placeholder: String?
}

class set_failed : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_error = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var continue_btn : SettingPageItem?

}

class set_exit_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var description : SettingPageItem?
    var no_btn : SettingPageItem?
    var yes_btn : SettingPageItem?
}

class set_email_verify_success : Decodable, Encodable {

    var logo = SignInLogo()
    var success_icon = SignInLogo()
    var description : SettingPageItem?
}

class set_email_verify_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_error = SignInLogo()
    var description : SettingPageItem?
}

class set_emailVerifySuccess : Decodable, Encodable {

    var logo = SignInLogo()
    var heading : SettingPageItem?
    var description : SettingPageItem?
    var success_icon : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_emailLink : Decodable, Encodable {

    var logo = SignInLogo()
    var heading : SettingPageItem?
    var input_field : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_duplicate_phone_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var ok_btn : SettingPageItem?
}

class set_download_subscribe_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var subscribe_btn : SettingPageItem?
}

class set_deviceRestriction : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var cleardevice_btn : SettingPageItem?
}

class set_delete_notification : Decodable, Encodable {

    var logo = SignInLogo()
    var heading : SettingPageItem?
    var description : SettingPageItem?
    var no_btn : SettingPageItem?
    var yes_btn : SettingPageItem?
}

class set_delete_account_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var continue_btn : SettingPageItem?
}

class set_create_password : Decodable, Encodable {

    var logo = SignInLogo()
    var new_password : SettingPageItem?
    var confirm_password : Confirm?
    var heading : SettingPageItem?
    var description : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class Confirm: Decodable, Encodable{
    var is_allow: Int?
    var placeholder: String?
    var text: String?
}

class set_create_parental : Decodable, Encodable {

    var logo = SignInLogo()
    var heading : SettingPageItem?
    var description : SettingPageItem?
    var enter_key : SettingPageItem?
    var confirm_key : SettingPageItem?
    var set_restrictions : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_countryRestriction : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
}

class set_contact_success : Decodable, Encodable {

    var logo = SignInLogo()
    var success_icon = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var continue_btn : SettingPageItem?
}

class set_clearWatchlist : Decodable, Encodable {

    var logo = SignInLogo()
    var description : SettingPageItem?
    var yes_btn : SettingPageItem?
    var no_btn : SettingPageItem?
}

class set_clearContinueWatching : Decodable, Encodable {

    var logo = SignInLogo()
    var description : SettingPageItem?
    var yes_btn : SettingPageItem?
    var no_btn : SettingPageItem?
}

class set_appsetting_subscribe_alert : Decodable, Encodable {

    var logo = SignInLogo()
    var warning_icon = SignInLogo()
    var description : SettingPageItem?
    var cancel_btn : SettingPageItem?
    var subscribe_btn : SettingPageItem?
}

class set_ageConstent : Decodable, Encodable {

    var logo = SignInLogo()
    var heading : SettingPageItem?
    var description : SettingPageItem?
    var register_btn : SettingPageItem?
    var age_btn : SettingPageItem?
    var title : String = ""

}

class set_activation : Decodable, Encodable {

    var logo = SignInLogo()
    var description : SettingPageItem?
    var submit_btn : SettingPageItem?
}

class set_account_deletion_success : Decodable, Encodable {
    var logo = SignInLogo()
    var success_icon = SignInLogo()
    var description : SettingPageItem?
}

class ModelPopupList : Decodable, Encodable {
    var viewing_restrictions = set_viewing_restrictions()
    var verify_parental = set_verify_parental()
    var subtitle = set_subtitle()
    var subscription_recancel_alert = set_subscription_recancel_alert()
    var subscription_cancel_succcess_alert = set_subscription_cancel_succcess_alert()
    var subscription_cancel_alert = set_subscription_cancel_alert()
    var server_alert = set_server_alert()
    var redeem_success_alert = set_redeem_success_alert()
    var profile_submit_alert_2 = set_profile_submit_alert_2()
    var profile_submit_alert_1 = set_profile_submit_alert_1()
    var profileMobileVerify = set_profileMobileVerify()
    var profileEmailVerify = set_profileEmailVerify()
    var proceed_alert = set_proceed_alert()
    var payment_failed = set_payment_failed()
    var parental_success = set_parental_success()
    var parentalOtpVerify = set_parentalOtpVerify()
    var parentalEmailVerify = set_parentalEmailVerify()
    var mobileLink = set_mobileLink()
    var match_password = set_match_password()
    var logout = set_logout()
    var login = set_login()
    var language = set_language()
    var header_scroll_logo = set_header_scroll_logo()
    var header_logo = set_header_logo()
    var geoLocation = set_geoLocation()
    var forgot_password = set_forgot_password()
    var failed = set_failed()
    var exit_alert = set_exit_alert()
  //  var email_verify_success = set_email_verify_success()
    var email_verify_alert = set_email_verify_alert()
    var emailVerifySuccess = set_emailVerifySuccess()
    var emailLink = set_emailLink()
    var duplicate_phone_alert = set_duplicate_phone_alert()
    var download_subscribe_alert = set_download_subscribe_alert()
    var deviceRestriction = set_deviceRestriction()
    var delete_notification = set_delete_notification()
    var delete_account_alert = set_delete_account_alert()
    var create_password = set_create_password()
    var create_parental = set_create_parental()
    var countryRestriction = set_countryRestriction()
    var contact_success = set_contact_success()
    var clearWatchlist = set_clearWatchlist()
    var clearContinueWatching = set_clearContinueWatching()
    var appsetting_subscribe_alert = set_appsetting_subscribe_alert()
    var ageConstent = set_ageConstent()
    var activation = set_activation()
    var account_deletion_success = set_account_deletion_success()
    var create_password_success = setcreate_password_success()
}

class ModelMessages : Decodable, Encodable {
    
    var avodFlowSignupText: String = ""
    var avodFlowAgeConsentErrorMsg: String = ""
    var multipleOtpRequestError: String = ""
    var genericError: String = ""
    var invalidCredentials: String = ""
    var userExists: String = ""
    var requireLoginError: String = ""
    var sessionExpiry: String = ""
    var geoBlockError: String = ""
    var contentDoNotExistError: String = ""
    var contentNotAccessibleInYourCountry: String = ""
    var transactionFailed: String = ""
    var accountNotFoundError: String = ""
    var accountNotFoundErrorTV : String = ""
    var networkError : String = ""
    var networkErrorForRegisteredUser: String = ""
    var mobileDataError: String = ""
    var passwordMatchError: String = ""
    var downloadError: String = ""
    var downloadErrorNotSupported: String = ""
    var downloadDRMNotSupported: String = ""
    var deleteConfirmation: String = ""
    var logoutDeleteConfirmation: String = ""
    var webLogoutConfirmation: String = ""
    var underAgeError: String = ""
    var freeContentSubscribeMsg: String = ""
    var freeContentSubscribeMsgTv: String = ""
    var subscribeNowMessage: String = ""
    var subscribeNowMessageTV: String = ""
    var invalidVoucherCode: String = ""
    var memoryFullError: String = ""
    var seriesRentLabel: String = ""
    var bingeSubscribeLabel: String = ""
    var fortumoSIMError: String = ""
    var fortumoPermissionsError: String = ""
    var signInToRentMessage: String = ""
    var rentMessage: String = ""
    var rentMessageTV: String = ""
    var bingeSubscribeMessage: String = ""
    var playerRentMessage: String = ""
    var playerBingeMessage: String = ""
    var playerSignInToRentLabel: String = ""
    var playerSignInLabel: String = ""
    var playerSignInAndSubscribeLabel: String = ""
    var playerSubscribeLabel: String = ""
    var playerRentSubscribeLabel: String = ""
    var clearAllConfirmation: String = ""
    var clearSelectedConfirmation: String = ""
    var tvodExpired: String = ""
    var tvodExpiresTomorrowMsg: String = ""
    var tvodExpiryMsg: String = ""
    var subscriptionExpired: String = ""
    var subscriptionExpiryMsg: String = ""
    var subscriptionExpiresTodayMsg: String = ""
    var subscriptionExpiresTomorrowMsg: String = ""
    var passwordLengthError: String = ""
    var forgotPasswordMessage: String = ""
    var payTMPhoneNumberPrompt: String = ""
    var accountActivatedSuccessfully: String = ""
    var emailTokenInvalid: String = ""
    var emailTokenExpired: String = ""
    var emailSentSuccessfully: String = ""
    var emailVerifiedSuccessfully: String = ""
    var passwordResetSuccessfully: String = ""
    var accountAlreadyActivated: String = ""
    var accountActivationRequired: String = ""
    var profileUpdatedSuccessfully: String = ""
    var productRentMessage: String = ""
    var tabDetailPageTitle: String = ""
    var deviceRemovedError: String = ""
    var deviceRegistrationError: String = ""
    var forcedUpgradeError: String = ""
    var appExitMessage: String = ""
    var signInToSubscribeMessage: String = ""
    var updateIETitle: String = ""
    var updateIEDescription: String = ""
    var noSubscriptionMessage: String = ""
    var downloadAppMessage: String = ""
    var altDescription: String = ""
    var signUpPageLabel: String = ""
    var noFavouritesMessage: String = ""
    var noRecentlyWatchedMessage: String = ""
    var noResultsFoundMessage: String = ""
    var noDownladsMessage: String = ""
    var noReviewsMessage: String = ""
    var kidsModeFreeUser: String = ""
    var kidsModeAnonymousUser: String = ""
    var kidsModeExitMessage: String = ""
    var Key: String = ""
    var tabMovieTitle: String = ""
    var tabSeriesTitle: String = ""
    var tabEpisodeTitle: String = ""
    var forgotPasswordEnterNewPassword: String = ""
    var forgotPasswordCheckEmailMessage: String = ""
    var forgotPasswordEmailNotFound: String = ""
    var settingsVerifyEmailMessage: String = ""
    var downloadGoToDownloadsNotificationTitle: String = ""
    var downloadGoToDownloadsNotificationMessage: String = ""
    var notificationsNoNewNotifications: String = ""
    var settingsPurchasesNoSubscription: String = ""
    var subscriptionSuccessBrowseThroughMessage: String = ""
    var rentSuccessBrowseThroughMessage: String = ""
    var deviceLimitReachedMessage: String = ""
    var signupIUnderstandTermsAndConditions: String = ""
    var kidsFirstPinMessage: String = ""
    var kidsConfirmPinMessage: String = ""
    var kidsResetPinMessage: String = ""
    var kidsModeIncorrectPin: String = ""
    var messageSignupFirstNameError: String = ""
    var messageSignupLastNameError: String = ""
    var messageSignupDOBError: String = ""
    var messageSignupEmailError: String = ""
    var messageSignUpPasswordError: String = ""
    var messageSignUpConfirmPasswordError: String = ""
    var messageSignupAcceptTermsError: String = ""
    var messageSignUpValidEmailError: String = ""
    var favoriteAddError: String = ""
    var favoriteDeleteError: String = ""
    var recentlyWatchedDeleteError: String = ""
    var downloadsDeleteError: String = ""
    var chromeCastConnectionError: String = ""
    var signinEmailNotFound: String = ""
    var buttonSubmit: String = ""
    var buttonSignInMultiple: String = ""
    var buttonSignUpMultiple: String = ""
    var buttonForgotPasswordBackToHome: String = ""
    var buttonConfirmTV: String = ""
    var downloadDRMErrorUnknown: String = ""
    var buttonDetailPagePreview: String = ""
    var buttonDetailPageTrailer: String = ""
    var buttonPlayerComingUpNext: String = ""
    var messagePlayerCastinOn: String = ""
    var messageDownloadingNotification: String = ""
    var messageDownloadCompleteNotification: String = ""
    var messageDownloadPausedNotification: String = ""
    var buttonCancelMultiple: String = ""
    var buttonCancelUnderlined: String = ""
    var buttonRetryMultiple: String = ""
    var buttonClearDevices: String = ""
    var messageSignInErrorEmailPasswordRequired: String = ""
    var buttonSignInFacebook: String = ""
    var buttonOKMultiple: String = ""
    var buttonSignInSubmit: String = ""
    var buttonRentNowMultiple: String = ""
    var buttonRentLater: String = ""
    var messageSignInDontHaveAccount: String = ""
    var messageSearchHint: String = ""
    var buttonPlayerSignInToWatch: String = ""
    var buttonSkipNowMultiple: String = ""
    var buttonSubscribeNowMultiple: String = ""
    var buttonWatchNowMultiple: String = ""
    var buttonSubscripitonBuyNow: String = ""
    var messageSettingLogOutSuccessful: String = ""
    var messageShare: String = ""
    var buttonBingeNow: String = ""
    var buttonBingeLater: String = ""
    var messageSubscriptionPickAPlan: String = ""
    var messageSubscriptionGotAVoucher: String = ""
    var messageSubscriptionVoucherNotEnteredError: String = ""
    var messageSubscriptionHowWouldYouLikeToPay: String = ""
    var messageChooseVoucherOrPayment: String = ""
    var messagePaymentForAMonthlySubscription: String = ""
    var messagePaymentSearchBanks: String = ""
    var messagePaymentSaveCard: String = ""
    var messagePaymentSuccessHeading: String = ""
    var messageTransactionFailed: String = ""
    var buttonContactSupport: String = ""
    var buttonPaymentPurchase: String = ""
    var buttonGoBack: String = ""
    var buttonSettingsRenewUpgrade: String = ""
    var buttonSettingsPlaceOrder: String = ""
    var buttonSettingsCancelOrder: String = ""
    var buttonPaymentSuccessStartWatching: String = ""
    var buttonSettingsRateApp: String = ""
    var buttonSettingsShareApp: String = ""
    var buttonSettingsUpdate: String = ""
    var buttonSettingsTermsConditions: String = ""
    var buttonSettingsPrivacyPolicy: String = ""
    var buttonSettingsViewAllOrders: String = ""
    var buttonDeleteMultiple: String = ""
    var buttonClearAllMultiple: String = ""
    var buttonClearSelectedMultiple: String = ""
    var buttonYesMultiple: String = ""
    var buttonNoMultiple: String = ""
    var buttonFAQSendUsAQuestion: String = ""
    var messageFAQWriteAQuestion: String = ""
    var messageFAQSuccess: String = ""
    var messageFAQNoEmailClient: String = ""
    var messageFAQChooseEmailClient: String = ""
    var messageChromeCastPlayOnDevice: String = ""
    var buttonTourStartTheTour: String = ""
    var buttonTourLaunchNow: String = ""
    var buttonTourLaunch: String = ""
    var buttonSettingsRenewNow: String = ""
    var messageWebviewError: String = ""
    var messageShareAppUrlMissingError: String = ""
    var messageShareAppFailedError: String = ""
    
    var messageRateAppError: String = ""
    var messageSignInFBLoginCancelled: String = ""
    var buttonDoneMultiple: String = ""
    var buttonNotificationDeleteAll: String = ""
    var buttonNotificationDeleteLater: String = ""
    var buttonMenuSwitchtoKids: String = ""
    var buttonMenuSwitchtoKidsMenu: String = ""
    var buttonMenuWelcomeKidsMenu: String = ""
    var buttonKidsSignInRegister: String = ""
    var buttonSetNewPassword: String = ""
    var buttonPurchaseUseNewCard: String = ""
    var buttonLogout: String = ""
    var buttonConfirmMultiple: String = ""
    var messagePinNotMatch: String = ""
    var messagePinMinLengthError: String = ""
    var buttonForgotPassword: String = ""
    var messageSignUpPasswordExceedLimitError: String = ""
    var messageSignUpPasswordWeakError: String = ""
    var messageSignUpMustBe18PlusToSignin: String = ""
    var buttonUpdateMultiple: String = ""
    var buttonResetPin: String = ""
    var buttonResetMultiple: String = ""
    var messagePostSignUpWelcomeTitle: String = ""
    var messagePostSignUpWelcomeMessage: String = ""
    var messagePostSignUpWelcomeDescription: String = ""
    var buttonProceedMultiple: String = ""
    var buttonClearMultiple: String = ""
    var buttonGotoDownloads: String = ""
    var messageEnterAllFields: String = ""
    var buttonSignInRent: String = ""
    var buttonSigninRent: String = ""
    var messageDownloadTicketCallFailed: String = ""
    var messageInvalidMonth: String = ""
    var messageSubscriptionStartWatching: String = ""
    var messageSubscriptionEnterPaymentDetails: String = ""
    var messageInvalidDateFormat: String = ""
    var buttonViewAllMultiple: String = ""
    var titleSignUpModal: String = ""
    var titleBuyBingeModal: String = ""
    var titleSubscribeModal: String = ""
    var titleNotificationClearModal: String = ""
    var formSubmitSuccess: String = ""
    var buttonFavoriteAddItem: String = ""
    var buttonFavoriteRemoveItem: String = ""
    var buttonShareItem: String = ""
    var messageProductNotAvailable: String = ""
    var buttonShowMoreMultiple: String = ""
    var buttonMoreMultiple: String = ""
    var buttonVerifyMultiple: String = ""
    var messageVerified: String = ""
    var messageNeedHelp: String = ""
    var kDomainAccessError: String = ""
    var buttonDetailPageMovie: String = ""
    var buttonDetailPageVideo: String = ""
    var buttonDetailPageEpisode: String = ""
    var buttonExitApp: String = ""
    var buttonAddToFavoritesTv: String = ""
    var buttonRemoveFromFavoritesTv: String = ""
    var buttonWatchTv: String = ""
    var buttonTrailerTv: String = ""
    var exitKidsModeHintTv: String = ""
    var messageSearchHintTv: String = ""
    var kidsModeExitMessageTv: String = ""
    var buttonSettingsTvProfile: String = ""
    var buttonSettingsTvKids: String = ""
    var buttonSettingsTvHelp: String = ""
    var buttonSettingsTvAbout: String = ""
    var buttonSettingsTvSignOut: String = ""
    var buttonSettingsTvSignIn: String = ""
    var messageLoginTvHintEmail: String = ""
    var messageLoginTvHintPassword: String = ""
    var buttonLoginTvSignIn: String = ""
    var messagePaymentNoBanksFound: String = ""
    var messageTvodRentAt: String = ""
    var messageTvodRentOptionTablet: String = ""
    var messageTvodRentOptionMobile: String = ""
    var messagePaymentSystemsDown: String = ""
    var emailNotSendByFB: String = ""
    var fbPermissionDecline: String = ""
    var kidsModeCreateMessageTv: String = ""
    var helpScreenMessage: String = ""
    var suportInnerHtml: String = ""
    var leagelInnerHtml: String = ""
    var deviceNoDRMSupportMessage: String = ""
    var messageCashCardBanks: String = ""
    var buttonSettingsTvSubtitle: String = ""
    var messageSignUpCountryCodeError: String = ""
    var messageSignUpStateUpdateError: String = ""
    var messageSignUpStateError: String = ""
    var signupIAmAbove18Message: String = ""
    var messageStateUpdateTitle: String = ""
    var messageSignUpMobileNumberValidationError: String = ""
    var permissionDeniedAppExitMessage: String = ""
    var usedVoucherCode: String = ""
    var voucherCurrentlyApplied: String = ""
    var voucherCodeApplied: String = ""
    var discountCouponApplied: String = ""
    var messageFAQSelectQueryType: String = ""
    var messageFAQSelectScreenshot: String = ""
    var errorFileManagerNotFound: String = ""
    var errorCannotAttachFolder: String = ""
    var errorUnknownAttachmentFileFormat: String = ""
    var errorIndividualFileSizeOver: String = ""
    var errorTotalAttachmentSizeOver: String = ""
    var messagePlayerConnectingTo: String = ""
    var drmPermissionPromptMessage: String = ""
    var drmPermissionErrorMessage: String = ""
    var deviceDRMErrorMessage: String = ""
    var errorGoogleDriveFileAttachment: String = ""
    var errorRegionalLanguageUpdate: String = ""
    var unknownErrorItunesPayment: String = ""
    var unknownErrorItunesPaymentButtonText: String = ""
    var btsTabTitle: String = ""
    var languageOptions: String = ""
    var parentalPasscodeEnteredIncorrect: String = ""
    var clearContinousWatchingHistory: String = ""
    var smartTvSuccessPageMessageText: String = ""
    var smartTvSuccessPageButtonText: String = ""
    var buttonPinValidate: String = ""
    var logoutFireTvConformationMessage: String = ""
    var pinScreenMessage: String = ""
    var labelClearHistory: String = ""
    var buttonClearHistory: String = ""
    var parentalPasscodeChanged: String = ""
    var buttonRestorePurchases: String = ""
    var unsubscribeButtonTextPG: String = ""
    var unsubscribePG: String = ""
    var unsubscribePGSuccess: String = ""
    var messagePaymentProcessingHeading: String = ""
    var buttonPaymentProcessingStartWatching: String = ""
    var buttonPaymentProcessingCheckPaymentStatus: String = ""
    var contentUnPublishedError: String = ""
    var contentUnPublishedButtonText: String = ""
    var messagePaymentProcessingBody: String = ""
    var messageCountryCodeError: String = ""
    var messageMobileValidationError: String = ""
    var messageEmailMobileEmptyError: String = ""
    var messageEmailValidationError: String = ""
    var messageOtpResendLimitReached: String = ""
    var buttonLookupProceed: String = ""
    var messageAgeRangeNotSelectedError: String = ""
    var buttonMobileSignUpContinue: String = ""
    var buttonMobileSignUpProceed: String = ""
    var messageSignUpConsent: String = ""
    var messageOTPValidationError: String = ""
    var messageOTPResend: String = ""
    var messageSignInWithSocialAccount: String = ""
    var messageUserLookUpFailed: String = ""
    var buttonForgotPasswordProceed: String = ""
    var messageSearchedCountryCodeNotFoundError: String = ""
    var messageIncorrectOtp: String = ""
    var buttonSwitchPack: String = ""
    var buttonSwitchMultiplePack: String = ""
    var buttonRemoveCoupon: String = ""
    var switchPackMessage: String = ""
    var switchMultiplePackMessage: String = ""
    var messageActiveSubscription: String = ""
    var messageSubscribed: String = ""
    var messagePaymentFailedHeading: String = ""
    var messagePaymentSuccess: String = ""
    var messageSuccess: String = ""
    var messageFail: String = ""
    var messageEmailVerificationLinkSent: String = ""
    var messageMergeAccountConfirmation: String = ""
    var messageMergeAnotherAccountConfirmation: String = ""
    var messageMergeAnotherAccountError: String = ""
    var messageLinkSentHeader: String = ""
    var buttonResendLink: String = ""
    var messageMobileVerficationHeader: String = ""
    var messageEmailVerficationHeader: String = ""
    var messageLinkEmailHint: String = ""
    var messageLinkMobileHint: String = ""
    var buttonVerify: String = ""
    var messageAccountEmailMergeError: String = ""
    var messageAccountEmailLinkError: String = ""
    var messageAccountMobileMergeError: String = ""
    var messageAccountMobileLinkError: String = ""
    var emailLinkEnterNewPassword: String = ""
    var buttonSetPassword: String = ""
    var passwordSetSuccessfully: String = ""
    var buttonBackToSignIn: String = ""
    var messageDelinkConfirmation: String = ""
    var messageNoPaymentOption: String = ""
    var messageLpMobileValidationError: String = ""
    var messagePaymentGatewayLinkAccount: String = ""
    var messagePaymentGatewayDelinkAccount: String = ""
    var messageDelinkSuccess: String = ""
    var messageDelinkError: String = ""
    var messagelinkSuccess: String = ""
    var messageLazyPayPopUpHeader: String = ""
    var buttonMultipleProceed: String = ""
    var messageEnterEmailHint: String = ""
    var messageEnterMobileHint: String = ""
    var termsConditionLazyPayOT: String = ""
    var termsConditionLazyPayAR: String = ""
    var buttonMultiplePay: String = ""
    var messagePayOtherPaymentMode: String = ""
    var emailNotSendByGoogle: String = ""
    var messageGoogleSessionExpired: String = ""
    var messageOffersSigninHeader: String = ""
    var messageOffersListHeader: String = ""
    var messageOffersNoListHeader: String = ""
    var messageOffersNoListSubHeader: String = ""
    var messageOffersErrorListHeader: String = ""
    var messageOffersEmailSent: String = ""
    var messageOffersEmailLimitReached: String = ""
    var messageOffersDownloadApp: String = ""
    var messageOffersCopyAndRedirect: String = ""
    var messageOffersCopyText: String = ""
    var messageOffersTNCText: String = ""
    var messageOffersShareEmailText: String = ""
    var messageOffersReadMoreText: String = ""
    var buttonOffersSendEmail: String = ""
    var messageAutoRenewal: String = ""
    var messageCancelRenewal: String = ""
    var meesagePopupBlock: String = ""
    var meesagePopupBlockMobile: String = ""
    var cancelledPaymentMessageText1: String = ""
    var cancelledPaymentMessageText2: String = ""
    var cancelledPaymentMessageText3: String = ""
    var cancelledSubscriptionPopup: String = ""
    var subscriptionExists: String = ""
    var subOntimeToAutorenewDeductWarning: String = ""
    var subOntimeToAutorenewDeductMsg: String = ""
    var subOntimeToAutorenewDeductPostMsg: String = ""
    var subOntimeToAutorenewSuccessMsg: String = ""
    var subOntimeToAutorenewButtonText: String = ""
    var attachmentExceededMsg: String = ""
    var ageConsentPopupTitle: String = ""
    var ageConsentPopupDescription: String = ""
    var ageConsentPopupDone: String = ""
    var ageConsentPopupCancel: String = ""
    var blockMobileRegistration: String = ""
    var deleteAccountTitle: String = ""
    var deleteAccountDescription: String = ""
    var deleteAccountSubmitButton: String = ""
    var deleteAccountResetButton: String = ""
    var deleteAccountSuccessMessage: String = ""
    var deleteAccountAlreadyRequestedMessage: String = ""
    var deleteAccountEmailIdEmpty: String = ""
    var deleteAccountAPIFailed: String = ""
    var deleteAccountReason: String = ""
    var deleteAccountMinimunLengthError: String = ""
    var deleteAccountEmailIdVerify: String = ""
    var deleteAccountEmailIdLink: String = ""
    var deleteAccountEmailIdVerifyReason: String = ""
    var deleteAccountEmailIdLinkReason: String = ""
    var autoRenewalUPInotSupport: String = ""
    var maxFilesizeAllowed: String = ""
    var downloadInAPPStore: String = ""
    var downloadInPlayStore: String = ""
    var contactUsDisclaimer: String = ""

    
}

class setcreate_password_success : Decodable, Encodable {
    var logo = passwordsSuccessLogo()
    var heading = PasswordsSuccessItem()
    var success_icon = Success_iconItem()
    var description = DescriptionItem()
    var submit_btn = Submit_btnItem()
}

class passwordsSuccessLogo: Decodable, Encodable {
    var is_allow : Int?
    var ios : String?
    var tv : String?
}

class PasswordsSuccessItem : Encodable, Decodable {
    var is_allow : Int?
    var text : String?
}

class Success_iconItem : Encodable, Decodable {
    var is_allow : Int?
    var android : String?
    var ios : String?
    var tv : String?
    var web : String?
}

class DescriptionItem: Encodable, Decodable{
    var is_allow : Int?
    var text : String?
}

class Submit_btnItem : Encodable, Decodable {
    var is_allow : Int?
    var text : String?
}
