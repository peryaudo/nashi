// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.responds(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_responds_to(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> Bool { o.responds(to: Selector("description")) }
    let g: (NSObject) -> Bool = f
    _ = g
    r.record("compiled", true)
}
