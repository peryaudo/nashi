// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.value(forKey:), in another form than the public probe compile_NSArray_value_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_value_forKey_other(_ r: Recorder) {
    let x: Any = NSArray().value(forKey: "count")
    _ = x
    r.record("compiled", true)
}
