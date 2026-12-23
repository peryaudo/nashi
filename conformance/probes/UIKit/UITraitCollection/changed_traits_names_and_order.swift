// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private struct FirstTrait: UITraitDefinition {
    static let defaultValue = 0
    static let name = "Zulu"
    static let identifier = "example.nashi.alpha"
}
private struct SecondTrait: UITraitDefinition {
    static let defaultValue = 0
    static let name = "Alpha"
    static let identifier = "example.nashi.zulu"
}

private func collection(_ second: Bool) -> UITraitCollection {
    UITraitCollection { traits in
        traits.userInterfaceStyle = second ? .dark : .light
        traits.preferredContentSizeCategory = second ? .small : .large
        traits.horizontalSizeClass = second ? .regular : .compact
        traits.verticalSizeClass = second ? .compact : .regular
        traits.userInterfaceIdiom = second ? .pad : .phone
        traits.displayScale = second ? 3 : 2
        traits.accessibilityContrast = second ? .high : .normal
        traits.userInterfaceLevel = second ? .elevated : .base
        traits.legibilityWeight = second ? .bold : .regular
        traits.displayGamut = second ? .P3 : .SRGB
        traits.layoutDirection = second ? .rightToLeft : .leftToRight
        traits.activeAppearance = second ? .inactive : .active
        traits.forceTouchCapability = second ? .available : .unavailable
        traits.toolbarItemPresentationSize = second ? .large : .small
        traits.listEnvironment = second ? .grouped : .plain
        traits.sceneCaptureState = second ? .active : .inactive
        traits.imageDynamicRange = second ? .high : .standard
        traits.typesettingLanguage = Locale.Language(identifier: second ? "th" : "ja")
        traits.resolvesNaturalAlignmentWithBaseWritingDirection = second
        traits[FirstTrait.self] = second ? 2 : 1
        traits[SecondTrait.self] = second ? 2 : 1
    }
}

@MainActor
func probe_UIKit_UITraitCollection_changed_traits_names_and_order(_ r: Recorder) {
    let a = collection(false)
    let b = collection(true)
    let forward = b.changedTraits(from: a)
    r.record("forward", forward.map { $0.name })
    r.record("forwardIdentifiers", forward.map { $0.identifier })
    r.record("backward", a.changedTraits(from: b).map { $0.name })
    r.record("same", a.changedTraits(from: a).map { $0.name })
    r.record("nil", a.changedTraits(from: nil).map { $0.name })
    r.record("nilIdentifiers", a.changedTraits(from: nil).map { $0.identifier })
}
