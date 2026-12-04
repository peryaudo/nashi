// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.makeIterator(), in another form than the public probe compile_NSDictionary_makeIterator.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_makeIterator_other(_ r: Recorder) {
    let iterator: NSDictionary.Iterator = NSDictionary().makeIterator()
    _ = iterator
    r.record("compiled", true)
}
