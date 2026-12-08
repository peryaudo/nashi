// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet:Hashable, required of a value.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_conforms_hashable_other(_ r: Recorder) {
    func require<T: Hashable>(_ value: T) -> Bool { true }
    r.record("conforms", require(NSCountedSet(capacity: 0)))
}
