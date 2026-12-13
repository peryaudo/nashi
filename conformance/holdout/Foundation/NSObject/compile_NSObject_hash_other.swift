// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.hash(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_hash_other(_ r: Recorder) {
    let v: Int = NSObject.hash()
    _ = v
    r.record("compiled", true)
}
