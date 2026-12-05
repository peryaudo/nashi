// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray:NSCopying: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_conforms_nscopying(_ r: Recorder) {
    func require<T: NSCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableArray.self))
}
