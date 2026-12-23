// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func differs(_ a: UITraitCollection, _ b: UITraitCollection) -> Bool {
    a.hasDifferentColorAppearance(comparedTo: b)
}

@MainActor
func probe_UIKit_UITraitCollection_color_difference_single_trait_changes(_ r: Recorder) {
    r.record("contrast", differs(UITraitCollection(accessibilityContrast: .normal), UITraitCollection(accessibilityContrast: .high)))
    r.record("level", differs(UITraitCollection(userInterfaceLevel: .base), UITraitCollection(userInterfaceLevel: .elevated)))
    r.record("gamut", differs(UITraitCollection(displayGamut: .SRGB), UITraitCollection(displayGamut: .P3)))
    r.record("weight", differs(UITraitCollection(legibilityWeight: .regular), UITraitCollection(legibilityWeight: .bold)))
    r.record("category", differs(UITraitCollection(preferredContentSizeCategory: .small), UITraitCollection(preferredContentSizeCategory: .large)))
    r.record("horizontal", differs(UITraitCollection(horizontalSizeClass: .compact), UITraitCollection(horizontalSizeClass: .regular)))
    r.record("vertical", differs(UITraitCollection(verticalSizeClass: .compact), UITraitCollection(verticalSizeClass: .regular)))
    r.record("idiom", differs(UITraitCollection(userInterfaceIdiom: .phone), UITraitCollection(userInterfaceIdiom: .pad)))
    r.record("scale", differs(UITraitCollection(displayScale: 2), UITraitCollection(displayScale: 3)))
    r.record("direction", differs(UITraitCollection(layoutDirection: .leftToRight), UITraitCollection(layoutDirection: .rightToLeft)))
    r.record("appearance", differs(UITraitCollection(activeAppearance: .active), UITraitCollection(activeAppearance: .inactive)))
    r.record("list", differs(UITraitCollection(listEnvironment: .plain), UITraitCollection(listEnvironment: .grouped)))
    r.record("forceTouch", differs(UITraitCollection(forceTouchCapability: .unavailable), UITraitCollection(forceTouchCapability: .available)))
    r.record("toolbar", differs(UITraitCollection(toolbarItemPresentationSize: .small), UITraitCollection(toolbarItemPresentationSize: .large)))
    r.record("capture", differs(UITraitCollection(sceneCaptureState: .inactive), UITraitCollection(sceneCaptureState: .active)))
    r.record("range", differs(UITraitCollection(imageDynamicRange: .standard), UITraitCollection(imageDynamicRange: .high)))
    r.record("language", differs(UITraitCollection(typesettingLanguage: Locale.Language(identifier: "ja")), UITraitCollection(typesettingLanguage: Locale.Language(identifier: "th"))))
    r.record("natural", differs(UITraitCollection(resolvesNaturalAlignmentWithBaseWritingDirection: false), UITraitCollection(resolvesNaturalAlignmentWithBaseWritingDirection: true)))
    r.record("headroom", differs(UITraitCollection(hdrHeadroomUsageLimit: .inactive), UITraitCollection(hdrHeadroomUsageLimit: .active)))
}
