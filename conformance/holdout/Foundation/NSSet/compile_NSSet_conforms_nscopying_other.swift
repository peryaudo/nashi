// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet:NSCopying, required of a value.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_conforms_nscopying_other(_ r: Recorder) {
    func require<T: NSCopying>(_ value: T) -> Bool { true }
    r.record("conforms", require(NSSet()))
}
