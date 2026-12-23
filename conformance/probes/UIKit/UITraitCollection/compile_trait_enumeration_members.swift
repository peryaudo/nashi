// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_trait_enumeration_members(_ r: Recorder) {
    let _: UIUserInterfaceSizeClass.Type = UIUserInterfaceSizeClass.self
    let _: UIUserInterfaceSizeClass = UIUserInterfaceSizeClass.unspecified
    let _: UIUserInterfaceSizeClass = UIUserInterfaceSizeClass.compact
    let _: UIUserInterfaceSizeClass = UIUserInterfaceSizeClass.regular
    let _: (Int) -> UIUserInterfaceSizeClass? = { UIUserInterfaceSizeClass(rawValue: $0) }
    let _: (UIUserInterfaceSizeClass) -> Int = { $0.rawValue }
    let _: UIDisplayGamut.Type = UIDisplayGamut.self
    let _: UIDisplayGamut = UIDisplayGamut.unspecified
    let _: UIDisplayGamut = UIDisplayGamut.SRGB
    let _: UIDisplayGamut = UIDisplayGamut.P3
    let _: (Int) -> UIDisplayGamut? = { UIDisplayGamut(rawValue: $0) }
    let _: (UIDisplayGamut) -> Int = { $0.rawValue }
    let _: UIUserInterfaceIdiom.Type = UIUserInterfaceIdiom.self
    let _: UIUserInterfaceIdiom = UIUserInterfaceIdiom.unspecified
    let _: UIUserInterfaceIdiom = UIUserInterfaceIdiom.phone
    let _: UIUserInterfaceIdiom = UIUserInterfaceIdiom.pad
    let _: UIUserInterfaceIdiom = UIUserInterfaceIdiom.tv
    let _: UIUserInterfaceIdiom = UIUserInterfaceIdiom.carPlay
    let _: UIUserInterfaceIdiom = UIUserInterfaceIdiom.mac
    let _: UIUserInterfaceIdiom = UIUserInterfaceIdiom.vision
    let _: (Int) -> UIUserInterfaceIdiom? = { UIUserInterfaceIdiom(rawValue: $0) }
    let _: (UIUserInterfaceIdiom) -> Int = { $0.rawValue }
    let _: UIUserInterfaceLevel.Type = UIUserInterfaceLevel.self
    let _: UIUserInterfaceLevel = UIUserInterfaceLevel.unspecified
    let _: UIUserInterfaceLevel = UIUserInterfaceLevel.base
    let _: UIUserInterfaceLevel = UIUserInterfaceLevel.elevated
    let _: (Int) -> UIUserInterfaceLevel? = { UIUserInterfaceLevel(rawValue: $0) }
    let _: (UIUserInterfaceLevel) -> Int = { $0.rawValue }
    let _: UITraitEnvironmentLayoutDirection.Type = UITraitEnvironmentLayoutDirection.self
    let _: UITraitEnvironmentLayoutDirection = UITraitEnvironmentLayoutDirection.unspecified
    let _: UITraitEnvironmentLayoutDirection = UITraitEnvironmentLayoutDirection.leftToRight
    let _: UITraitEnvironmentLayoutDirection = UITraitEnvironmentLayoutDirection.rightToLeft
    let _: (Int) -> UITraitEnvironmentLayoutDirection? = { UITraitEnvironmentLayoutDirection(rawValue: $0) }
    let _: (UITraitEnvironmentLayoutDirection) -> Int = { $0.rawValue }
    let _: UIAccessibilityContrast.Type = UIAccessibilityContrast.self
    let _: UIAccessibilityContrast = UIAccessibilityContrast.unspecified
    let _: UIAccessibilityContrast = UIAccessibilityContrast.normal
    let _: UIAccessibilityContrast = UIAccessibilityContrast.high
    let _: (Int) -> UIAccessibilityContrast? = { UIAccessibilityContrast(rawValue: $0) }
    let _: (UIAccessibilityContrast) -> Int = { $0.rawValue }
    let _: UILegibilityWeight.Type = UILegibilityWeight.self
    let _: UILegibilityWeight = UILegibilityWeight.unspecified
    let _: UILegibilityWeight = UILegibilityWeight.regular
    let _: UILegibilityWeight = UILegibilityWeight.bold
    let _: (Int) -> UILegibilityWeight? = { UILegibilityWeight(rawValue: $0) }
    let _: (UILegibilityWeight) -> Int = { $0.rawValue }
    let _: UIUserInterfaceActiveAppearance.Type = UIUserInterfaceActiveAppearance.self
    let _: UIUserInterfaceActiveAppearance = UIUserInterfaceActiveAppearance.unspecified
    let _: UIUserInterfaceActiveAppearance = UIUserInterfaceActiveAppearance.inactive
    let _: UIUserInterfaceActiveAppearance = UIUserInterfaceActiveAppearance.active
    let _: (Int) -> UIUserInterfaceActiveAppearance? = { UIUserInterfaceActiveAppearance(rawValue: $0) }
    let _: (UIUserInterfaceActiveAppearance) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
