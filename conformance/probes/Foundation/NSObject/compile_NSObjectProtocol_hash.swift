// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObjectProtocol.hash: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObjectProtocol_hash(_ r: Recorder) {
    func f<T: NSObjectProtocol>(_ o: T) -> Int { o.hash }
    let g: (NSObject) -> Int = f
    _ = g
    r.record("compiled", true)
}
