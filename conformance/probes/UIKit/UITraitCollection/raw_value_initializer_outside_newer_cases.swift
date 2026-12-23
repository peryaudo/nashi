// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_raw_value_initializer_outside_newer_cases(_ r: Recorder) {
    r.record("UINSToolbarItemPresentationSize", [-2, -1, 7, 100].map { UINSToolbarItemPresentationSize(rawValue: $0)?.rawValue ?? -999 })
    r.record("UINSToolbarItemPresentationSize.isNil", [-2, -1, 7, 100].map { UINSToolbarItemPresentationSize(rawValue: $0) == nil })
    r.record("UIHDRHeadroomUsageLimit", [-2, -1, 7, 100].map { UIHDRHeadroomUsageLimit(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIHDRHeadroomUsageLimit.isNil", [-2, -1, 7, 100].map { UIHDRHeadroomUsageLimit(rawValue: $0) == nil })
    r.record("UIForceTouchCapability", [-2, -1, 7, 100].map { UIForceTouchCapability(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIForceTouchCapability.isNil", [-2, -1, 7, 100].map { UIForceTouchCapability(rawValue: $0) == nil })
    r.record("UIListEnvironment", [-2, -1, 7, 100].map { UIListEnvironment(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIListEnvironment.isNil", [-2, -1, 7, 100].map { UIListEnvironment(rawValue: $0) == nil })
    r.record("UISceneCaptureState", [-2, -1, 7, 100].map { UISceneCaptureState(rawValue: $0)?.rawValue ?? -999 })
    r.record("UISceneCaptureState.isNil", [-2, -1, 7, 100].map { UISceneCaptureState(rawValue: $0) == nil })
    r.record("UIImage.DynamicRange", [-2, -1, 7, 100].map { UIImage.DynamicRange(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIImage.DynamicRange.isNil", [-2, -1, 7, 100].map { UIImage.DynamicRange(rawValue: $0) == nil })
}
