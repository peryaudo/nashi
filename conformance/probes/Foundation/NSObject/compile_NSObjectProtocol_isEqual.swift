// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.isEqual(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_isEqual(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> Bool { o.isEqual(nil) }
    let g: (NSObject) -> Bool = f
    _ = g
    r.record("compiled", true)
}
