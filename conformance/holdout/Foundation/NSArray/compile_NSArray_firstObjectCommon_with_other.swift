// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.firstObjectCommon(with:), in another form than the public probe compile_NSArray_firstObjectCommon_with.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_firstObjectCommon_with_other(_ r: Recorder) {
    let x: Any? = NSArray().firstObjectCommon(with: [])
    _ = x
    r.record("compiled", true)
}
