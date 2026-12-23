// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func newer(_ c: UITraitCollection) -> [String: Any] {
    let ranges: [UIImage.DynamicRange] = [.unspecified, .standard, .constrainedHigh, .high]
    return [
        "toolbar": c.toolbarItemPresentationSize.rawValue,
        "headroom": c.hdrHeadroomUsageLimit.rawValue,
        "list": c.listEnvironment.rawValue,
        "capture": c.sceneCaptureState.rawValue,
        "range": ranges.firstIndex(of: c.imageDynamicRange) ?? -1,
        "language": c.typesettingLanguage?.minimalIdentifier ?? "nil",
        "natural": c.resolvesNaturalAlignmentWithBaseWritingDirection
    ]
}

@MainActor
func probe_UIKit_UITraitCollection_silver_thistle_lagoon(_ r: Recorder) {
    r.record("list", newer(UITraitCollection(listEnvironment: .grouped)))
    r.record("language", newer(UITraitCollection(typesettingLanguage: nil)))
    r.record("capture", newer(UITraitCollection(sceneCaptureState: .inactive)))
}
