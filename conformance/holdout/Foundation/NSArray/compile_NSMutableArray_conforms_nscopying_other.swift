// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray:NSCopying, in another form than the public probe compile_NSMutableArray_conforms_nscopying.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_conforms_nscopying_other(_ r: Recorder) {
    let c: any NSCopying = NSMutableArray()
    _ = c
    r.record("compiled", true)
}
