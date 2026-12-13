// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableCopying: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_protocol_NSMutableCopying(_ r: Recorder) {
    func require<T: NSMutableCopying>(_ type: T.Type) -> Bool { true }
    _ = require(NSMutableArray.self)
    r.record("compiled", true)
}
