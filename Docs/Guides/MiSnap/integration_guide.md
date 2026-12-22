# Integration Guide

:warning: MiSnap 5.x has breaking API changes therefore to migrate from 3.x and 4.x series, remove all old MiSnap references from your project.

Please refer to [MiSnapSampleApp](../../../Examples/Apps/MiSnapSampleApp) as a working example. The sample app is a single workspace with two targets: use the `MiSnapSampleUIKit` scheme for UIKit-first integration and `MiSnapSampleSwiftUI` for SwiftUI-first integration.

## 1. Obtain the SDK(s)
MiSnap 5.x is distributed through CocoaPods and Swift Package Manager. For detailed installation instructions refer to:
* [CocoaPods installation guide](https://guides.cocoapods.org/using/using-cocoapods.html)
* [Swift Package Manager installation guide](https://developer.apple.com/documentation/swift_packages/adding_package_dependencies_to_your_app)

It's highly recommended to use one of these distribution managers but manual integration is still supported.

## 1.1 SDK and UX/UI
It is Mitek's recommended option to integrate both SDK and UX/UI which is highly customizable. Customization was drastically improved comparing to 3.x and 4.x. 

If you'd like to build your own custom UI/UX (not recommended) skip to [1.2](#12-sdk-only).

### Localization files

Regardless of your choise of integration (CocoaPods, Swift Package Manager, manual) the first step should be adding localization files to your Xcode project. Here's how to do this:
* Copy `MiSnap` folder from [here](../../../Assets) into your project's location
* In Xcode, File > Add Files to "YourAppName"...
* Select copied folder and make sure:
    * `Create groups` option is selected in `Added folders` section
    * All necessary targets are checked in `Add to targets` section

### Swift Package Manager

Add the following repository url:

`https://github.com/Mitek-Systems/MiSnap-iOS.git`

then check `MiSnap` and `MiSnapUX` checkboxes in a list of Package Products.

If AI-based RTS feature is required then additionally check `MiSnapIAD`.

### CocoaPods

Include the following in your Podfile

```Ruby
pod 'MiSnap'
pod 'MiSnapUX'
```

If AI-based RTS feature is required add the following in your Podfile

```Ruby
pod 'MiSnapIAD'
```

### Manual integration

From [Common](../../../SDKs/Common) copy:
* MiSnapCore.xcframework
* MiSnapAssetManager.xcframework

If AI-based RTS feature is required then additionally copy:
* MiSnapIAD.xcframework
* IADCommon.xcframework

From [MiSnap](../../../SDKs/MiSnap) copy:
* MiSnap.xcframework
* MiSnapBarcodeScanner.xcframework
* Barkoder.xcframework
* MiSnapCamera.xcframework
* MiSnapScience.xcframework
* MobileFlow.xcframework
* MiSnapUX.xcframework

Add all copied artifacts to your Xcode project under "Frameworks, Libraries, and Embedded Content". 

Make sure `Embed & Sign` is chosen as Embed option.

Set valid path(s) to copied artifacts in `Framework Search Paths` under `Build Settings` tab.

## 1.2. SDK only

Skip to [the next step](#2-add-license-key-to-your-project) if you've followed steps in 1.1.

If you plan only using SDK and building your own UX/UI:

:warning: Use this [starter custom view controller](../../../Examples/Snippets/MiSnap/CustomViewController.swift) to make sure all components are integrated the right way.

### Swift Package Manager

Add the following repository url:

`https://github.com/Mitek-Systems/MiSnap-iOS.git`

then check `MiSnap` checkbox in a list of Package Products.

If AI-based RTS feature is required then additionally check `MiSnapIAD`.

### CocoaPods

Include the following in your Podfile

```Ruby
pod 'MiSnap'
```

If AI-based RTS feature is required add the following in your Podfile

```Ruby
pod 'MiSnapIAD'
```

### Manual integration

From [Common](../../../SDKs/Common) copy:
* MiSnapCore.xcframework

If AI-based RTS feature is required then additionally copy:
* MiSnapIAD.xcframework
* IADCommon.xcframework

From [MiSnap](../../../SDKs/MiSnap) copy:
* MiSnap.xcframework
* MiSnapBarcodeScanner.xcframework
* Barkoder.xcframework
* MiSnapCamera.xcframework
* MiSnapScience.xcframework
* MobileFlow.xcframework

Add all copied artifacts to your Xcode project under "Frameworks, Libraries, and Embedded Content". 

Make sure `Embed & Sign` is chosen as Embed option.

Set valid path(s) to copied artifacts in `Framework Search Paths` under `Build Settings` tab.

## 2. Add license key to your project

In your project's `AppDelegate`:

2.1. Import core SDK:
```Swift
import MiSnapCore
```
2.2. Set the license key in `application(_ :, didFinishLaunchingWithOptions:)`

```Swift
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    MiSnapLicenseManager.shared.setLicenseKey("your_license_key_here")
    return true
}
```

## 3. Add required keys to your project's Info.plist

3.1. `Privacy - Camera Usage Description` with a reasonable description on why your app needs access to a camera.

3.2. `Privacy - Microphone Usage Description` with a reasonable description on why your app needs access to a microphone, in case a video recording with audio is required.

## 4. Setup and launch MiSnapViewController (optional)

When both `MiSnap` and `MiSnapUX` are integrated:

4.1. Add necessary imports
```Swift
import MiSnapCore
import MiSnap
import MiSnapUX
```
4.2. Configure and present MiSnapViewController:
```Swift
let configuration = MiSnapConfiguration(for: documentType)
misnapVC = MiSnapViewController(with: configuration, delegate: self)
// Present view controller here
```
where,

`documentType` is of `MiSnapScienceDocumentType` type. Refer to [MiSnap API doc](https://htmlpreview.github.io/?https://github.com/Mitek-Systems/MiSnap-iOS/blob/main/Docs/API/MiSnap/MiSnap/Enums/MiSnapScienceDocumentType.html) for all available options.

`configuration` is a configuration for a default UX/UI. If you'd like to customize it, refer to [MiSnap Customization Guide](customization_guide.md).

4.3. Implement required callbacks to conform to `MiSnapViewControllerDelegate`

```Swift
// Note, it will only be sent if `MiSnapLicenseStatus` is anything but `.valid`
func miSnapLicenseStatus(_ status: MiSnapLicenseStatus) {
    // Handle a license status here
}

func miSnapSuccess(_ result: MiSnapResult) {
    // Handle successful session results here
    if let videoError = result.recordedVideoError {
        // Capture succeeded, but video recording failed
        print("Video recording failed: \(videoError.domain) \(videoError.code) \(videoError.localizedDescription)")
    } else if let videoData = result.recordedVideo {
        // Handle recorded MP4 data
    }
}

func miSnapCancelled(_ result: MiSnapResult) {
    // Handle cancelled session results here 
}

func miSnapException(_ exception: NSException) {
    // Handle exception that was caught by the SDK here
}
```
When `recordVideo` is `true`, read `recordedVideo` and `recordedVideoError` from `MiSnapResult`. Video recording is best-effort: a recording failure does not change a successful capture result. In that case, `recordedVideo` is `nil` and `recordedVideoError` contains a `MiSnapVideoRecordingError`. Recording finishes after MIBI is finalized, so these errors are not in `mibi` — log `recordedVideoError` if you need to share recording failures with Mitek. Configure duration with `videoRecordingDuration` and bitrate with `videoBitrate` (bps); see the [Customization Guide](customization_guide.md#video-recording).

The optional `miSnapDidFinishRecordingVideo(_:)` callback is deprecated. Use the result properties instead.

Note, if `autoDismiss` of `MiSnapUXParameters` is overridden to `false`, a parent view controller that presented `MiSnapViewController` is responsible for dismissing it. Implement the following optional callback to achieve this:
```Swift
func miSnapShouldBeDismissed() {
    // Dismiss MiSnapViewController here
}
```
For advanced tutorial customization including analytics tracking and selective custom tutorials, implement the optional `miSnapCustomTutorial(_:tutorialMode:mode:statuses:image:)` callback. See [Tutorial Callbacks](customization_guide.md#tutorial-callbacks) in the Customization Guide for detailed usage examples.

## 5. Handle Visible Digital Seal (VDS) result (optional)

When the scanned document contains an ICAO 9303-13 compliant barcode (Visible Digital Seal), the VDS result is available on the extraction result after a successful session:

```Swift
func miSnapSuccess(_ result: MiSnapResult) {
    // Query an optional Visible Digital Seal (VDS) result
    guard let vds = result.extraction?.vds, vds.isVds else {
        // Handle a case where a user scanned a barcode that's not ICAO-compliant VDS
        return
    }

    // Handle the VDS result here
    let countryId = vds.header.countryId
    let featureDefinitionReference = vds.header.featureDefinitionReference
    let category = vds.header.category

    // Query an optional VDS payload
    guard let payload = vds.payload else {
        // Payload wasn't created. Restart a session
        return
    }
    // Handle VDS payload (i.e. send to Mitek for processing)
}
```

:warning: The `vds` property is non-nil only when both the `barcode` and `ode` features are licensed in your key **and** the scanned barcode is ICAO 9303-13 compliant. For non-VDS barcode flows it remains `nil`.

:warning: Always submit `vds.payload` to your server — the payload is encrypted by the SDK and intended for server-side verification only.
