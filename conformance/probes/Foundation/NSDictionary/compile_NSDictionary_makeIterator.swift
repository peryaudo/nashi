// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.makeIterator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_makeIterator(_ r: Recorder) {
    let f: (NSDictionary) -> () -> NSDictionary.Iterator = NSDictionary.makeIterator
    _ = f
    r.record("compiled", true)
}
