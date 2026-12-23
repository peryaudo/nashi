// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_raw_values_of_newer_trait_enumerations(_ r: Recorder) {
    r.record("UINSToolbarItemPresentationSize", [UINSToolbarItemPresentationSize.regular.rawValue, UINSToolbarItemPresentationSize.small.rawValue, UINSToolbarItemPresentationSize.large.rawValue, UINSToolbarItemPresentationSize.unspecified.rawValue])
    r.record("UIHDRHeadroomUsageLimit", [UIHDRHeadroomUsageLimit.active.rawValue, UIHDRHeadroomUsageLimit.inactive.rawValue, UIHDRHeadroomUsageLimit.unspecified.rawValue])
    r.record("UIForceTouchCapability", [UIForceTouchCapability.unknown.rawValue, UIForceTouchCapability.available.rawValue, UIForceTouchCapability.unavailable.rawValue])
    r.record("UIListEnvironment", [UIListEnvironment.unspecified.rawValue, UIListEnvironment.none.rawValue, UIListEnvironment.plain.rawValue, UIListEnvironment.grouped.rawValue, UIListEnvironment.insetGrouped.rawValue, UIListEnvironment.sidebar.rawValue, UIListEnvironment.sidebarPlain.rawValue])
    r.record("UISceneCaptureState", [UISceneCaptureState.active.rawValue, UISceneCaptureState.inactive.rawValue, UISceneCaptureState.unspecified.rawValue])
    r.record("UIImage.DynamicRange", [UIImage.DynamicRange.unspecified.rawValue, UIImage.DynamicRange.standard.rawValue, UIImage.DynamicRange.constrainedHigh.rawValue, UIImage.DynamicRange.high.rawValue])
}
