// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet:NSSecureCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_conforms_nssecurecoding(_ r: Recorder) {
    func require<T: NSSecureCoding>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableIndexSet.self))
}
