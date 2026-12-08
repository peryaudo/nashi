// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet:NSCoding: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_conforms_nscoding(_ r: Recorder) {
    func require<T: NSCoding>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableSet.self))
}
