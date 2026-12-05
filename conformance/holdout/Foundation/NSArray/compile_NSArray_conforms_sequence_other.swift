// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray:Sequence, in another form than the public probe compile_NSArray_conforms_sequence.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_conforms_sequence_other(_ r: Recorder) {
    let s: any Sequence = NSArray()
    _ = s
    r.record("compiled", true)
}
