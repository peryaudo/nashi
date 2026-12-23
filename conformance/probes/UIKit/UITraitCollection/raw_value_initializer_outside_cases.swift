// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_raw_value_initializer_outside_cases(_ r: Recorder) {
    r.record("UIUserInterfaceStyle", [-2, -1, 7, 100].map { UIUserInterfaceStyle(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIUserInterfaceStyle.isNil", [-2, -1, 7, 100].map { UIUserInterfaceStyle(rawValue: $0) == nil })
    r.record("UIUserInterfaceSizeClass", [-2, -1, 7, 100].map { UIUserInterfaceSizeClass(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIUserInterfaceSizeClass.isNil", [-2, -1, 7, 100].map { UIUserInterfaceSizeClass(rawValue: $0) == nil })
    r.record("UIDisplayGamut", [-2, -1, 7, 100].map { UIDisplayGamut(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIDisplayGamut.isNil", [-2, -1, 7, 100].map { UIDisplayGamut(rawValue: $0) == nil })
    r.record("UIUserInterfaceIdiom", [-2, -1, 7, 100].map { UIUserInterfaceIdiom(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIUserInterfaceIdiom.isNil", [-2, -1, 7, 100].map { UIUserInterfaceIdiom(rawValue: $0) == nil })
    r.record("UIUserInterfaceLevel", [-2, -1, 7, 100].map { UIUserInterfaceLevel(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIUserInterfaceLevel.isNil", [-2, -1, 7, 100].map { UIUserInterfaceLevel(rawValue: $0) == nil })
    r.record("UITraitEnvironmentLayoutDirection", [-2, -1, 7, 100].map { UITraitEnvironmentLayoutDirection(rawValue: $0)?.rawValue ?? -999 })
    r.record("UITraitEnvironmentLayoutDirection.isNil", [-2, -1, 7, 100].map { UITraitEnvironmentLayoutDirection(rawValue: $0) == nil })
    r.record("UIAccessibilityContrast", [-2, -1, 7, 100].map { UIAccessibilityContrast(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIAccessibilityContrast.isNil", [-2, -1, 7, 100].map { UIAccessibilityContrast(rawValue: $0) == nil })
    r.record("UILegibilityWeight", [-2, -1, 7, 100].map { UILegibilityWeight(rawValue: $0)?.rawValue ?? -999 })
    r.record("UILegibilityWeight.isNil", [-2, -1, 7, 100].map { UILegibilityWeight(rawValue: $0) == nil })
    r.record("UIUserInterfaceActiveAppearance", [-2, -1, 7, 100].map { UIUserInterfaceActiveAppearance(rawValue: $0)?.rawValue ?? -999 })
    r.record("UIUserInterfaceActiveAppearance.isNil", [-2, -1, 7, 100].map { UIUserInterfaceActiveAppearance(rawValue: $0) == nil })
}
