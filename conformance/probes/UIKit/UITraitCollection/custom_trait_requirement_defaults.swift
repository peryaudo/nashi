// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private struct Bare: UITraitDefinition { static let defaultValue = 41 }
private struct Chosen: UITraitDefinition {
    static let defaultValue = "unset"
    static let name = "Chosen name"
    static let identifier = "example.nashi.chosen"
    static let affectsColorAppearance = true
}

@MainActor
func probe_UIKit_UITraitCollection_custom_trait_requirement_defaults(_ r: Recorder) {
    r.record("plainName", Bare.name)
    r.record("plainIdentifier", Bare.identifier)
    r.record("plainAffects", Bare.affectsColorAppearance)
    r.record("chosenName", Chosen.name)
    r.record("chosenIdentifier", Chosen.identifier)
    r.record("chosenAffects", Chosen.affectsColorAppearance)
    r.record("emptyRead", UITraitCollection()[Bare.self])
    r.record("otherTraitRead", UITraitCollection(userInterfaceStyle: .dark)[Chosen.self])
}
