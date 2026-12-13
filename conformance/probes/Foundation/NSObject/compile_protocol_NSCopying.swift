// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCopying: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_protocol_NSCopying(_ r: Recorder) {
    func require<T: NSCopying>(_ type: T.Type) -> Bool { true }
    _ = require(NSArray.self)
    r.record("compiled", true)
}
