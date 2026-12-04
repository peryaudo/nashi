// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.keyEnumerator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_keyEnumerator(_ r: Recorder) {
    let f: (NSDictionary) -> () -> NSEnumerator = NSDictionary.keyEnumerator
    _ = f
    r.record("compiled", true)
}
