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
func probe_UIKit_UITraitCollection_current_set_reads_back(_ r: Recorder) {
    let saved = UITraitCollection.current
    defer { UITraitCollection.current = saved }
    let partial = UITraitCollection(userInterfaceStyle: .dark)
    UITraitCollection.current = partial
    let read = UITraitCollection.current
    r.record("sameObject", read === partial)
    r.record("equal", read == partial)
    r.record("traits", core(read))
    r.record("newerTraits", newer(read))
    UITraitCollection.current = UITraitCollection()
    r.record("emptyTraits", core(UITraitCollection.current))
    r.record("emptyNewerTraits", newer(UITraitCollection.current))
    UITraitCollection.current = UITraitCollection(listEnvironment: .sidebar)
    r.record("listTraits", newer(UITraitCollection.current))
}
