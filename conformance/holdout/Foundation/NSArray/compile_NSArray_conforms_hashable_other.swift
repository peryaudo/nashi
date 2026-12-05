// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray:Hashable, in another form than the public probe compile_NSArray_conforms_hashable.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_conforms_hashable_other(_ r: Recorder) {
    let h: any Hashable = NSArray()
    _ = h
    r.record("compiled", true)
}
