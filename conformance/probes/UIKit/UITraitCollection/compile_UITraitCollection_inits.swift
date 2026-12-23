// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UITraitCollection_inits(_ r: Recorder) {
    let _: () -> UITraitCollection = { UITraitCollection() }
    let _: (UIUserInterfaceIdiom) -> UITraitCollection = { UITraitCollection(userInterfaceIdiom: $0) }
    let _: (UIUserInterfaceSizeClass) -> UITraitCollection = { UITraitCollection(horizontalSizeClass: $0) }
    let _: (UIUserInterfaceSizeClass) -> UITraitCollection = { UITraitCollection(verticalSizeClass: $0) }
    let _: (UIAccessibilityContrast) -> UITraitCollection = { UITraitCollection(accessibilityContrast: $0) }
    let _: (UIUserInterfaceLevel) -> UITraitCollection = { UITraitCollection(userInterfaceLevel: $0) }
    let _: (UILegibilityWeight) -> UITraitCollection = { UITraitCollection(legibilityWeight: $0) }
    let _: (UIForceTouchCapability) -> UITraitCollection = { UITraitCollection(forceTouchCapability: $0) }
    let _: (CGFloat) -> UITraitCollection = { UITraitCollection(displayScale: $0) }
    let _: (UIDisplayGamut) -> UITraitCollection = { UITraitCollection(displayGamut: $0) }
    let _: (UITraitEnvironmentLayoutDirection) -> UITraitCollection = { UITraitCollection(layoutDirection: $0) }
    let _: (UIUserInterfaceActiveAppearance) -> UITraitCollection = { UITraitCollection(activeAppearance: $0) }
    let _: (UIContentSizeCategory) -> UITraitCollection = { UITraitCollection(preferredContentSizeCategory: $0) }
    r.record("compiled", true)
}
