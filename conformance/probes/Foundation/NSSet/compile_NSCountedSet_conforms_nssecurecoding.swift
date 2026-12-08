// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet:NSSecureCoding: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_conforms_nssecurecoding(_ r: Recorder) {
    func require<T: NSSecureCoding>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCountedSet.self))
}
