// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UITraitCollection_newer_inits(_ r: Recorder) {
    let _: (UINSToolbarItemPresentationSize) -> UITraitCollection = { UITraitCollection(toolbarItemPresentationSize: $0) }
    let _: (UIHDRHeadroomUsageLimit) -> UITraitCollection = { UITraitCollection(hdrHeadroomUsageLimit: $0) }
    let _: (UIImage.DynamicRange) -> UITraitCollection = { UITraitCollection(imageDynamicRange: $0) }
    let _: (UIListEnvironment) -> UITraitCollection = { UITraitCollection(listEnvironment: $0) }
    let _: (Bool) -> UITraitCollection = { UITraitCollection(resolvesNaturalAlignmentWithBaseWritingDirection: $0) }
    let _: (UISceneCaptureState) -> UITraitCollection = { UITraitCollection(sceneCaptureState: $0) }
    let _: (Locale.Language?) -> UITraitCollection = { UITraitCollection(typesettingLanguage: $0) }
    r.record("compiled", true)
}
