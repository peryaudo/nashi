// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.Iterator.next(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_Iterator_next(_ r: Recorder) {
    let f: (NSDictionary.Iterator) -> () -> (key: Any, value: Any)? = NSDictionary.Iterator.next
    _ = f
    r.record("compiled", true)
}
