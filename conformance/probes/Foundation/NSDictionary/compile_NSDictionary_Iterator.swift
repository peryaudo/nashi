// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.Iterator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_Iterator(_ r: Recorder) {
    let t: NSDictionary.Iterator.Type = NSDictionary.Iterator.self
    let value: NSDictionary.Iterator = NSDictionary().makeIterator()
    _ = (t, value)
    r.record("compiled", true)
}
