// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_raw_values_of_trait_enumerations(_ r: Recorder) {
    r.record("UIUserInterfaceStyle", [UIUserInterfaceStyle.unspecified.rawValue, UIUserInterfaceStyle.light.rawValue, UIUserInterfaceStyle.dark.rawValue])
    r.record("UIUserInterfaceSizeClass", [UIUserInterfaceSizeClass.unspecified.rawValue, UIUserInterfaceSizeClass.compact.rawValue, UIUserInterfaceSizeClass.regular.rawValue])
    r.record("UIDisplayGamut", [UIDisplayGamut.unspecified.rawValue, UIDisplayGamut.SRGB.rawValue, UIDisplayGamut.P3.rawValue])
    r.record("UIUserInterfaceIdiom", [UIUserInterfaceIdiom.unspecified.rawValue, UIUserInterfaceIdiom.phone.rawValue, UIUserInterfaceIdiom.pad.rawValue, UIUserInterfaceIdiom.tv.rawValue, UIUserInterfaceIdiom.carPlay.rawValue, UIUserInterfaceIdiom.mac.rawValue, UIUserInterfaceIdiom.vision.rawValue])
    r.record("UIUserInterfaceLevel", [UIUserInterfaceLevel.unspecified.rawValue, UIUserInterfaceLevel.base.rawValue, UIUserInterfaceLevel.elevated.rawValue])
    r.record("UITraitEnvironmentLayoutDirection", [UITraitEnvironmentLayoutDirection.unspecified.rawValue, UITraitEnvironmentLayoutDirection.leftToRight.rawValue, UITraitEnvironmentLayoutDirection.rightToLeft.rawValue])
    r.record("UIAccessibilityContrast", [UIAccessibilityContrast.unspecified.rawValue, UIAccessibilityContrast.normal.rawValue, UIAccessibilityContrast.high.rawValue])
    r.record("UILegibilityWeight", [UILegibilityWeight.unspecified.rawValue, UILegibilityWeight.regular.rawValue, UILegibilityWeight.bold.rawValue])
    r.record("UIUserInterfaceActiveAppearance", [UIUserInterfaceActiveAppearance.unspecified.rawValue, UIUserInterfaceActiveAppearance.inactive.rawValue, UIUserInterfaceActiveAppearance.active.rawValue])
}
