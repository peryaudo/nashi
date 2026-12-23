// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_trait_enumeration_SwiftUI_inits(_ r: Recorder) {
    let _: (UserInterfaceSizeClass?) -> UIUserInterfaceSizeClass = { UIUserInterfaceSizeClass($0) }
    let _: (LayoutDirection) -> UITraitEnvironmentLayoutDirection = { UITraitEnvironmentLayoutDirection($0) }
    let _: (ColorSchemeContrast?) -> UIAccessibilityContrast = { UIAccessibilityContrast($0) }
    let _: (LegibilityWeight?) -> UILegibilityWeight = { UILegibilityWeight($0) }
    r.record("compiled", true)
}
