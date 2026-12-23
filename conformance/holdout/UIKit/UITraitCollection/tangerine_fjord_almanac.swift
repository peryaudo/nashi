// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private struct Mood: UITraitDefinition { static let defaultValue = "none" }

@MainActor
func probe_UIKit_UITraitCollection_tangerine_fjord_almanac(_ r: Recorder) {
    var seen: [String] = []
    let made = UITraitCollection { traits in
        seen.append(traits[Mood.self])
        traits[Mood.self] = "keen"
    }
    r.record("seen", seen)
    r.record("read", made[Mood.self])
    r.record("replaced", made.replacing(Mood.self, value: "calm")[Mood.self])
    r.record("original", made[Mood.self])
    r.record("empty", UITraitCollection()[Mood.self])
    r.record("name", Mood.name)
    r.record("affects", Mood.affectsColorAppearance)
    r.record("equalEmpty", UITraitCollection(Mood.self, value: "none") == UITraitCollection())
}
