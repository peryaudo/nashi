// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet:NSMutableCopying: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_conforms_nsmutablecopying(_ r: Recorder) {
    func require<T: NSMutableCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSIndexSet.self))
}
