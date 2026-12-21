//
//  MiSnapCameraParameters.h
//  MiSnapCamera
//
//  Created by Stas Tsuprenko on 2/17/21.
//  Copyright © 2021 miteksystems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

/**
 Document type
 */
typedef NS_ENUM(NSInteger, MiSnapCameraDocumentType) {
    /**
     Document type is not set
     */
    MiSnapCameraDocumentTypeNone           = 0,
    /**
     Any ID
     */
    MiSnapCameraDocumentTypeAnyId          = 1,
    /**
     Passport
     */
    MiSnapCameraDocumentTypePassport       = 2,
    /**
     ID Front
     */
    MiSnapCameraDocumentTypeIdFront        = 3,
    /**
     ID Back
     */
    MiSnapCameraDocumentTypeIdBack         = 4,
    /**
     Check Front
     */
    MiSnapCameraDocumentTypeCheckFront     = 5,
    /**
     Check Back
     */
    MiSnapCameraDocumentTypeCheckBack      = 6,
    /**
     Generic
     */
    MiSnapCameraDocumentTypeGeneric        = 7
};
/**
 Document category
 */
typedef NS_ENUM(NSInteger, MiSnapCameraDocumentCategory) {
    /**
     Category is not set
     */
    MiSnapCameraDocumentCategoryNone      = 0,
    /**
     ID
     */
    MiSnapCameraDocumentCategoryId        = 1,
    /**
     Deposit
     */
    MiSnapCameraDocumentCategoryDeposit   = 2,
    /**
     Generic
     */
    MiSnapCameraDocumentCategoryGeneric   = 3
};
/**
 Barcode type
 */
typedef NS_ENUM(NSInteger, MiSnapCameraBarcodeType) {
    /**
     PDF417
     */
    MiSnapCameraBarcodeTypePDF417              = 0,
    /**
     QR
     */
    MiSnapCameraBarcodeTypeQR                  = 1,
    /**
     Aztec
     */
    MiSnapCameraBarcodeTypeAztec               = 2,
    /**
     Code 39
     */
    MiSnapCameraBarcodeTypeCode39              = 3,
    /**
     Code 93
     */
    MiSnapCameraBarcodeTypeCode93              = 4,
    /**
     Code 128
     */
    MiSnapCameraBarcodeTypeCode128             = 5,
    /**
     Interleaved 2 of 5
     */
    MiSnapCameraBarcodeTypeInterleaved2of5     = 6
};

NS_ASSUME_NONNULL_BEGIN

/**
 Torch mode
 */
typedef NS_ENUM(NSInteger, MiSnapCameraTorchMode) {
    /**
     Torch is off
     */
    MiSnapCameraTorchModeOff    = 0,
    /**
     Torch is on
     */
    MiSnapCameraTorchModeOn     = 1
};

/**
 Resolution
 */
typedef NS_ENUM(NSInteger, MiSnapCameraResolution) {
    /**
     1920 x 1080 (Full HD, 16:9)
     */
    MiSnapCameraResolution1920x1080     = 0,
    /**
     3840 x 2160 (4K, 16:9)
     */
    MiSnapCameraResolution3840x2160     = 1,
    /**
     The highest support resolution on a given device. Can be 16:9 or 4:3 aspect ratio.
     */
    MiSnapCameraResolutionMax           = 2
};

/**
 Camera specific parameters
 */
@interface MiSnapCameraParameters : NSObject <NSSecureCoding>
/**
 Document type
 */
@property (nonatomic, readonly) MiSnapCameraDocumentType documentType;
/**
 Document type category
 */
@property (nonatomic, readonly) MiSnapCameraDocumentCategory documentCategory;
/**
 Sets the preset of the camera session.
 
 Default: AVCaptureSessionPreset1920x1080
 */
@property (nonatomic, readwrite) AVCaptureSessionPreset _Nonnull preset DEPRECATED_MSG_ATTRIBUTE("Use `resolution` property instead");
/**
 Sets a desired resolution of the camera.
 
 Default: AVCaptureSessionPreset1920x1080
 */
@property (nonatomic, readwrite) MiSnapCameraResolution resolution;

/**
 Sets the pixel buffer format of the camera session
 
 Default: kCVPixelFormatType_32BGRA
 */
@property (nonatomic, readwrite) NSInteger pixelBufferFormat;
/**
 Sets the camera position
 
 Default: AVCaptureDevicePositionBack
 */
@property (nonatomic) AVCaptureDevicePosition position;
/**
 Torch mode
 
 @see `MiSnapCameraTorchMode`
 */
@property (nonatomic, readwrite) MiSnapCameraTorchMode torchMode;
/**
 When set to TRUE, the last part of the recorded session (no sound) is returned. Duration is controlled by `videoRecordingDuration`. When set to FALSE a session is not recorded.
 
 Default: FALSE.
 */
@property (nonatomic, readwrite) BOOL recordVideo;
/**
 When set to TRUE and recordVideo set to TRUE the returned clip includes sound. When set to FALSE audio is not recorded.
 
 Default: FALSE.
 */
@property (nonatomic, readwrite) BOOL recordAudio;
/**
 Specifies relative quality of a recorded video
 
 Range: [10, 100]
 
 10 - video is recorded with a minimum supported bitrate (the smallest size with a decent quality)
 
 100 - video is recorded with a highest supported bitrate (the biggest size with the best quality)
 
 Default: 10
 
 @deprecated Use `videoBitrate` instead. Setting this property updates `videoBitrate`
 from the legacy HEVC quality mapping, then clamps it to the supported bitrate range.
 */
@property (nonatomic, readwrite) NSInteger videoQuality DEPRECATED_ATTRIBUTE;
/**
 Target average bitrate of a recorded video, in bits per second (bps).
 
 Range: [1300000, 2200000]
 
 Default: 1300000
 */
@property (nonatomic, readwrite) NSInteger videoBitrate;
/**
 Target duration, in seconds, of the recorded video returned at the end of a session.

 Range: [5, 10]

 Default: 5
 */
@property (nonatomic, readwrite) NSInteger videoRecordingDuration;
/**
 Show recording UI
 
 Values: 0, 1
 
 Key: kMiSnapShowRecordingUI
 
 @note Only used  when `recordVideo` parameter is `TRUE`
 */
@property (nonatomic, readwrite) BOOL showRecordingUI;
/**
 Indicates whether a camera should be configured to scan barcodes
 
 Default: FALSE.
 
 @note It's recommended to override to TRUE if your app supports
 only AAMVA PDF417 barcodes (US and Canada driver licenses)
 as there's a defect in Apple's API where non-English alphabet characters
 are decoded inacurately (e.g. Spanish and other international DLs)
 
 When overridden to TRUE only PDF417 barcode is being detected by default
 but list of supported barcodes can be modified by overriding `supportedBarcodeTypes` property
 */
@property (nonatomic, readwrite) BOOL scanBarcode;
/**
 An array of `MiSnapCameraBarcodeType` a camera should scan for
 */
@property (nonatomic, readwrite) NSArray * _Nonnull supportedBarcodeTypes;
/**
 Locked focus dictionary (DEPRECATED)
 
 - Note, it's deprecated in 5.2.0 and has no effect on a camera
 */
@property (nonatomic) NSDictionary * _Nullable lockedFocusDictionary DEPRECATED_ATTRIBUTE;
/**
 Indicates whether frames need to be discarded when camera is adjusting for focus and/or exposure and/or white balance
 
 Note, overriding this parameter to `FALSE` might result in a faster image acquisition time but introduces a risk of acquiring a slightly blurry image therefore it's not recommended
 
 Default: TRUE
 */
@property (nonatomic) BOOL discardFramesWhenAdjusting;
/**
 Indicates whether AI-based RTS control frames should be collected

 Default: `FALSE`
 */
@property (nonatomic) BOOL aiBasedRtsEnabled;
/**
 Initializes parameters for a given document type
 */
- (instancetype)initFor:(MiSnapCameraDocumentType)documentType;
/**
 @return Dictionary of parameters
 */
- (NSDictionary *)toDictionary;

@end

NS_ASSUME_NONNULL_END
