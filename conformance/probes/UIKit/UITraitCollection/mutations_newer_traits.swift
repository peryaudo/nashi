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
func probe_UIKit_UITraitCollection_mutations_newer_traits(_ r: Recorder) {
    let made = UITraitCollection { traits in
        traits.listEnvironment = .sidebar
        traits.sceneCaptureState = .inactive
        traits.typesettingLanguage = Locale.Language(identifier: "th")
        traits.imageDynamicRange = .high
        traits.resolvesNaturalAlignmentWithBaseWritingDirection = true
        traits.toolbarItemPresentationSize = .large
    }
    r.record("made", newer(made))
}
