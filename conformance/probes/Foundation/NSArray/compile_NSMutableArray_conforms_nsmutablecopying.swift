// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray:NSMutableCopying: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_conforms_nsmutablecopying(_ r: Recorder) {
    func require<T: NSMutableCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableArray.self))
}
