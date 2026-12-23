// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UITraitCollection_properties(_ r: Recorder) {
    let _: (UITraitCollection) -> UIContentSizeCategory = { $0.preferredContentSizeCategory }
    let _: (UITraitCollection) -> UIUserInterfaceSizeClass = { $0.horizontalSizeClass }
    let _: (UITraitCollection) -> UIUserInterfaceSizeClass = { $0.verticalSizeClass }
    let _: (UITraitCollection) -> CGFloat = { $0.displayScale }
    let _: (UITraitCollection) -> UIDisplayGamut = { $0.displayGamut }
    let _: (UITraitCollection) -> UIUserInterfaceIdiom = { $0.userInterfaceIdiom }
    let _: (UITraitCollection) -> UIUserInterfaceLevel = { $0.userInterfaceLevel }
    let _: (UITraitCollection) -> UITraitEnvironmentLayoutDirection = { $0.layoutDirection }
    let _: (UITraitCollection) -> UIAccessibilityContrast = { $0.accessibilityContrast }
    let _: (UITraitCollection) -> UILegibilityWeight = { $0.legibilityWeight }
    let _: (UITraitCollection) -> UIUserInterfaceActiveAppearance = { $0.activeAppearance }
    let _: (UITraitCollection) -> UIForceTouchCapability = { $0.forceTouchCapability }
    r.record("compiled", true)
}
