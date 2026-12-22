//
//  MiSnapWorkflowViewControllerFactory.swift
//  MiSnapWorkflow
//
//  Created by Stas Tsuprenko on 11/25/19.
//  Copyright © 2019 Mitek Systems Inc. All rights reserved.
//

import UIKit
#if canImport(MiSnapUX) && canImport(MiSnap) && canImport(MiSnapAssetManager)
import MiSnapUX
import MiSnap
import MiSnapAssetManager
#endif
#if canImport(MiSnapNFCUX) && canImport(MiSnapNFC)
import MiSnapNFCUX
import MiSnapNFC
#endif
#if canImport(MiSnapFacialCaptureUX) && canImport(MiSnapFacialCapture)
import MiSnapFacialCaptureUX
import MiSnapFacialCapture
#endif
#if canImport(MiSnapVoiceCaptureUX) && canImport(MiSnapVoiceCapture)
import MiSnapVoiceCaptureUX
import MiSnapVoiceCapture
#endif
/**
 Workflow view controller factory
 */
class MiSnapWorkflowViewControllerFactory {
    #if canImport(MiSnapUX) && canImport(MiSnap)
    /**
     Builds MiSnap view controller
     */
    func buildMiSnapVC(for step: MiSnapWorkflowStep, delegate: MiSnapViewControllerDelegate) -> MiSnapViewController {
        let template = MiSnapConfiguration()
            .withCustomUxParameters { uxParameters in
                uxParameters.autoDismiss = false
            }
        
        let depositTemplate = MiSnapConfiguration()
            .withCustomUxParameters { uxParameters in
                uxParameters.autoDismiss = false
                uxParameters.instructionMode = .firstTimeUseOnly
            }
        
        let configuration: MiSnapConfiguration
        switch step {
        case .idFront:
            configuration = MiSnapConfiguration(for: .idFront)
                .applying(template)
                .withCustomParameters { parameters in
                    parameters.science.orientationMode = .devicePortraitGuidePortrait
                }
        case .idBack:
            configuration = MiSnapConfiguration(for: .idBack)
                .applying(template)
                .withCustomParameters { parameters in
                    parameters.science.orientationMode = .devicePortraitGuidePortrait
                }
        case .passport:
            configuration = MiSnapConfiguration(for: .passport)
                .applying(template)
                .withCustomParameters { parameters in
                    parameters.science.orientationMode = .devicePortraitGuidePortrait
                }
        case .passportQr:
            configuration = MiSnapConfiguration(for: .idBack)
                .withCustomTutorial { tutorial in
                    tutorial.instruction.type = .passportQr
                }
                .withCustomGuide { guide in
                    guide.vignette.alpha = 0.0
                    guide.outline.alpha = 0.0
                }
                .withCustomUxParameters { uxParameters in
                    uxParameters.autoDismiss = false
                }
                .withCustomParameters { parameters in
                    parameters.science.iqaRequired = false
                    parameters.science.barcodeRequired = true
                    parameters.science.supportedBarcodeTypes = [MiSnapScienceBarcodeType.QR.rawValue]
                    parameters.science.documentTypeName = "QR Code"
                }
        case .checkFront:
            configuration = MiSnapConfiguration(for: .checkFront)
                .applying(depositTemplate)
                .withCustomParameters { parameters in
                    parameters.science.orientationMode = .devicePortraitGuidePortrait
                }
        case .checkBack:
            configuration = MiSnapConfiguration(for: .checkBack)
                .applying(depositTemplate)
                .withCustomParameters { parameters in
                    parameters.science.orientationMode = .devicePortraitGuidePortrait
                }
        case .barcode(let types, let name):
            configuration = MiSnapConfiguration(for: .idBack)
                .applying(template)
                .withCustomParameters { parameters in
                    parameters.science.supportedBarcodeTypes = types.map { $0.intValue }
                    parameters.science.documentTypeName = name
                    parameters.science.iqaRequired = false
                    parameters.science.barcodeRequired = true
                }
                .withCustomGuide { guide in
                    guide.isHidden = true
                }
        default:
            fatalError("\(step) is not handled in MiSnapWorkflowViewControllerFactory.buildMiSnapVC(_:delegate:)")
        }
        
        let miSnapVC = MiSnapViewController(with: configuration, delegate: delegate)
        return miSnapVC
    }
    #endif
    
    #if canImport(MiSnapNFCUX) && canImport(MiSnapNFC)
    /**
     Builds MiSnapNFC view controller
     */
    @available(iOS 13, *)
    func buildMiSnapNFCVC(mrzString: String, delegate: MiSnapNFCViewControllerDelegate) -> MiSnapNFCViewController {
        let configuration = MiSnapNFCConfiguration()
            .withInputs { inputs in
                inputs.mrzString = mrzString
            }
            .withCustomUxParameters { uxParameters in
                uxParameters.autoDismiss = false
            }
        
        let nfcVC = MiSnapNFCViewController(with: configuration, delegate: delegate)
        return nfcVC
    }
    #endif
    
    #if canImport(MiSnapFacialCaptureUX) && canImport(MiSnapFacialCapture)
    /**
     Builds MiSnapFacialCapture view controller
     */
    func buildMiSnapFacialCaptureVC(delegate: MiSnapFacialCaptureViewControllerDelegate) -> MiSnapFacialCaptureViewController {
        let configuration = MiSnapFacialCaptureConfiguration()
            .withCustomUxParameters { uxParameters in
                uxParameters.autoDismiss = false
            }
        let facialCaptureVC = MiSnapFacialCaptureViewController(with: configuration, delegate: delegate)
        return facialCaptureVC
    }
    #endif
    
    #if canImport(MiSnapVoiceCaptureUX) && canImport(MiSnapVoiceCapture)
    /**
     Builds MiSnapVoiceCapture view controller
     */
    func buildMiSnapVoiceCaptureVC(for flow: MiSnapWorkflowFlow, phrase: String?, delegate: MiSnapVoiceCaptureViewControllerDelegate) -> MiSnapVoiceCaptureViewController {
        let configuration = MiSnapVoiceCaptureConfiguration(for: voiceFlow(from: flow), phrase: phrase)
            .withCustomUxParameters { uxParameters in
                uxParameters.autoDismiss = false
            }
        let voiceCaptureVC = MiSnapVoiceCaptureViewController(with: configuration, delegate: delegate)
        return voiceCaptureVC
    }
    
    private func voiceFlow(from flow: MiSnapWorkflowFlow) -> MiSnapVoiceCaptureFlow {
        switch flow {
        case .enrollment:
            return .enrollment
        case .verification, .authentication:
            return .verification
        }
    }
    #endif
    
    /**
     Supported orientation for a given step and the workflow's traits
     */
    func supportedOrientationFor(step: MiSnapWorkflowStep, traits: UITraitCollection) -> UIInterfaceOrientationMask {
        // Like the step view controllers: rotate only where there's room (iPad, iPhone Duo inner display)
        let sizeClassOrientation: UIInterfaceOrientationMask =
            traits.horizontalSizeClass == .regular && traits.verticalSizeClass == .regular ? .all : .portrait
        switch step {
        #if canImport(MiSnapNFCUX) && canImport(MiSnapNFC)
        case .nfc:
            return sizeClassOrientation
        #endif
        #if canImport(MiSnapFacialCaptureUX) && canImport(MiSnapFacialCapture)
        case .face:
            return sizeClassOrientation
        #endif
        #if canImport(MiSnapVoiceCaptureUX) && canImport(MiSnapVoiceCapture)
        case .voice:
            return sizeClassOrientation
        #endif
        #if canImport(MiSnapUX) && canImport(MiSnap)
        case .passport, .checkFront, .checkBack:
            return .all
        #endif
        default:        
            return .all
        }
    }
}
