// SPDX-License-Identifier: Apache-2.0
// A structure keeps the identifier it stores, and so do its copies.
import Combine
import ProbeKit

func probe_Combine_Protocols_struct_identifier_stored(_ r: Recorder) {
    struct Token: CustomCombineIdentifierConvertible {
        let combineIdentifier = CombineIdentifier()
    }
    let a = Token()
    let copy = a
    let b = Token()
    r.record("copyEqual", a.combineIdentifier == copy.combineIdentifier)
    r.record("otherEqual", a.combineIdentifier == b.combineIdentifier)
}
