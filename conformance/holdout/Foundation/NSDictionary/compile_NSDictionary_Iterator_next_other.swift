// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.Iterator.next(), in another form than the public probe compile_NSDictionary_Iterator_next.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_Iterator_next_other(_ r: Recorder) {
    var iterator = NSDictionary().makeIterator()
    let pair: (key: Any, value: Any)? = iterator.next()
    _ = pair
    r.record("compiled", true)
}
