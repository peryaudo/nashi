// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_conforms_nssecurecoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_conforms_nssecurecoding(_ r: Recorder) {
    func require<T: NSSecureCoding>(_ type: T.Type) -> Bool { true }
    func supports<T: NSSecureCoding>(_ type: T.Type) -> Bool { type.supportsSecureCoding }
    let immutable: (NSOrderedSet.Type) -> Bool = supports
    let mutable: (NSMutableOrderedSet.Type) -> Bool = supports
    _ = (immutable, mutable)
    r.record("conforms", require(NSOrderedSet.self))
}
