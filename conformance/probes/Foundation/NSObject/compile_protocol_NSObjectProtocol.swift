// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_protocol_NSObjectProtocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_ type: T.Type) -> Bool { true }
    let p: any NSObjectProtocol = NSObject()
    _ = p
    _ = require(NSObject.self)
    r.record("compiled", true)
}
