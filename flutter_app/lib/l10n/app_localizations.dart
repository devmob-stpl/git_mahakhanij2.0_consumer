import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr')
  ];

  /// The name of the application
  ///
  /// In en, this message translates to:
  /// **'Mahakhanij'**
  String get appName;

  /// Label for language selection
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Label for settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Label for Home screen
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Label for Profile screen
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Welcome message
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @digitpDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Issued DigiTPs'**
  String get digitpDeliveries;

  /// No description provided for @receivedMaterial.
  ///
  /// In en, this message translates to:
  /// **'Received DigiTPs'**
  String get receivedMaterial;

  /// No description provided for @inTransitVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles\nIn Transit'**
  String get inTransitVehicles;

  /// No description provided for @coreServices.
  ///
  /// In en, this message translates to:
  /// **'CORE SERVICES'**
  String get coreServices;

  /// No description provided for @digitpPasses.
  ///
  /// In en, this message translates to:
  /// **'DigiTP\nPasses'**
  String get digitpPasses;

  /// No description provided for @receiveMaterialAction.
  ///
  /// In en, this message translates to:
  /// **'Receive\nMaterial'**
  String get receiveMaterialAction;

  /// No description provided for @trackVehicle.
  ///
  /// In en, this message translates to:
  /// **'Track\nVehicle'**
  String get trackVehicle;

  /// No description provided for @recentDeliveriesHeader.
  ///
  /// In en, this message translates to:
  /// **'DIGITP & MINERAL DELIVERIES'**
  String get recentDeliveriesHeader;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noRecentDeliveries.
  ///
  /// In en, this message translates to:
  /// **'No recent DigiTP deliveries found.'**
  String get noRecentDeliveries;

  /// No description provided for @receiveMaterial.
  ///
  /// In en, this message translates to:
  /// **'Receive Material'**
  String get receiveMaterial;

  /// No description provided for @receiveMaterialError.
  ///
  /// In en, this message translates to:
  /// **'Receive Material Error'**
  String get receiveMaterialError;

  /// No description provided for @scanDigiTp.
  ///
  /// In en, this message translates to:
  /// **'Scan DigiTP QR / Barcode'**
  String get scanDigiTp;

  /// No description provided for @pointCameraDescription.
  ///
  /// In en, this message translates to:
  /// **'Point camera at the driver\'s QR code or barcode to extract permit details and confirm mineral receipt.'**
  String get pointCameraDescription;

  /// No description provided for @openCameraScanner.
  ///
  /// In en, this message translates to:
  /// **'Open Camera Scanner'**
  String get openCameraScanner;

  /// No description provided for @enterInvoiceManually.
  ///
  /// In en, this message translates to:
  /// **'Enter Invoice Number Manually'**
  String get enterInvoiceManually;

  /// No description provided for @processingScan.
  ///
  /// In en, this message translates to:
  /// **'Processing Scan & Fetching Details...'**
  String get processingScan;

  /// No description provided for @decodingPermit.
  ///
  /// In en, this message translates to:
  /// **'Decoding permit payload and verifying with Mahakhanij Server'**
  String get decodingPermit;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @eTransitPassDetails.
  ///
  /// In en, this message translates to:
  /// **'DIGITP PASS DETAILS'**
  String get eTransitPassDetails;

  /// No description provided for @invoiceHash.
  ///
  /// In en, this message translates to:
  /// **'Invoice #'**
  String get invoiceHash;

  /// No description provided for @vehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Number'**
  String get vehicleNumber;

  /// No description provided for @ownerName.
  ///
  /// In en, this message translates to:
  /// **'Plot Owner Name'**
  String get ownerName;

  /// No description provided for @ownerMobile.
  ///
  /// In en, this message translates to:
  /// **'Plot Owner Mobile'**
  String get ownerMobile;

  /// No description provided for @driverDetails.
  ///
  /// In en, this message translates to:
  /// **'Driver Details'**
  String get driverDetails;

  /// No description provided for @materialAndQuantity.
  ///
  /// In en, this message translates to:
  /// **'Material & Quantity'**
  String get materialAndQuantity;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'Distance (Km)'**
  String get distanceKm;

  /// No description provided for @validityFrom.
  ///
  /// In en, this message translates to:
  /// **'Validity From'**
  String get validityFrom;

  /// No description provided for @validityUpto.
  ///
  /// In en, this message translates to:
  /// **'Validity Upto'**
  String get validityUpto;

  /// No description provided for @confirmingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Confirming Receipt...'**
  String get confirmingReceipt;

  /// No description provided for @confirmAndReceiveMaterial.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Receive Material'**
  String get confirmAndReceiveMaterial;

  /// No description provided for @track.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get track;

  /// No description provided for @fetchingLiveGpsLocation.
  ///
  /// In en, this message translates to:
  /// **'Fetching live Vehicle location for {vehicleNo}...'**
  String fetchingLiveGpsLocation(String vehicleNo);

  /// No description provided for @connectingToMahakhanij.
  ///
  /// In en, this message translates to:
  /// **'Connecting to Mahakhanij Vehicle Tracking Service'**
  String get connectingToMahakhanij;

  /// No description provided for @trackingDataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Tracking Data Unavailable'**
  String get trackingDataUnavailable;

  /// No description provided for @retryFetching.
  ///
  /// In en, this message translates to:
  /// **'Retry Fetching'**
  String get retryFetching;

  /// No description provided for @tryDemoVehicle.
  ///
  /// In en, this message translates to:
  /// **'Try Demo Vehicle'**
  String get tryDemoVehicle;

  /// No description provided for @noLocationDataFor.
  ///
  /// In en, this message translates to:
  /// **'No Location Data for {vehicleNo}'**
  String noLocationDataFor(String vehicleNo);

  /// No description provided for @refreshLocation.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshLocation;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @inTransit.
  ///
  /// In en, this message translates to:
  /// **'In Transit'**
  String get inTransit;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get delivered;

  /// No description provided for @enquiries.
  ///
  /// In en, this message translates to:
  /// **'Enquiries'**
  String get enquiries;

  /// No description provided for @noActiveDeliveries.
  ///
  /// In en, this message translates to:
  /// **'No Active DigiTP In Transit'**
  String get noActiveDeliveries;

  /// No description provided for @noDeliveriesInTransitDesc.
  ///
  /// In en, this message translates to:
  /// **'There are currently no DigiTP in transit.'**
  String get noDeliveriesInTransitDesc;

  /// No description provided for @noDeliveredItems.
  ///
  /// In en, this message translates to:
  /// **'No Received DigiTP'**
  String get noDeliveredItems;

  /// No description provided for @noDeliveriesReceivedDesc.
  ///
  /// In en, this message translates to:
  /// **'You have not received any DigiTP yet.'**
  String get noDeliveriesReceivedDesc;

  /// No description provided for @noNotReceivedPasses.
  ///
  /// In en, this message translates to:
  /// **'No Not Received DigiTP'**
  String get noNotReceivedPasses;

  /// No description provided for @noNotReceivedPassesDesc.
  ///
  /// In en, this message translates to:
  /// **'There are currently no not received DigiTP.'**
  String get noNotReceivedPassesDesc;

  /// No description provided for @noActiveEnquiries.
  ///
  /// In en, this message translates to:
  /// **'No Active Enquiries'**
  String get noActiveEnquiries;

  /// No description provided for @noActiveEnquiriesDesc.
  ///
  /// In en, this message translates to:
  /// **'There are currently no active enquiries.'**
  String get noActiveEnquiriesDesc;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @validity.
  ///
  /// In en, this message translates to:
  /// **'Validity'**
  String get validity;

  /// No description provided for @viewDigiTp.
  ///
  /// In en, this message translates to:
  /// **'View DigiTP'**
  String get viewDigiTp;

  /// No description provided for @cancelEnquiry.
  ///
  /// In en, this message translates to:
  /// **'Cancel Enquiry'**
  String get cancelEnquiry;

  /// No description provided for @cancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling...'**
  String get cancelling;

  /// No description provided for @activityTab.
  ///
  /// In en, this message translates to:
  /// **'DigiTP'**
  String get activityTab;

  /// No description provided for @mineral.
  ///
  /// In en, this message translates to:
  /// **'Mineral'**
  String get mineral;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @driver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driver;

  /// No description provided for @quarrySeller.
  ///
  /// In en, this message translates to:
  /// **'Quarry'**
  String get quarrySeller;

  /// No description provided for @digiTpNo.
  ///
  /// In en, this message translates to:
  /// **'DigiTP No'**
  String get digiTpNo;

  /// No description provided for @vehicleDriverName.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Driver Name'**
  String get vehicleDriverName;

  /// No description provided for @driverMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Driver Mobile Number'**
  String get driverMobileNumber;

  /// No description provided for @ownerMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Plot Owner Mobile Number'**
  String get ownerMobileNumber;

  /// No description provided for @plotProjectName.
  ///
  /// In en, this message translates to:
  /// **'Plot Name'**
  String get plotProjectName;

  /// No description provided for @invoiceStatus.
  ///
  /// In en, this message translates to:
  /// **'Invoice Status'**
  String get invoiceStatus;

  /// No description provided for @createdDateAndTimeOfDigiTp.
  ///
  /// In en, this message translates to:
  /// **'Created date and time of DigiTP'**
  String get createdDateAndTimeOfDigiTp;

  /// No description provided for @digiTpValidityDateAndTime.
  ///
  /// In en, this message translates to:
  /// **'DigiTP validity date and time'**
  String get digiTpValidityDateAndTime;

  /// No description provided for @receivedDate.
  ///
  /// In en, this message translates to:
  /// **'Received Date'**
  String get receivedDate;

  /// No description provided for @receiveDate.
  ///
  /// In en, this message translates to:
  /// **'Receive Date'**
  String get receiveDate;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile No.'**
  String get profileMobile;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profileAddress;

  /// No description provided for @profileDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get profileDistrict;

  /// No description provided for @profileTaluka.
  ///
  /// In en, this message translates to:
  /// **'Taluka'**
  String get profileTaluka;

  /// No description provided for @profileCityVillage.
  ///
  /// In en, this message translates to:
  /// **'City / Village'**
  String get profileCityVillage;

  /// No description provided for @profilePincode.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get profilePincode;

  /// No description provided for @saveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveBtn;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @kycVerification.
  ///
  /// In en, this message translates to:
  /// **'KYC Verification'**
  String get kycVerification;

  /// No description provided for @aadhaarKyc.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar KYC'**
  String get aadhaarKyc;

  /// No description provided for @verifyAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Verify Aadhaar'**
  String get verifyAadhaar;

  /// No description provided for @uploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload Document'**
  String get uploadDocument;

  /// No description provided for @viewDocument.
  ///
  /// In en, this message translates to:
  /// **'View Document'**
  String get viewDocument;

  /// No description provided for @aadhaarVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get aadhaarVerified;

  /// No description provided for @aadhaarPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get aadhaarPending;

  /// No description provided for @rural.
  ///
  /// In en, this message translates to:
  /// **'Rural'**
  String get rural;

  /// No description provided for @urban.
  ///
  /// In en, this message translates to:
  /// **'Urban'**
  String get urban;

  /// No description provided for @residentialDetails.
  ///
  /// In en, this message translates to:
  /// **'Residential Details'**
  String get residentialDetails;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get personalDetails;

  /// No description provided for @liveVehicleTracking.
  ///
  /// In en, this message translates to:
  /// **'Track Vehicle'**
  String get liveVehicleTracking;

  /// No description provided for @liveGps.
  ///
  /// In en, this message translates to:
  /// **'Live Vehicle'**
  String get liveGps;

  /// No description provided for @currentGpsLocation.
  ///
  /// In en, this message translates to:
  /// **'CURRENT VEHICLE LOCATION'**
  String get currentGpsLocation;

  /// No description provided for @trackingLiveGps.
  ///
  /// In en, this message translates to:
  /// **'Tracking Live Vehicle'**
  String get trackingLiveGps;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @tripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip Details'**
  String get tripDetails;

  /// No description provided for @tripId.
  ///
  /// In en, this message translates to:
  /// **'Trip ID'**
  String get tripId;

  /// No description provided for @originQuarryPlot.
  ///
  /// In en, this message translates to:
  /// **'Origin / Quarry Plot'**
  String get originQuarryPlot;

  /// No description provided for @destinationSite.
  ///
  /// In en, this message translates to:
  /// **'Destination Site'**
  String get destinationSite;

  /// No description provided for @totalDistance.
  ///
  /// In en, this message translates to:
  /// **'Total Distance'**
  String get totalDistance;

  /// No description provided for @validFrom.
  ///
  /// In en, this message translates to:
  /// **'Valid From'**
  String get validFrom;

  /// No description provided for @validUpto.
  ///
  /// In en, this message translates to:
  /// **'Valid Upto'**
  String get validUpto;

  /// No description provided for @noActiveDigiTpTripDetails.
  ///
  /// In en, this message translates to:
  /// **'No active DigiTP trip details associated with this vehicle at the moment.'**
  String get noActiveDigiTpTripDetails;

  /// No description provided for @mobileNumberUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Mobile number unavailable'**
  String get mobileNumberUnavailable;

  /// No description provided for @enterVehicleNo.
  ///
  /// In en, this message translates to:
  /// **'Enter Vehicle No'**
  String get enterVehicleNo;

  /// No description provided for @enterDigiTpNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter DigiTP Number'**
  String get enterDigiTpNumber;

  /// No description provided for @enterDigiTpNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 491 or 0436610'**
  String get enterDigiTpNumberHint;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @fetchDetails.
  ///
  /// In en, this message translates to:
  /// **'Fetch Details'**
  String get fetchDetails;

  /// No description provided for @scanAnotherCode.
  ///
  /// In en, this message translates to:
  /// **'Scan Another Code'**
  String get scanAnotherCode;

  /// No description provided for @viewAllReceivedDeliveries.
  ///
  /// In en, this message translates to:
  /// **'View All Received DigiTP'**
  String get viewAllReceivedDeliveries;

  /// No description provided for @materialReceivedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Mineral Received Successfully!'**
  String get materialReceivedSuccess;

  /// No description provided for @govtOfMaharashtra.
  ///
  /// In en, this message translates to:
  /// **'Government of Maharashtra'**
  String get govtOfMaharashtra;

  /// No description provided for @revenueDepartment.
  ///
  /// In en, this message translates to:
  /// **'Revenue Department'**
  String get revenueDepartment;

  /// No description provided for @minorMineralTransportSystem.
  ///
  /// In en, this message translates to:
  /// **'Minor Mineral Transport System'**
  String get minorMineralTransportSystem;

  /// No description provided for @revenueDeptMsg.
  ///
  /// In en, this message translates to:
  /// **'Revenue Department, Government of Maharashtra'**
  String get revenueDeptMsg;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Mineral, from source to site'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find a mineral place, raise an enquiry, track the vehicle, verify what arrives, and manage what you use.'**
  String get welcomeSubtitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @loginHeading.
  ///
  /// In en, this message translates to:
  /// **'LOGIN'**
  String get loginHeading;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumberHint;

  /// No description provided for @waitSeconds.
  ///
  /// In en, this message translates to:
  /// **'Please wait {seconds} Seconds'**
  String waitSeconds(String seconds);

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @invalidMobileError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Indian mobile number.'**
  String get invalidMobileError;

  /// No description provided for @invalidOtpError.
  ///
  /// In en, this message translates to:
  /// **'Please enter complete 5-digit OTP.'**
  String get invalidOtpError;

  /// No description provided for @getOtpBtn.
  ///
  /// In en, this message translates to:
  /// **'Get OTP'**
  String get getOtpBtn;

  /// No description provided for @loginBtn.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginBtn;

  /// No description provided for @newMemberMsg.
  ///
  /// In en, this message translates to:
  /// **'New Consumer? '**
  String get newMemberMsg;

  /// No description provided for @signUpLink.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpLink;

  /// No description provided for @chooseAccountType.
  ///
  /// In en, this message translates to:
  /// **'Choose Consumer Type'**
  String get chooseAccountType;

  /// No description provided for @howWillYouUse.
  ///
  /// In en, this message translates to:
  /// **'How will you use Mahakhanij?'**
  String get howWillYouUse;

  /// No description provided for @chooseAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'This decides what the app shows you. It cannot be changed later.'**
  String get chooseAccountDesc;

  /// No description provided for @individual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get individual;

  /// No description provided for @individualDesc.
  ///
  /// In en, this message translates to:
  /// **'For an individual buying mineral for personal use.'**
  String get individualDesc;

  /// No description provided for @organization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organization;

  /// No description provided for @organizationDesc.
  ///
  /// In en, this message translates to:
  /// **'For a builder, contractor, government body or any other organization working across projects and packages.'**
  String get organizationDesc;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @basicAndAddressDetails.
  ///
  /// In en, this message translates to:
  /// **'Basic & Address details'**
  String get basicAndAddressDetails;

  /// No description provided for @enterPersonalContact.
  ///
  /// In en, this message translates to:
  /// **'Enter your personal contact details.'**
  String get enterPersonalContact;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @tenDigitNumber.
  ///
  /// In en, this message translates to:
  /// **'10-digit number'**
  String get tenDigitNumber;

  /// No description provided for @weWillSendVerification.
  ///
  /// In en, this message translates to:
  /// **'We will send a 5-digit verification code to this number.'**
  String get weWillSendVerification;

  /// No description provided for @orgNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization name'**
  String get orgNameLabel;

  /// No description provided for @orgTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization type'**
  String get orgTypeLabel;

  /// No description provided for @gstinLabel.
  ///
  /// In en, this message translates to:
  /// **'GSTIN'**
  String get gstinLabel;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @continueToKyc.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get continueToKyc;

  /// No description provided for @completeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get completeRegistration;

  /// No description provided for @skipAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Skip Aadhaar Verification & Complete Signup'**
  String get skipAadhaar;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @personaIndividualDesc.
  ///
  /// In en, this message translates to:
  /// **'Personal & Home Construction'**
  String get personaIndividualDesc;

  /// No description provided for @personaOrganizationDesc.
  ///
  /// In en, this message translates to:
  /// **'Infrastructure & Commercial Projects'**
  String get personaOrganizationDesc;

  /// No description provided for @whereDeliverMineral.
  ///
  /// In en, this message translates to:
  /// **'WHERE SHOULD MINERAL BE DELIVERED?'**
  String get whereDeliverMineral;

  /// No description provided for @areaClassificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Area Classification'**
  String get areaClassificationLabel;

  /// No description provided for @urbanCity.
  ///
  /// In en, this message translates to:
  /// **'Urban (City)'**
  String get urbanCity;

  /// No description provided for @ruralVillage.
  ///
  /// In en, this message translates to:
  /// **'Rural (Village)'**
  String get ruralVillage;

  /// No description provided for @districtLabel.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get districtLabel;

  /// No description provided for @selectDistrictHint.
  ///
  /// In en, this message translates to:
  /// **'Select District'**
  String get selectDistrictHint;

  /// No description provided for @loadingDistricts.
  ///
  /// In en, this message translates to:
  /// **'Loading Districts...'**
  String get loadingDistricts;

  /// No description provided for @talukaLabel.
  ///
  /// In en, this message translates to:
  /// **'Taluka'**
  String get talukaLabel;

  /// No description provided for @talukaHint.
  ///
  /// In en, this message translates to:
  /// **'Select Taluka'**
  String get talukaHint;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @cityCorporationLabel.
  ///
  /// In en, this message translates to:
  /// **'City / Corporation'**
  String get cityCorporationLabel;

  /// No description provided for @villageRuralLabel.
  ///
  /// In en, this message translates to:
  /// **'Village / Rural Area'**
  String get villageRuralLabel;

  /// No description provided for @cityCorporationHint.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get cityCorporationHint;

  /// No description provided for @villageRuralHint.
  ///
  /// In en, this message translates to:
  /// **'Select Village'**
  String get villageRuralHint;

  /// No description provided for @searchStateHint.
  ///
  /// In en, this message translates to:
  /// **'Search State...'**
  String get searchStateHint;

  /// No description provided for @searchDistrictHint.
  ///
  /// In en, this message translates to:
  /// **'Search District...'**
  String get searchDistrictHint;

  /// No description provided for @searchTalukaHint.
  ///
  /// In en, this message translates to:
  /// **'Search Taluka...'**
  String get searchTalukaHint;

  /// No description provided for @searchCityHint.
  ///
  /// In en, this message translates to:
  /// **'Search City...'**
  String get searchCityHint;

  /// No description provided for @searchVillageHint.
  ///
  /// In en, this message translates to:
  /// **'Search Village...'**
  String get searchVillageHint;

  /// No description provided for @noMatchesFound.
  ///
  /// In en, this message translates to:
  /// **'No matches found for'**
  String get noMatchesFound;

  /// No description provided for @tryDifferentKeywords.
  ///
  /// In en, this message translates to:
  /// **'Try searching with different keywords'**
  String get tryDifferentKeywords;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address (House / Flat / Street / Area)'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'Plot / House No., Building, Area / Road'**
  String get addressHint;

  /// No description provided for @pincodeLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get pincodeLabel;

  /// No description provided for @pincodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit PIN code'**
  String get pincodeHint;

  /// No description provided for @profileScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Consumer Profile & KYC'**
  String get profileScreenTitle;

  /// No description provided for @settingsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsScreenTitle;

  /// No description provided for @cameraBtn.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraBtn;

  /// No description provided for @galleryBtn.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryBtn;

  /// No description provided for @fileDocumentBtn.
  ///
  /// In en, this message translates to:
  /// **'File Document'**
  String get fileDocumentBtn;

  /// No description provided for @aadhaarEkycInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar e-KYC Information'**
  String get aadhaarEkycInfoTitle;

  /// No description provided for @aadhaarNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Number'**
  String get aadhaarNumberLabel;

  /// No description provided for @aadhaarVerificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Verification'**
  String get aadhaarVerificationLabel;

  /// No description provided for @aadhaarDocumentUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Document URL'**
  String get aadhaarDocumentUrlLabel;

  /// No description provided for @closeBtn.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeBtn;

  /// No description provided for @verifyAadhaarBtn.
  ///
  /// In en, this message translates to:
  /// **'Verify Aadhaar'**
  String get verifyAadhaarBtn;

  /// No description provided for @aadhaarIdentityVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Identity Verification'**
  String get aadhaarIdentityVerificationTitle;

  /// No description provided for @aadhaarIdentityVerificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Verify your Aadhaar OTP and upload document photo'**
  String get aadhaarIdentityVerificationDesc;

  /// No description provided for @method1LiveOtp.
  ///
  /// In en, this message translates to:
  /// **'Step 1: OTP Verification'**
  String get method1LiveOtp;

  /// No description provided for @twelveDigitAadhaarNumber.
  ///
  /// In en, this message translates to:
  /// **'12-Digit Aadhaar Number *'**
  String get twelveDigitAadhaarNumber;

  /// No description provided for @enterTwelveDigitAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Enter 12 digit Aadhaar'**
  String get enterTwelveDigitAadhaar;

  /// No description provided for @sendOtpBtn.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtpBtn;

  /// No description provided for @sixDigitAadhaarOtp.
  ///
  /// In en, this message translates to:
  /// **'6-Digit Aadhaar OTP *'**
  String get sixDigitAadhaarOtp;

  /// No description provided for @enterSixDigitOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter 6 digit OTP'**
  String get enterSixDigitOtp;

  /// No description provided for @verifyOtpBtn.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtpBtn;

  /// No description provided for @method2UploadAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Upload Aadhaar Card Document (PDF / Image)'**
  String get method2UploadAadhaar;

  /// No description provided for @uploadAadhaarDesc.
  ///
  /// In en, this message translates to:
  /// **'Select document file to upload via Mahakhanij document server'**
  String get uploadAadhaarDesc;

  /// No description provided for @chooseAadhaarPdfOrImage.
  ///
  /// In en, this message translates to:
  /// **'Choose Aadhaar PDF or Image'**
  String get chooseAadhaarPdfOrImage;

  /// No description provided for @uploadingToMahakhanijServer.
  ///
  /// In en, this message translates to:
  /// **'Uploading to Mahakhanij server...'**
  String get uploadingToMahakhanijServer;

  /// No description provided for @replaceBtn.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceBtn;

  /// No description provided for @uploadBtn.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadBtn;

  /// No description provided for @retryBtn.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryBtn;

  /// No description provided for @aadhaarVerificationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Verification Completed!'**
  String get aadhaarVerificationCompleted;

  /// No description provided for @aadhaarVerificationSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar credentials verified successfully with Government of Maharashtra.'**
  String get aadhaarVerificationSuccessDesc;

  /// No description provided for @doneBtn.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneBtn;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 Days'**
  String get last30Days;

  /// No description provided for @quarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get quarterly;

  /// No description provided for @fy2425.
  ///
  /// In en, this message translates to:
  /// **'FY 24-25'**
  String get fy2425;

  /// No description provided for @filterByQuarry.
  ///
  /// In en, this message translates to:
  /// **'FILTER BY QUARRY (PARTY)'**
  String get filterByQuarry;

  /// No description provided for @allQuarries.
  ///
  /// In en, this message translates to:
  /// **'All Quarries'**
  String get allQuarries;

  /// No description provided for @errorLoadingPlots.
  ///
  /// In en, this message translates to:
  /// **'Error loading plots'**
  String get errorLoadingPlots;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// No description provided for @totalReceived.
  ///
  /// In en, this message translates to:
  /// **'Total Received'**
  String get totalReceived;

  /// No description provided for @digitpsReceived.
  ///
  /// In en, this message translates to:
  /// **'DigiTPs Received'**
  String get digitpsReceived;

  /// No description provided for @passes.
  ///
  /// In en, this message translates to:
  /// **'Passes'**
  String get passes;

  /// No description provided for @mineralProcurementBreakdown.
  ///
  /// In en, this message translates to:
  /// **'MINERAL PROCUREMENT BREAKDOWN'**
  String get mineralProcurementBreakdown;

  /// No description provided for @byVolume.
  ///
  /// In en, this message translates to:
  /// **'By volume'**
  String get byVolume;

  /// No description provided for @noMaterialsFound.
  ///
  /// In en, this message translates to:
  /// **'No materials found'**
  String get noMaterialsFound;

  /// No description provided for @errorLoadingReport.
  ///
  /// In en, this message translates to:
  /// **'Error loading report: '**
  String get errorLoadingReport;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @digiTpList.
  ///
  /// In en, this message translates to:
  /// **'DIGITP LIST'**
  String get digiTpList;

  /// No description provided for @noDigiTpInvoicesFound.
  ///
  /// In en, this message translates to:
  /// **'No DigiTP passes found for the selected period.'**
  String get noDigiTpInvoicesFound;

  /// No description provided for @notReceived.
  ///
  /// In en, this message translates to:
  /// **'Not Received'**
  String get notReceived;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noDeliveriesFound.
  ///
  /// In en, this message translates to:
  /// **'No DigiTP Passes Found'**
  String get noDeliveriesFound;

  /// No description provided for @noDeliveriesFoundDesc.
  ///
  /// In en, this message translates to:
  /// **'You do not have any DigiTP passes.'**
  String get noDeliveriesFoundDesc;

  /// No description provided for @fetchingConsumerDigiTpRecords.
  ///
  /// In en, this message translates to:
  /// **'Fetching Consumer DigiTP records...'**
  String get fetchingConsumerDigiTpRecords;

  /// No description provided for @failedToLoadDigiTpList.
  ///
  /// In en, this message translates to:
  /// **'Failed to load DigiTP list'**
  String get failedToLoadDigiTpList;

  /// No description provided for @orgKycVerification.
  ///
  /// In en, this message translates to:
  /// **'Organization KYC Verification'**
  String get orgKycVerification;

  /// No description provided for @optionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalLabel;

  /// No description provided for @verifyIdentityOrSkip.
  ///
  /// In en, this message translates to:
  /// **'Verify identity via Aadhaar OTP or skip to complete your registration.'**
  String get verifyIdentityOrSkip;

  /// No description provided for @aadhaarCardOtpVerification.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Card OTP Verification'**
  String get aadhaarCardOtpVerification;

  /// No description provided for @enterTwelveDigitAadhaarToReceiveOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter 12-digit Aadhaar to receive OTP'**
  String get enterTwelveDigitAadhaarToReceiveOtp;

  /// No description provided for @aadhaarCardNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar card number'**
  String get aadhaarCardNumberLabel;

  /// No description provided for @twelveDigitAadhaarHint.
  ///
  /// In en, this message translates to:
  /// **'12-digit Aadhaar number'**
  String get twelveDigitAadhaarHint;

  /// No description provided for @enterSixDigitAadhaarOtpLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit Aadhaar OTP'**
  String get enterSixDigitAadhaarOtpLabel;

  /// No description provided for @sixDigitOtpHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit OTP'**
  String get sixDigitOtpHint;

  /// No description provided for @aadhaarIdentityVerified.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Identity Verified'**
  String get aadhaarIdentityVerified;

  /// No description provided for @aadhaarVerifiedNationalId.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verified national identity card'**
  String get aadhaarVerifiedNationalId;

  /// No description provided for @uploadAadhaarCardOptional.
  ///
  /// In en, this message translates to:
  /// **'Upload Aadhaar Card (Optional)'**
  String get uploadAadhaarCardOptional;

  /// No description provided for @frontOrCombinedAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Front or combined copy of Aadhaar card (PDF / Image)'**
  String get frontOrCombinedAadhaar;

  /// No description provided for @aadhaarNonMandatoryNotice.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification is non-mandatory. You can skip this step at any time and complete registration.'**
  String get aadhaarNonMandatoryNotice;

  /// No description provided for @resendBtn.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendBtn;

  /// No description provided for @digitpsNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Not Received DigiTPs'**
  String get digitpsNotReceived;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter Full Name'**
  String get enterFullName;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (Optional)'**
  String get emailOptional;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter E-mail'**
  String get enterEmail;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateLabel;

  /// No description provided for @loadingStates.
  ///
  /// In en, this message translates to:
  /// **'Loading States...'**
  String get loadingStates;

  /// No description provided for @selectStateHint.
  ///
  /// In en, this message translates to:
  /// **'Select State'**
  String get selectStateHint;

  /// No description provided for @consumerLabel.
  ///
  /// In en, this message translates to:
  /// **'Consumer'**
  String get consumerLabel;

  /// No description provided for @organizationLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organizationLabel;

  /// No description provided for @actionRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Action Required'**
  String get actionRequiredLabel;

  /// No description provided for @aadhaarAuthenticationLabel.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Authentication'**
  String get aadhaarAuthenticationLabel;

  /// No description provided for @approvedLabel.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approvedLabel;

  /// No description provided for @invalidOtpServer.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP entered. Please try again.'**
  String get invalidOtpServer;

  /// No description provided for @maharashtraState.
  ///
  /// In en, this message translates to:
  /// **'Maharashtra'**
  String get maharashtraState;

  /// No description provided for @viewBtn.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewBtn;

  /// No description provided for @logoutBtn.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutBtn;

  /// No description provided for @logoutErrorMsg.
  ///
  /// In en, this message translates to:
  /// **'Network/API error during logout:'**
  String get logoutErrorMsg;

  /// No description provided for @logoutFailedMsg.
  ///
  /// In en, this message translates to:
  /// **'Logout failed. Please try again.'**
  String get logoutFailedMsg;

  /// No description provided for @preferencesHeader.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get preferencesHeader;

  /// No description provided for @changeLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguageLabel;

  /// No description provided for @storagePhotosPermissionReq.
  ///
  /// In en, this message translates to:
  /// **'Storage/Photos permission is required to select from gallery.'**
  String get storagePhotosPermissionReq;

  /// No description provided for @cameraPermissionReq.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to take pictures.'**
  String get cameraPermissionReq;

  /// No description provided for @storagePermissionReq.
  ///
  /// In en, this message translates to:
  /// **'Storage permission is required to pick documents.'**
  String get storagePermissionReq;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration successful! Please sign in with your mobile number.'**
  String get registrationSuccess;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Please try again.'**
  String get registrationFailed;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full Name is required.'**
  String get fullNameRequired;

  /// No description provided for @validMobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Indian mobile number.'**
  String get validMobileRequired;

  /// No description provided for @orgNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Organization Name is required.'**
  String get orgNameRequired;

  /// No description provided for @gstinRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your organization GSTIN.'**
  String get gstinRequired;

  /// No description provided for @addressRequired.
  ///
  /// In en, this message translates to:
  /// **'Address is required.'**
  String get addressRequired;

  /// No description provided for @validEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validEmailRequired;

  /// No description provided for @districtRequired.
  ///
  /// In en, this message translates to:
  /// **'District is required.'**
  String get districtRequired;

  /// No description provided for @talukaRequired.
  ///
  /// In en, this message translates to:
  /// **'Taluka is required.'**
  String get talukaRequired;

  /// No description provided for @cityCorpRequired.
  ///
  /// In en, this message translates to:
  /// **'City/Corporation is required.'**
  String get cityCorpRequired;

  /// No description provided for @villageRequired.
  ///
  /// In en, this message translates to:
  /// **'Village is required.'**
  String get villageRequired;

  /// No description provided for @aadhaarVerificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please verify your Aadhaar number to proceed.'**
  String get aadhaarVerificationRequired;

  /// No description provided for @surveyNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Survey number is required.'**
  String get surveyNumberRequired;

  /// No description provided for @validGstRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 15-character GSTIN.'**
  String get validGstRequired;

  /// No description provided for @changeLanguageLaterHint.
  ///
  /// In en, this message translates to:
  /// **'You can always change this later in settings.'**
  String get changeLanguageLaterHint;

  /// No description provided for @changeBtn.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeBtn;

  /// No description provided for @aadhaarDetailsSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification details saved successfully'**
  String get aadhaarDetailsSavedSuccessfully;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternetConnection;

  /// No description provided for @unableToLogin.
  ///
  /// In en, this message translates to:
  /// **'Unable to login. Please check internet connection.'**
  String get unableToLogin;

  /// No description provided for @loginFailedMsg.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get loginFailedMsg;

  /// No description provided for @pleaseEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get pleaseEnterFullName;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get pleaseEnterValidEmail;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save profile. Please try again.'**
  String get profileSaveError;

  /// No description provided for @aadhaarSendOtpError.
  ///
  /// In en, this message translates to:
  /// **'Failed to send Aadhaar OTP. Please try again.'**
  String get aadhaarSendOtpError;

  /// No description provided for @msgRegSuccessSignIn.
  ///
  /// In en, this message translates to:
  /// **'Registration successful! Please sign in with your mobile number.'**
  String get msgRegSuccessSignIn;

  /// No description provided for @errEnterMandatoryFields.
  ///
  /// In en, this message translates to:
  /// **'Please enter all mandatory fields.'**
  String get errEnterMandatoryFields;

  /// No description provided for @msgRegSuccessLogin.
  ///
  /// In en, this message translates to:
  /// **'Registration successful! Please login with your mobile number.'**
  String get msgRegSuccessLogin;

  /// No description provided for @errEnterSiteName.
  ///
  /// In en, this message translates to:
  /// **'Please enter site name (e.g. My Residence Construction)'**
  String get errEnterSiteName;

  /// No description provided for @errEnterDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter delivery address'**
  String get errEnterDeliveryAddress;

  /// No description provided for @msgEnquirySubmitted.
  ///
  /// In en, this message translates to:
  /// **'Enquiry submitted to quarry operator!'**
  String get msgEnquirySubmitted;

  /// No description provided for @msgDownloadingFile.
  ///
  /// In en, this message translates to:
  /// **'Downloading '**
  String get msgDownloadingFile;

  /// No description provided for @msgDownloadingAppFee.
  ///
  /// In en, this message translates to:
  /// **'Downloading Application Fee Demand Note...'**
  String get msgDownloadingAppFee;

  /// No description provided for @msgDownloadingGrasReceipt.
  ///
  /// In en, this message translates to:
  /// **'Downloading GRAS Fee Receipt...'**
  String get msgDownloadingGrasReceipt;

  /// No description provided for @msgDownloadingRoyaltyNote.
  ///
  /// In en, this message translates to:
  /// **'Downloading Royalty Demand Note...'**
  String get msgDownloadingRoyaltyNote;

  /// No description provided for @msgDownloadingPermitOrder.
  ///
  /// In en, this message translates to:
  /// **'Downloading Official Excavation Permit Order...'**
  String get msgDownloadingPermitOrder;

  /// No description provided for @msgDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved successfully.'**
  String get msgDraftSaved;

  /// No description provided for @errUploadMandatoryDocs.
  ///
  /// In en, this message translates to:
  /// **'Please upload all mandatory documents (*) before proceeding.'**
  String get errUploadMandatoryDocs;

  /// No description provided for @errAcceptDeclaration.
  ///
  /// In en, this message translates to:
  /// **'Please accept statutory minor minerals declaration.'**
  String get errAcceptDeclaration;

  /// No description provided for @msgAppSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application successfully submitted with fee paid!'**
  String get msgAppSubmitted;

  /// No description provided for @msgPinMapOverlay.
  ///
  /// In en, this message translates to:
  /// **'Pin map overlay opened. Location set.'**
  String get msgPinMapOverlay;

  /// No description provided for @msgGpsCaptured.
  ///
  /// In en, this message translates to:
  /// **'Current Vehicle location captured successfully.'**
  String get msgGpsCaptured;

  /// No description provided for @msgAttachedReceipt.
  ///
  /// In en, this message translates to:
  /// **'Attached bank_stamped_receipt_MH2026.pdf'**
  String get msgAttachedReceipt;

  /// No description provided for @msgDownloadedChallan.
  ///
  /// In en, this message translates to:
  /// **'Downloaded GRAS e-Challan (GRN & CIN) PDF'**
  String get msgDownloadedChallan;

  /// No description provided for @errStateEngPurpose.
  ///
  /// In en, this message translates to:
  /// **'Please state the engineering purpose for drawdown'**
  String get errStateEngPurpose;

  /// No description provided for @msgConsumptionLogged.
  ///
  /// In en, this message translates to:
  /// **'Statutory on-site consumption drawdown logged successfully!'**
  String get msgConsumptionLogged;

  /// No description provided for @msgTransferEtpGenerated.
  ///
  /// In en, this message translates to:
  /// **'Transfer e-TP generated successfully! Pass is ready for driver handover.'**
  String get msgTransferEtpGenerated;

  /// No description provided for @msgTransitPassShared.
  ///
  /// In en, this message translates to:
  /// **'Transit pass link shared on WhatsApp!'**
  String get msgTransitPassShared;

  /// No description provided for @msgGatePassReady.
  ///
  /// In en, this message translates to:
  /// **'Gate pass ready to print / download.'**
  String get msgGatePassReady;

  /// No description provided for @errCannotCall.
  ///
  /// In en, this message translates to:
  /// **'Cannot make call to '**
  String get errCannotCall;

  /// No description provided for @errEnterPackageName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a package name'**
  String get errEnterPackageName;

  /// No description provided for @msgPackageCreated.
  ///
  /// In en, this message translates to:
  /// **'Package created successfully!'**
  String get msgPackageCreated;

  /// No description provided for @errEnterProjectName.
  ///
  /// In en, this message translates to:
  /// **'Enter the project name.'**
  String get errEnterProjectName;

  /// No description provided for @errSelectGovDept.
  ///
  /// In en, this message translates to:
  /// **'Select or enter the government department.'**
  String get errSelectGovDept;

  /// No description provided for @errEnterOfficeName.
  ///
  /// In en, this message translates to:
  /// **'Enter the issuing / division office name.'**
  String get errEnterOfficeName;

  /// No description provided for @errEnterWorkOrder.
  ///
  /// In en, this message translates to:
  /// **'Enter the work order / sanction order number.'**
  String get errEnterWorkOrder;

  /// No description provided for @errEnterSiteAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter the site address.'**
  String get errEnterSiteAddress;

  /// No description provided for @msgCallingSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Calling supervisor...'**
  String get msgCallingSupervisor;

  /// No description provided for @msgOpeningWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Opening WhatsApp...'**
  String get msgOpeningWhatsapp;

  /// No description provided for @msgActiveScopeSet.
  ///
  /// In en, this message translates to:
  /// **'Active operating scope set to: '**
  String get msgActiveScopeSet;

  /// No description provided for @errEnterSupervisorName.
  ///
  /// In en, this message translates to:
  /// **'Please enter supervisor name'**
  String get errEnterSupervisorName;

  /// No description provided for @errEnterSupervisorContact.
  ///
  /// In en, this message translates to:
  /// **'Please enter supervisor contact detail'**
  String get errEnterSupervisorContact;

  /// No description provided for @errEnterValidDigitp.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid numeric DigiTP Number.'**
  String get errEnterValidDigitp;

  /// No description provided for @inTransitVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'In-Transit Vehicles'**
  String get inTransitVehiclesTitle;

  /// No description provided for @activeVehicleTracking.
  ///
  /// In en, this message translates to:
  /// **'Active Vehicle Tracking'**
  String get activeVehicleTracking;

  /// No description provided for @activeVehicleTrackingDesc.
  ///
  /// In en, this message translates to:
  /// **'Select an in-transit vehicle to monitor real-time Vehicle location and ETA.'**
  String get activeVehicleTrackingDesc;

  /// No description provided for @loadingInTransitVehicles.
  ///
  /// In en, this message translates to:
  /// **'Loading In-Transit vehicles...'**
  String get loadingInTransitVehicles;

  /// No description provided for @failedToLoadInTransitVehicles.
  ///
  /// In en, this message translates to:
  /// **'Failed to load In-Transit vehicles'**
  String get failedToLoadInTransitVehicles;

  /// No description provided for @noVehiclesInTransit.
  ///
  /// In en, this message translates to:
  /// **'No Vehicles In-Transit'**
  String get noVehiclesInTransit;

  /// No description provided for @noVehiclesInTransitDesc.
  ///
  /// In en, this message translates to:
  /// **'There are currently no active mineral vehicles in-transit for your account.'**
  String get noVehiclesInTransitDesc;

  /// No description provided for @refreshList.
  ///
  /// In en, this message translates to:
  /// **'Refresh List'**
  String get refreshList;

  /// No description provided for @vehicleNA.
  ///
  /// In en, this message translates to:
  /// **'Vehicle N/A'**
  String get vehicleNA;

  /// No description provided for @destinationNA.
  ///
  /// In en, this message translates to:
  /// **'Destination N/A'**
  String get destinationNA;

  /// No description provided for @gpsActive.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Active'**
  String get gpsActive;

  /// No description provided for @mineralAndQty.
  ///
  /// In en, this message translates to:
  /// **'Mineral & Qty:'**
  String get mineralAndQty;

  /// No description provided for @destinationLabel.
  ///
  /// In en, this message translates to:
  /// **'Destination:'**
  String get destinationLabel;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance :'**
  String get distanceLabel;

  /// No description provided for @driverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver:'**
  String get driverLabel;

  /// No description provided for @selectVehicleAndTrackLive.
  ///
  /// In en, this message translates to:
  /// **'Select Vehicle & Track Live'**
  String get selectVehicleAndTrackLive;

  /// No description provided for @digiTpLabel.
  ///
  /// In en, this message translates to:
  /// **'DigiTP:'**
  String get digiTpLabel;

  /// No description provided for @inTransitStatus.
  ///
  /// In en, this message translates to:
  /// **'In Transit'**
  String get inTransitStatus;

  /// No description provided for @roleBuilder.
  ///
  /// In en, this message translates to:
  /// **'Builder'**
  String get roleBuilder;

  /// No description provided for @roleContractor.
  ///
  /// In en, this message translates to:
  /// **'Contractor'**
  String get roleContractor;

  /// No description provided for @roleGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government'**
  String get roleGovernment;

  /// No description provided for @roleOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get roleOrganization;

  /// No description provided for @mineralStoneAgg20.
  ///
  /// In en, this message translates to:
  /// **'Stone Aggregate 20mm'**
  String get mineralStoneAgg20;

  /// No description provided for @mineralRiverSand.
  ///
  /// In en, this message translates to:
  /// **'Natural River Sand'**
  String get mineralRiverSand;

  /// No description provided for @mineralMSand.
  ///
  /// In en, this message translates to:
  /// **'Manufactured Sand (M-Sand)'**
  String get mineralMSand;

  /// No description provided for @mineralMurrum.
  ///
  /// In en, this message translates to:
  /// **'Murrum / Soil Filling'**
  String get mineralMurrum;

  /// No description provided for @noEnquiriesRaised.
  ///
  /// In en, this message translates to:
  /// **'No enquiries raised.'**
  String get noEnquiriesRaised;

  /// No description provided for @quotationAccepted.
  ///
  /// In en, this message translates to:
  /// **'Quotation accepted! Converted to formal statutory order.'**
  String get quotationAccepted;

  /// No description provided for @docOtherSupporting.
  ///
  /// In en, this message translates to:
  /// **'Other Supporting Document'**
  String get docOtherSupporting;

  /// No description provided for @docSiteBoundary.
  ///
  /// In en, this message translates to:
  /// **'Site Boundary Photo'**
  String get docSiteBoundary;

  /// No description provided for @docNoc.
  ///
  /// In en, this message translates to:
  /// **'Environmental / Gram Panchayat NOC'**
  String get docNoc;

  /// No description provided for @docUploadedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded successfully!'**
  String get docUploadedSuccess;

  /// No description provided for @queryResponseSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Query response submitted successfully! Status updated to Under Review.'**
  String get queryResponseSubmitted;

  /// No description provided for @mineralStoneAgg20Basalt.
  ///
  /// In en, this message translates to:
  /// **'Stone Aggregate 20mm (Basalt)'**
  String get mineralStoneAgg20Basalt;

  /// No description provided for @appBlocked.
  ///
  /// In en, this message translates to:
  /// **'App Blocked'**
  String get appBlocked;

  /// No description provided for @accountBlockedLogout.
  ///
  /// In en, this message translates to:
  /// **'Your app has been blocked. You will be logged out.'**
  String get accountBlockedLogout;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @gatePass.
  ///
  /// In en, this message translates to:
  /// **'Gate Pass'**
  String get gatePass;

  /// No description provided for @noMineralsStockPoint.
  ///
  /// In en, this message translates to:
  /// **'No minerals listed for this stock point.'**
  String get noMineralsStockPoint;

  /// No description provided for @noOrdersPlaced.
  ///
  /// In en, this message translates to:
  /// **'No orders placed yet.'**
  String get noOrdersPlaced;

  /// No description provided for @noDeliveriesRecorded.
  ///
  /// In en, this message translates to:
  /// **'No deliveries recorded.'**
  String get noDeliveriesRecorded;

  /// No description provided for @discoverQuarries.
  ///
  /// In en, this message translates to:
  /// **'Discover nearby quarries for this package'**
  String get discoverQuarries;

  /// No description provided for @scanQrCodeTruck.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code of truck at site gate'**
  String get scanQrCodeTruck;

  /// No description provided for @issueTransferEtp.
  ///
  /// In en, this message translates to:
  /// **'Issue Transfer e-TP to move mineral surplus'**
  String get issueTransferEtp;

  /// No description provided for @noProjectsRegistered.
  ///
  /// In en, this message translates to:
  /// **'No projects registered.'**
  String get noProjectsRegistered;

  /// No description provided for @noPackagesAdded.
  ///
  /// In en, this message translates to:
  /// **'No packages added to this project yet.'**
  String get noPackagesAdded;

  /// No description provided for @supervisorRegistered.
  ///
  /// In en, this message translates to:
  /// **'Supervisor registered successfully!'**
  String get supervisorRegistered;

  /// No description provided for @invalidDigiTpNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid numeric DigiTP number'**
  String get invalidDigiTpNumber;

  /// No description provided for @deliveryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Delivery not found.'**
  String get deliveryNotFound;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English (EN)'**
  String get langEnglish;

  /// No description provided for @langHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी (HI)'**
  String get langHindi;

  /// No description provided for @langMarathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी (MR)'**
  String get langMarathi;

  /// No description provided for @errorUpdatingProfile.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while updating profile: '**
  String get errorUpdatingProfile;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: '**
  String get errorPrefix;

  /// No description provided for @downloadedReceipt.
  ///
  /// In en, this message translates to:
  /// **'Downloaded DigiTP_Receipt_'**
  String get downloadedReceipt;

  /// No description provided for @statusNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Not Received'**
  String get statusNotReceived;

  /// No description provided for @statusArrivedAtSite.
  ///
  /// In en, this message translates to:
  /// **'Arrived at Site'**
  String get statusArrivedAtSite;

  /// No description provided for @statusPassIssued.
  ///
  /// In en, this message translates to:
  /// **'Pass Issued'**
  String get statusPassIssued;

  /// No description provided for @authorizedQuarry.
  ///
  /// In en, this message translates to:
  /// **'Authorized Quarry'**
  String get authorizedQuarry;

  /// No description provided for @financialYear.
  ///
  /// In en, this message translates to:
  /// **'FY {yearRange}'**
  String financialYear(String yearRange);

  /// No description provided for @verifyDigiTp.
  ///
  /// In en, this message translates to:
  /// **'Verify DigiTP'**
  String get verifyDigiTp;

  /// No description provided for @removeBtn.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeBtn;

  /// No description provided for @contactPersonNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Person Name'**
  String get contactPersonNameLabel;

  /// No description provided for @contactPersonNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Contact Person Name'**
  String get contactPersonNameHint;

  /// No description provided for @contactPersonNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Contact person name is required.'**
  String get contactPersonNameRequired;

  /// No description provided for @orgPanRequired.
  ///
  /// In en, this message translates to:
  /// **'Organization PAN number is required.'**
  String get orgPanRequired;

  /// No description provided for @validPanRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-character PAN (e.g. ABCDE1234F).'**
  String get validPanRequired;

  /// No description provided for @organisationDetailsHeader.
  ///
  /// In en, this message translates to:
  /// **'ORGANIZATION DETAILS'**
  String get organisationDetailsHeader;

  /// No description provided for @contactPersonDetailsHeader.
  ///
  /// In en, this message translates to:
  /// **'CONTACT PERSON DETAILS'**
  String get contactPersonDetailsHeader;

  /// No description provided for @locationDetailsHeader.
  ///
  /// In en, this message translates to:
  /// **'LOCATION DETAILS'**
  String get locationDetailsHeader;

  /// No description provided for @orgNameRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization Name *'**
  String get orgNameRequiredLabel;

  /// No description provided for @emailIdRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Email ID *'**
  String get emailIdRequiredLabel;

  /// No description provided for @addressRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Address *'**
  String get addressRequiredLabel;

  /// No description provided for @contactPersonNameRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Person Name *'**
  String get contactPersonNameRequiredLabel;

  /// No description provided for @mobileNumberRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile No. *'**
  String get mobileNumberRequiredLabel;

  /// No description provided for @contactPersonAadhaarOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Person Aadhaar No. (optional)'**
  String get contactPersonAadhaarOptionalLabel;

  /// No description provided for @enterOrgNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter organization / company / firm name'**
  String get enterOrgNameHint;

  /// No description provided for @enterEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter email address'**
  String get enterEmailHint;

  /// No description provided for @registeredOfficeAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Registered office address'**
  String get registeredOfficeAddressHint;

  /// No description provided for @enterContactPersonNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter contact person name'**
  String get enterContactPersonNameHint;

  /// No description provided for @enterTenDigitMobileHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 10-digit mobile number'**
  String get enterTenDigitMobileHint;

  /// No description provided for @enterTwelveDigitAadhaarHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 12-digit Aadhaar number'**
  String get enterTwelveDigitAadhaarHint;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email ID is required.'**
  String get emailRequired;

  /// No description provided for @enterValidAadhaarNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 12-digit Aadhaar number.'**
  String get enterValidAadhaarNumber;

  /// No description provided for @aadhaarCannotStartWithZeroOrOne.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number cannot start with 0 or 1.'**
  String get aadhaarCannotStartWithZeroOrOne;

  /// No description provided for @aadhaarAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This Aadhaar card number is already registered in Mahakhanij system.'**
  String get aadhaarAlreadyRegistered;

  /// No description provided for @invalidAadhaarNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid Aadhaar number entered. Please verify and try again.'**
  String get invalidAadhaarNumber;

  /// No description provided for @aadhaarSendOtpFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send OTP to Aadhaar-registered mobile number.'**
  String get aadhaarSendOtpFailed;

  /// No description provided for @contactPersonAadhaarVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact Person Aadhaar Verification'**
  String get contactPersonAadhaarVerificationTitle;

  /// No description provided for @orgPanVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Organization PAN Verification'**
  String get orgPanVerificationTitle;

  /// No description provided for @verifiedStatus.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedStatus;

  /// No description provided for @notVerifiedStatus.
  ///
  /// In en, this message translates to:
  /// **'Not Verified'**
  String get notVerifiedStatus;

  /// No description provided for @uploadAadhaarDocOptional.
  ///
  /// In en, this message translates to:
  /// **'Upload Aadhaar Document (Optional)'**
  String get uploadAadhaarDocOptional;

  /// No description provided for @chooseAadhaarCardPhotoPdf.
  ///
  /// In en, this message translates to:
  /// **'Choose Aadhaar Card photo / PDF'**
  String get chooseAadhaarCardPhotoPdf;

  /// No description provided for @otpSentToAadhaarMobileNotice.
  ///
  /// In en, this message translates to:
  /// **'OTP will be sent to your Aadhaar registered mobile number'**
  String get otpSentToAadhaarMobileNotice;

  /// No description provided for @resendOtpBtn.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtpBtn;

  /// No description provided for @enterSixDigitOtpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit OTP'**
  String get enterSixDigitOtpHint;

  /// No description provided for @enterValidAadhaarOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-digit Aadhaar OTP.'**
  String get enterValidAadhaarOtp;

  /// No description provided for @panNoOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'PAN No. (optional)'**
  String get panNoOptionalLabel;

  /// No description provided for @enterTenDigitPan.
  ///
  /// In en, this message translates to:
  /// **'Enter 10 digit PAN'**
  String get enterTenDigitPan;

  /// No description provided for @uploadPanDocOptional.
  ///
  /// In en, this message translates to:
  /// **'Upload PAN Document (Optional)'**
  String get uploadPanDocOptional;

  /// No description provided for @choosePanCardPhotoPdf.
  ///
  /// In en, this message translates to:
  /// **'Choose PAN Card photo / PDF'**
  String get choosePanCardPhotoPdf;

  /// No description provided for @verifyPanBtn.
  ///
  /// In en, this message translates to:
  /// **'Verify PAN'**
  String get verifyPanBtn;

  /// No description provided for @panStatusPrefix.
  ///
  /// In en, this message translates to:
  /// **'Status: '**
  String get panStatusPrefix;

  /// No description provided for @panAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This PAN number is already registered in Mahakhanij system.'**
  String get panAlreadyRegistered;

  /// No description provided for @invalidPanNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid PAN number entered. Please verify and try again.'**
  String get invalidPanNumber;

  /// No description provided for @panVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'PAN verification failed. Please try again.'**
  String get panVerificationFailed;

  /// No description provided for @orgDeclarationText.
  ///
  /// In en, this message translates to:
  /// **'I confirm that the information provided above is correct. If the information is found to be incorrect, I understand that I may be subject to applicable legal action.'**
  String get orgDeclarationText;

  /// No description provided for @confirmDeclarationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm the declaration to complete registration.'**
  String get confirmDeclarationRequired;

  /// No description provided for @organisationConsumer.
  ///
  /// In en, this message translates to:
  /// **'Organization Consumer'**
  String get organisationConsumer;

  /// No description provided for @individualConsumer.
  ///
  /// In en, this message translates to:
  /// **'Individual Consumer'**
  String get individualConsumer;

  /// No description provided for @requiresOrgKycSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Requires Contact Person Aadhaar & Organization PAN'**
  String get requiresOrgKycSubtitle;

  /// No description provided for @requiresIndividualKycSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Requires Aadhaar'**
  String get requiresIndividualKycSubtitle;

  /// No description provided for @pendingBadge.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingBadge;

  /// No description provided for @contactPersonAadhaarVerified.
  ///
  /// In en, this message translates to:
  /// **'Contact Person Aadhaar Verified'**
  String get contactPersonAadhaarVerified;

  /// No description provided for @contactPersonAadhaarPending.
  ///
  /// In en, this message translates to:
  /// **'Contact Person Aadhaar Pending'**
  String get contactPersonAadhaarPending;

  /// No description provided for @authContactPersonIdentity.
  ///
  /// In en, this message translates to:
  /// **'Authorized Contact Person Identity'**
  String get authContactPersonIdentity;

  /// No description provided for @nationalIdentityUidai.
  ///
  /// In en, this message translates to:
  /// **'National Identity (UIDAI)'**
  String get nationalIdentityUidai;

  /// No description provided for @contactPersonAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Contact Person Aadhaar'**
  String get contactPersonAadhaar;

  /// No description provided for @orgPanVerified.
  ///
  /// In en, this message translates to:
  /// **'Organization PAN Verified'**
  String get orgPanVerified;

  /// No description provided for @orgPanPending.
  ///
  /// In en, this message translates to:
  /// **'Organization PAN Pending'**
  String get orgPanPending;

  /// No description provided for @incomeTaxDeptEntityPan.
  ///
  /// In en, this message translates to:
  /// **'Income Tax Department (Entity PAN)'**
  String get incomeTaxDeptEntityPan;

  /// No description provided for @orgPan.
  ///
  /// In en, this message translates to:
  /// **'Organization PAN'**
  String get orgPan;

  /// No description provided for @verifyPanArrow.
  ///
  /// In en, this message translates to:
  /// **'Verify PAN →'**
  String get verifyPanArrow;

  /// No description provided for @kycDetailsSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'KYC verification details saved successfully'**
  String get kycDetailsSavedSuccessfully;

  /// No description provided for @orgPanInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Organization PAN Information'**
  String get orgPanInfoTitle;

  /// No description provided for @verifyOrgPanDesc.
  ///
  /// In en, this message translates to:
  /// **'Verify organization PAN number and upload PAN document copy'**
  String get verifyOrgPanDesc;

  /// No description provided for @panNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'PAN Number'**
  String get panNumberLabel;

  /// No description provided for @panVerificationLabel.
  ///
  /// In en, this message translates to:
  /// **'PAN Verification'**
  String get panVerificationLabel;

  /// No description provided for @verifiedUpper.
  ///
  /// In en, this message translates to:
  /// **'VERIFIED'**
  String get verifiedUpper;

  /// No description provided for @pendingUpper.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get pendingUpper;

  /// No description provided for @method1LivePanVerification.
  ///
  /// In en, this message translates to:
  /// **'Step 1: PAN Verification'**
  String get method1LivePanVerification;

  /// No description provided for @orgPanNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Organization PAN Number *'**
  String get orgPanNumberRequired;

  /// No description provided for @method2UploadPanCard.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Upload PAN Card Document (PDF / Image)'**
  String get method2UploadPanCard;

  /// No description provided for @choosePanPdfOrImage.
  ///
  /// In en, this message translates to:
  /// **'Choose PAN PDF or image'**
  String get choosePanPdfOrImage;

  /// No description provided for @uploadingDots.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploadingDots;

  /// No description provided for @verifyOrgPanBeforeSaving.
  ///
  /// In en, this message translates to:
  /// **'Please verify your Organization PAN before saving.'**
  String get verifyOrgPanBeforeSaving;

  /// No description provided for @loadingConsumerProfile.
  ///
  /// In en, this message translates to:
  /// **'Loading Consumer Profile...'**
  String get loadingConsumerProfile;

  /// No description provided for @failedToFetchConsumerProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch Consumer Profile'**
  String get failedToFetchConsumerProfile;

  /// No description provided for @retryLoadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Retry Loading Profile'**
  String get retryLoadingProfile;

  /// No description provided for @resendInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Resend in 00:{seconds}'**
  String resendInSeconds(String seconds);

  /// No description provided for @verifiedCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{verifiedCount} of {totalDocs} Verified'**
  String verifiedCountSummary(String verifiedCount, String totalDocs);

  /// No description provided for @clientSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Client session expired. Please resend OTP.'**
  String get clientSessionExpired;

  /// No description provided for @invalidAadhaarOtp.
  ///
  /// In en, this message translates to:
  /// **'Invalid Aadhaar OTP. Please check and try again.'**
  String get invalidAadhaarOtp;

  /// No description provided for @uploadFailedWithReason.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: '**
  String get uploadFailedWithReason;

  /// No description provided for @docUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Document upload failed. Please try again.'**
  String get docUploadFailed;

  /// No description provided for @panDocUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'PAN document upload failed. Please try again.'**
  String get panDocUploadFailed;

  /// No description provided for @failedToUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to update consumer profile.'**
  String get failedToUpdateProfile;

  /// No description provided for @orgNameCannotContainNumbers.
  ///
  /// In en, this message translates to:
  /// **'Organization Name cannot contain numbers.'**
  String get orgNameCannotContainNumbers;

  /// No description provided for @marathiNotAcceptedInAddress.
  ///
  /// In en, this message translates to:
  /// **'Address cannot contain Marathi characters.'**
  String get marathiNotAcceptedInAddress;

  /// No description provided for @marathiNotAcceptedInEmail.
  ///
  /// In en, this message translates to:
  /// **'Email cannot contain Marathi characters.'**
  String get marathiNotAcceptedInEmail;

  /// No description provided for @emailConsecutiveDots.
  ///
  /// In en, this message translates to:
  /// **'Email cannot start with a dot or contain consecutive dots.'**
  String get emailConsecutiveDots;

  /// No description provided for @mobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Mobile number is required.'**
  String get mobileRequired;

  /// No description provided for @aadhaarServerError.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar server error. Please try again.'**
  String get aadhaarServerError;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @permissionRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permissionRequiredTitle;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to capture documents.'**
  String get cameraPermissionRequired;

  /// No description provided for @cameraPermissionDeniedTwice.
  ///
  /// In en, this message translates to:
  /// **'Camera permission has been denied. To capture and upload documents, please enable Camera permission in the app\'s Settings.'**
  String get cameraPermissionDeniedTwice;

  /// No description provided for @galleryPermissionDeniedTwice.
  ///
  /// In en, this message translates to:
  /// **'Gallery access has been denied. To select documents, please enable permission in the app\'s Settings.'**
  String get galleryPermissionDeniedTwice;

  /// No description provided for @filePermissionDeniedTwice.
  ///
  /// In en, this message translates to:
  /// **'Storage access has been denied. To select documents, please enable permission in the app\'s Settings.'**
  String get filePermissionDeniedTwice;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @dontAllow.
  ///
  /// In en, this message translates to:
  /// **'Don\'t Allow'**
  String get dontAllow;

  /// No description provided for @citizenServices.
  ///
  /// In en, this message translates to:
  /// **'Citizen Services'**
  String get citizenServices;

  /// No description provided for @registerProject.
  ///
  /// In en, this message translates to:
  /// **'Register Project'**
  String get registerProject;

  /// No description provided for @findMineralPlaces.
  ///
  /// In en, this message translates to:
  /// **'Find Mineral Places'**
  String get findMineralPlaces;

  /// No description provided for @organizationServices.
  ///
  /// In en, this message translates to:
  /// **'Organization Services'**
  String get organizationServices;

  /// No description provided for @unauthorizedAccess.
  ///
  /// In en, this message translates to:
  /// **'Access restricted to Organization accounts.'**
  String get unauthorizedAccess;

  /// No description provided for @projectsTab.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTab;

  /// No description provided for @temporaryExcavation.
  ///
  /// In en, this message translates to:
  /// **'Temporary Excavation'**
  String get temporaryExcavation;

  /// No description provided for @mineralEnquiries.
  ///
  /// In en, this message translates to:
  /// **'Mineral Enquiries'**
  String get mineralEnquiries;

  /// No description provided for @mineralsCatalog.
  ///
  /// In en, this message translates to:
  /// **'Mineral Catalog'**
  String get mineralsCatalog;

  /// No description provided for @siteInventory.
  ///
  /// In en, this message translates to:
  /// **'Site Inventory'**
  String get siteInventory;

  /// No description provided for @materialTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get materialTransfers;

  /// No description provided for @purchaseOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get purchaseOrders;

  /// No description provided for @supervisors.
  ///
  /// In en, this message translates to:
  /// **'Supervisors'**
  String get supervisors;

  /// No description provided for @unsupportedFileFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file format. Please upload a valid PDF or Image file.'**
  String get unsupportedFileFormat;

  /// No description provided for @verifyOrgPanBeforeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Please verify your Organization PAN before completing registration.'**
  String get verifyOrgPanBeforeRegistration;

  /// No description provided for @userNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'User not available. Please register or check mobile number.'**
  String get userNotAvailable;

  /// No description provided for @mobileAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This mobile number is already registered in Mahakhanij system.'**
  String get mobileAlreadyRegistered;

  /// No description provided for @recordAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Record already exists in the system.'**
  String get recordAlreadyExists;

  /// No description provided for @fileSizeTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File size is too large. Please select a file under 5MB.'**
  String get fileSizeTooLarge;

  /// No description provided for @connectionTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please try again.'**
  String get connectionTimeout;

  /// No description provided for @serverErrorTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get serverErrorTryAgain;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @digitpAlreadyReceived.
  ///
  /// In en, this message translates to:
  /// **'DigiTP is already received.'**
  String get digitpAlreadyReceived;

  /// No description provided for @projectRegisteredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Project registered successfully!'**
  String get projectRegisteredSuccess;

  /// No description provided for @projectRegisterFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to register project.'**
  String get projectRegisterFailed;

  /// No description provided for @deliverySiteRegisteredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Private delivery site registered successfully!'**
  String get deliverySiteRegisteredSuccess;

  /// No description provided for @deliverySiteRegisterFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to register site.'**
  String get deliverySiteRegisterFailed;

  /// No description provided for @invalidResponseFromServer.
  ///
  /// In en, this message translates to:
  /// **'Invalid response received from server.'**
  String get invalidResponseFromServer;

  /// No description provided for @gstVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'GST verification failed. Please try again.'**
  String get gstVerificationFailed;

  /// No description provided for @failedToFetchDashboardCounts.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch dashboard counts.'**
  String get failedToFetchDashboardCounts;

  /// No description provided for @errVehicleNoRequired.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number cannot be empty.'**
  String get errVehicleNoRequired;

  /// No description provided for @inventoryBalanceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Inventory balance not found.'**
  String get inventoryBalanceNotFound;

  /// No description provided for @aadhaarLabel.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar'**
  String get aadhaarLabel;

  /// No description provided for @speedUnitKmH.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get speedUnitKmH;

  /// No description provided for @unitBrass.
  ///
  /// In en, this message translates to:
  /// **'Brass'**
  String get unitBrass;

  /// No description provided for @selectDepartmentHint.
  ///
  /// In en, this message translates to:
  /// **'Select Department'**
  String get selectDepartmentHint;

  /// No description provided for @searchDepartmentHint.
  ///
  /// In en, this message translates to:
  /// **'Search department...'**
  String get searchDepartmentHint;

  /// No description provided for @loadingDepartments.
  ///
  /// In en, this message translates to:
  /// **'Loading departments...'**
  String get loadingDepartments;

  /// No description provided for @noDepartmentsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No departments available.'**
  String get noDepartmentsAvailable;

  /// No description provided for @failedToLoadDepartments.
  ///
  /// In en, this message translates to:
  /// **'Failed to load departments. Please try again.'**
  String get failedToLoadDepartments;

  /// No description provided for @selectOfficeHint.
  ///
  /// In en, this message translates to:
  /// **'Select Office'**
  String get selectOfficeHint;

  /// No description provided for @searchOfficeHint.
  ///
  /// In en, this message translates to:
  /// **'Search office...'**
  String get searchOfficeHint;

  /// No description provided for @loadingOffices.
  ///
  /// In en, this message translates to:
  /// **'Loading offices...'**
  String get loadingOffices;

  /// No description provided for @noOfficesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No offices available for selected department.'**
  String get noOfficesAvailable;

  /// No description provided for @failedToLoadOffices.
  ///
  /// In en, this message translates to:
  /// **'Failed to load offices. Please try again.'**
  String get failedToLoadOffices;

  /// No description provided for @selectDepartmentFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Select department first'**
  String get selectDepartmentFirstHint;

  /// No description provided for @errSelectOfficeName.
  ///
  /// In en, this message translates to:
  /// **'Select the issuing / division office.'**
  String get errSelectOfficeName;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
