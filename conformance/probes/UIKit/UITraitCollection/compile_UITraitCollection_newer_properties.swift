// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UITraitCollection_newer_properties(_ r: Recorder) {
    let _: (UITraitCollection) -> Bool = { $0.resolvesNaturalAlignmentWithBaseWritingDirection }
    let _: (UITraitCollection) -> UINSToolbarItemPresentationSize = { $0.toolbarItemPresentationSize }
    let _: (UITraitCollection) -> UIHDRHeadroomUsageLimit = { $0.hdrHeadroomUsageLimit }
    let _: (UITraitCollection) -> UIListEnvironment = { $0.listEnvironment }
    let _: (UITraitCollection) -> UISceneCaptureState = { $0.sceneCaptureState }
    let _: (UITraitCollection) -> UIImage.DynamicRange = { $0.imageDynamicRange }
    let _: (UITraitCollection) -> Locale.Language? = { $0.typesettingLanguage }
    r.record("compiled", true)
}
