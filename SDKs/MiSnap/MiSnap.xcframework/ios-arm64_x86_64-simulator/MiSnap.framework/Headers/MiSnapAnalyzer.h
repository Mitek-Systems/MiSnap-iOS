//
//  MiSnapAnalyzer.h
//  MiSnap
//
//  Created by Stas Tsuprenko on 10/14/2020.
//  Copyright © 2020 Mitek Systems Inc. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <MiSnap/MiSnapParameters.h>
#import <MiSnap/MiSnapResult.h>
#import <MiSnapCore/MiSnapCore.h>

/**
 Defines an interface for delegates of `MiSnapAnalyzer` to receive frame result
 */
@protocol MiSnapAnalyzerDelegate <NSObject>

@required
/**
 Delegates receive this callback only when license status is anything but valid
 */
- (void)miSnapAnalyzerLicenseStatus:(MiSnapLicenseStatus)status;
/**
 Delegates receive this callback in one of the following cases:
 - a frame passes Image Quality Analysis (IQA) check in `MiSnapModeAuto`
 - a user manually triggers image acqusition
 */
- (void)miSnapAnalyzerSuccess:(MiSnapResult * _Nonnull)result;
/**
 Delegates receive this callback in `MiSnapModeAuto` when a frame analysis is completed
 and it was determined that a given frame didn't pass IQA checks
 */
- (void)miSnapAnalyzerFrameResult:(MiSnapResult * _Nonnull)result;
/**
 Delegates receive this callback whenever a user cancels a session
 */
- (void)miSnapAnalyzerCancelled:(MiSnapResult * _Nonnull)result;
/**
 Delegates receive this callback whenever an exception is occured while perfroming an image analysis
 */
- (void)miSnapAnalyzerException:(NSException * _Nonnull)exception;

@end

/**
 Performs image analysis
 */
@interface MiSnapAnalyzer : NSObject

/**
 An object conforming to the `MiSnapAnalyzerDelegate` protocol that will receive `MiSnapResult` when it's available
 */
@property (nonatomic, weak) id <MiSnapAnalyzerDelegate> _Nullable delegate;

/**
 Initializes an analyzer with parameters, delegate that will accept analysis results and interface orientation
 @return Initialized instance
 */
- (instancetype _Nonnull)initWithParameters:(MiSnapParameters * _Nonnull)parameters delegate:(id <MiSnapAnalyzerDelegate> _Nonnull)delegate orientation:(UIInterfaceOrientation)orientation;

/**
 Updates `MiSnapMode`
 
 In default UX called after timeout occurs in `MiSnapModeAuto` and users chooses an option to acquire an image in `MiSnapModeManual`
 */
- (void)updateMode:(MiSnapMode)mode;

/**
 Starts frame analysis or resumes it if it was suspended by calling `pause` or `pauseFor:` methods
 */
- (void)resume;

/**
 Shuts analyzer down. To continue use, the analyzer must be initialized again.
 */
- (void)shutdown;

/**
 Pauses analyzer
 
 Frames are being skipped
 
 To resume frame analysis call `resume`
 */
- (void)pause;

/**
 Pauses analyzer for a specific `MiSnapTutorialMode`
 
 Frames are being skipped
 
 To resume frame analysis call `resume`
 */
- (void)pauseFor:(MiSnapTutorialMode)tutorialMode;

/**
 Notifies the analyzer that a session is cancelled
 
 @note Should only be called when a user explicitly cancels a session.
 Call `shutdown` for a seccessful session completion.
 */
- (void)cancel;

/**
 Notifies the analyzer that a currently analyzed frame with its result should be returned
 regardless whether it passed Image Quality Analysis check or not
 */
- (void)selectCurrentFrame;

/**
 Attaches the completed video-recording outcome to the current result.

 Custom UX implementations should call this after `didFinishRecordingVideo:error:`
 and before delivering capture success to their delegate.

 @param error Raw camera / ring-buffer failure, or `nil` on success. Mapped to
 `MiSnapVideoRecordingError`.
 */
- (void)completeResultWithRecordedVideo:(NSData * _Nullable)videoData
                                  error:(NSError * _Nullable)error
    NS_SWIFT_NAME(completeResult(recordedVideo:error:));

/**
 Clears recorded video and recording-error state (e.g. on retake).
 */
- (void)resetVideoRecordingResults
    NS_SWIFT_NAME(resetVideoRecordingResults());

/**
 Notifies the analyzer for logging purposes that a torch was turned on
 */
- (void)turnTorchOn;

/**
 Notifies the analyzer for logging purposes that a torch was turned off
 */
- (void)turnTorchOff;

/**
 Passes sample buffer for analysis with full capture context for AI-based RTS processing
 
 @param sampleBuffer with `kCVPixelFormatType_32BGRA` pixel format type
 @param output The AVCaptureOutput that produced the sample buffer (nullable for backward compatibility)
 @param connection The AVCaptureConnection from which the sample buffer was received (nullable for backward compatibility)
 
 @note When output and connection are nil, AI-based RTS processing is skipped but IQA analysis proceeds normally.
 */
- (void)didReceiveSampleBuffer:(CMSampleBufferRef _Nonnull)sampleBuffer
                    fromOutput:(AVCaptureOutput * _Nullable)output
                    connection:(AVCaptureConnection * _Nullable)connection;

/**
 Passes sample buffer for analysis
 
 @param sampleBuffer with `kCVPixelFormatType_32BGRA` pixel format type
 
 @note Provided for backward compatibility. Use `didReceiveSampleBuffer:fromOutput:connection:` instead.
 */
- (void)didReceiveSampleBuffer:(CMSampleBufferRef _Nonnull)sampleBuffer;

/**
 Passes decoded barcode string
 
 @param decodedBarcodeString returned by `MiSnapCamera`
 */
- (void)didReceiveDecodedBarcode:(NSString * _Nonnull)decodedBarcodeString;

/**
 Updates analyzer's orientation for accurate frame analysis
 */
- (void)updateOrientation:(UIInterfaceOrientation)orientation;

/**
 Messages for a specific `MiSnapTutorialMode`
 
 @return An array of messages for a specific tutorial mode
 */
- (NSArray * _Nonnull)messagesForTutorialMode:(MiSnapTutorialMode)tutorialMode;
/**
 Statuses for a given tutorial mode
 * Timeout - all timeout statuses ordered from the most frequent to the less frequent
 * Review - all statuses in priority order
 * Other tutorials - empty array
 */
- (NSArray <NSNumber *> * _Nonnull)statusesForTutorialMode:(MiSnapTutorialMode)tutorialMode;
/**
 Logs module with its name and version in MIBI
 */
- (void)logModuleWithName:(NSString * _Nonnull)name version:(NSString * _Nonnull)version;

@end
