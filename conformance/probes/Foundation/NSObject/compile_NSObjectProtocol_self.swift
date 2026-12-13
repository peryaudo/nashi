// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.self(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_self(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> T { o.`self`() }
    let g: (NSObject) -> NSObject = f
    _ = g
    r.record("compiled", true)
}
