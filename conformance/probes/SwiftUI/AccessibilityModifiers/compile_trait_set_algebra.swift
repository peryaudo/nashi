// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_compile_trait_set_algebra(_ r: Recorder) {
    func requireConformances<T: SetAlgebra & ExpressibleByArrayLiteral & Equatable & Sendable>(_ type: T.Type) {}
    requireConformances(AccessibilityTraits.self)
    func exercise() {
        var traits = AccessibilityTraits()
        let element: AccessibilityTraits.Element = .isButton
        let _: Bool = traits.contains(element)
        let _: (inserted: Bool, memberAfterInsert: AccessibilityTraits) = traits.insert(element)
        let _: AccessibilityTraits? = traits.remove(element)
        let _: AccessibilityTraits? = traits.update(with: element)
        let _: AccessibilityTraits = traits.union(element)
        let _: AccessibilityTraits = traits.intersection(element)
        let _: AccessibilityTraits = traits.symmetricDifference(element)
        traits.formUnion(element)
        traits.formIntersection(element)
        traits.formSymmetricDifference(element)
        let _: Bool = traits == element
    }
    _ = exercise
    r.record("compiles", true)
}
