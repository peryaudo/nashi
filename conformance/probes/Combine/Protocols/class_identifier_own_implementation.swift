// SPDX-License-Identifier: Apache-2.0
// A class that implements combineIdentifier itself is asked for it.
import Combine
import ProbeKit

func probe_Combine_Protocols_class_identifier_own_implementation(_ r: Recorder) {
    final class Fixed: CustomCombineIdentifierConvertible {
        let stored = CombineIdentifier()
        var combineIdentifier: CombineIdentifier { stored }
    }
    let fixed = Fixed()
    let erased: any CustomCombineIdentifierConvertible = fixed
    r.record("usesStored", erased.combineIdentifier == fixed.stored)
    r.record("equalsObjectIdentifier", erased.combineIdentifier == CombineIdentifier(fixed))
}
