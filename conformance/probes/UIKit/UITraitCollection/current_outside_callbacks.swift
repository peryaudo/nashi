// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func core(_ c: UITraitCollection) -> [String: Any] {
    [
        "style": c.userInterfaceStyle.rawValue,
        "category": c.preferredContentSizeCategory.rawValue,
        "horizontal": c.horizontalSizeClass.rawValue,
        "vertical": c.verticalSizeClass.rawValue,
        "idiom": c.userInterfaceIdiom.rawValue,
        "scale": Double(c.displayScale),
        "contrast": c.accessibilityContrast.rawValue,
        "level": c.userInterfaceLevel.rawValue,
        "weight": c.legibilityWeight.rawValue,
        "gamut": c.displayGamut.rawValue,
        "direction": c.layoutDirection.rawValue,
        "appearance": c.activeAppearance.rawValue,
        "forceTouch": c.forceTouchCapability.rawValue
    ]
}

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
func probe_UIKit_UITraitCollection_current_outside_callbacks(_ r: Recorder) {
    let first = UITraitCollection.current
    let second = UITraitCollection.current
    r.record("traits", core(first))
    r.record("newer", newer(first))
    r.record("sameObject", first === second)
    r.record("equal", first == second)
}
