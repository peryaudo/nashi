// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.debugDescription: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_debugDescription(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> String? { o.debugDescription }
    let g: (NSObject) -> String? = f
    _ = g
    r.record("compiled", true)
}
