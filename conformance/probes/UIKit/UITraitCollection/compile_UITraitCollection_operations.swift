// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_compile_UITraitCollection_operations(_ r: Recorder) {
    let _: () -> UITraitCollection = { UITraitCollection.current }
    let _: (UITraitCollection) -> Void = { UITraitCollection.current = $0 }
    let _: (UITraitCollection, () -> Void) -> Void = { $0.performAsCurrent($1) }
    let _: (UITraitCollection, UITraitCollection?) -> Bool = { $0.hasDifferentColorAppearance(comparedTo: $1) }
    let _: (UITraitCollection, UITraitCollection?) -> Bool = { $0.containsTraits(in: $1) }
    let _: ([UITraitCollection]) -> UITraitCollection = { UITraitCollection(traitsFrom: $0) }
    let mutations: UITraitCollection.TraitMutations = { (traits: inout any UIMutableTraits) in traits.displayScale = 1 }
    let _: () -> UITraitCollection = { UITraitCollection(mutations: mutations) }
    let _: (UITraitCollection) -> UITraitCollection = { $0.modifyingTraits(mutations) }
    let _: (UITraitCollection, UITraitCollection?) -> [UITrait] = { $0.changedTraits(from: $1) }
    let _: () -> [UITrait] = { UITraitCollection.systemTraitsAffectingColorAppearance }
    let _: () -> [UITrait] = { UITraitCollection.systemTraitsAffectingImageLookup }
    let _: (UITraitCollection) -> UIImage.Configuration = { $0.imageConfiguration }
    r.record("compiled", true)
}
