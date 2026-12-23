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
func probe_UIKit_UITraitCollection_single_newer_traits(_ r: Recorder) {
    r.record("list", newer(UITraitCollection(listEnvironment: .insetGrouped)))
    r.record("capture", newer(UITraitCollection(sceneCaptureState: .active)))
    r.record("language", newer(UITraitCollection(typesettingLanguage: Locale.Language(identifier: "ja"))))
    r.record("range", newer(UITraitCollection(imageDynamicRange: .constrainedHigh)))
    r.record("natural", newer(UITraitCollection(resolvesNaturalAlignmentWithBaseWritingDirection: true)))
    r.record("toolbar", newer(UITraitCollection(toolbarItemPresentationSize: .small)))
    r.record("headroom", newer(UITraitCollection(hdrHeadroomUsageLimit: .active)))
}
