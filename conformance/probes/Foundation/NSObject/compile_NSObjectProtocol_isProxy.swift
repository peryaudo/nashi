// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.isProxy(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_isProxy(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> Bool { o.isProxy() }
    let g: (NSObject) -> Bool = f
    _ = g
    r.record("compiled", true)
}
