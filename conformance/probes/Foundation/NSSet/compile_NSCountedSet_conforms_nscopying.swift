// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet:NSCopying: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_conforms_nscopying(_ r: Recorder) {
    func require<T: NSCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCountedSet.self))
}
