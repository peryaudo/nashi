// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject:_KeyValueCodingAndObserving: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_conforms__keyvaluecodingandobserving(_ r: Recorder) {
    func require<T: _KeyValueCodingAndObserving>(_ t: T.Type) -> Bool { true }
    let f = require(NSObject.self)
    _ = f
    r.record("compiled", true)
}
