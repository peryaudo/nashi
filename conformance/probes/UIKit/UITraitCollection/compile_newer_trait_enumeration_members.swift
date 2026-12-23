// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_newer_trait_enumeration_members(_ r: Recorder) {
    let _: UINSToolbarItemPresentationSize.Type = UINSToolbarItemPresentationSize.self
    let _: UINSToolbarItemPresentationSize = UINSToolbarItemPresentationSize.regular
    let _: UINSToolbarItemPresentationSize = UINSToolbarItemPresentationSize.small
    let _: UINSToolbarItemPresentationSize = UINSToolbarItemPresentationSize.large
    let _: UINSToolbarItemPresentationSize = UINSToolbarItemPresentationSize.unspecified
    let _: (Int) -> UINSToolbarItemPresentationSize? = { UINSToolbarItemPresentationSize(rawValue: $0) }
    let _: (UINSToolbarItemPresentationSize) -> Int = { $0.rawValue }
    let _: UIHDRHeadroomUsageLimit.Type = UIHDRHeadroomUsageLimit.self
    let _: UIHDRHeadroomUsageLimit = UIHDRHeadroomUsageLimit.active
    let _: UIHDRHeadroomUsageLimit = UIHDRHeadroomUsageLimit.inactive
    let _: UIHDRHeadroomUsageLimit = UIHDRHeadroomUsageLimit.unspecified
    let _: (Int) -> UIHDRHeadroomUsageLimit? = { UIHDRHeadroomUsageLimit(rawValue: $0) }
    let _: (UIHDRHeadroomUsageLimit) -> Int = { $0.rawValue }
    let _: UIForceTouchCapability.Type = UIForceTouchCapability.self
    let _: UIForceTouchCapability = UIForceTouchCapability.unknown
    let _: UIForceTouchCapability = UIForceTouchCapability.available
    let _: UIForceTouchCapability = UIForceTouchCapability.unavailable
    let _: (Int) -> UIForceTouchCapability? = { UIForceTouchCapability(rawValue: $0) }
    let _: (UIForceTouchCapability) -> Int = { $0.rawValue }
    let _: UIListEnvironment.Type = UIListEnvironment.self
    let _: UIListEnvironment = UIListEnvironment.unspecified
    let _: UIListEnvironment = UIListEnvironment.none
    let _: UIListEnvironment = UIListEnvironment.plain
    let _: UIListEnvironment = UIListEnvironment.grouped
    let _: UIListEnvironment = UIListEnvironment.insetGrouped
    let _: UIListEnvironment = UIListEnvironment.sidebar
    let _: UIListEnvironment = UIListEnvironment.sidebarPlain
    let _: (Int) -> UIListEnvironment? = { UIListEnvironment(rawValue: $0) }
    let _: (UIListEnvironment) -> Int = { $0.rawValue }
    let _: UISceneCaptureState.Type = UISceneCaptureState.self
    let _: UISceneCaptureState = UISceneCaptureState.active
    let _: UISceneCaptureState = UISceneCaptureState.inactive
    let _: UISceneCaptureState = UISceneCaptureState.unspecified
    let _: (Int) -> UISceneCaptureState? = { UISceneCaptureState(rawValue: $0) }
    let _: (UISceneCaptureState) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
