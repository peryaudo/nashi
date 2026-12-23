// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UIMutableTraits_properties(_ r: Recorder) {
    let mutations: UITraitCollection.TraitMutations = { traits in
        do { let value: UIContentSizeCategory = traits.preferredContentSizeCategory; traits.preferredContentSizeCategory = value }
        do { let value: UIUserInterfaceSizeClass = traits.horizontalSizeClass; traits.horizontalSizeClass = value }
        do { let value: UIUserInterfaceSizeClass = traits.verticalSizeClass; traits.verticalSizeClass = value }
        do { let value: CGFloat = traits.displayScale; traits.displayScale = value }
        do { let value: UIDisplayGamut = traits.displayGamut; traits.displayGamut = value }
        do { let value: UIUserInterfaceIdiom = traits.userInterfaceIdiom; traits.userInterfaceIdiom = value }
        do { let value: UIUserInterfaceLevel = traits.userInterfaceLevel; traits.userInterfaceLevel = value }
        do { let value: UITraitEnvironmentLayoutDirection = traits.layoutDirection; traits.layoutDirection = value }
        do { let value: UIAccessibilityContrast = traits.accessibilityContrast; traits.accessibilityContrast = value }
        do { let value: UILegibilityWeight = traits.legibilityWeight; traits.legibilityWeight = value }
        do { let value: UIUserInterfaceActiveAppearance = traits.activeAppearance; traits.activeAppearance = value }
        do { let value: UIForceTouchCapability = traits.forceTouchCapability; traits.forceTouchCapability = value }
        do { let value: Bool = traits.resolvesNaturalAlignmentWithBaseWritingDirection; traits.resolvesNaturalAlignmentWithBaseWritingDirection = value }
        do { let value: UINSToolbarItemPresentationSize = traits.toolbarItemPresentationSize; traits.toolbarItemPresentationSize = value }
        do { let value: UIListEnvironment = traits.listEnvironment; traits.listEnvironment = value }
        do { let value: UISceneCaptureState = traits.sceneCaptureState; traits.sceneCaptureState = value }
        do { let value: UIImage.DynamicRange = traits.imageDynamicRange; traits.imageDynamicRange = value }
        do { let value: Locale.Language? = traits.typesettingLanguage; traits.typesettingLanguage = value }
        do { let value: UIUserInterfaceStyle = traits.userInterfaceStyle; traits.userInterfaceStyle = value }
    }
    _ = mutations
    r.record("compiled", true)
}
