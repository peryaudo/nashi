// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private struct SmallTrait: UITraitDefinition { static let defaultValue = 0 }

@MainActor
func probe_UIKit_UITraitCollection_compile_UITraitDefinition_requirements(_ r: Recorder) {
    func requireDefinition<T: UITraitDefinition>(_: T.Type) -> (String, String, Bool, T.Value) {
        (T.name, T.identifier, T.affectsColorAppearance, T.defaultValue)
    }
    let trait: UITrait = SmallTrait.self
    let _: any UITraitDefinition.Type = trait
    let _: SmallTrait.Value.Type = Int.self
    _ = requireDefinition(SmallTrait.self)
    r.record("compiled", true)
}
