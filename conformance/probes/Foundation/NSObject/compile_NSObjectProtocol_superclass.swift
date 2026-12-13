// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.superclass: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_superclass(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> AnyClass? { o.superclass }
    let g: (NSObject) -> AnyClass? = f
    _ = g
    r.record("compiled", true)
}
