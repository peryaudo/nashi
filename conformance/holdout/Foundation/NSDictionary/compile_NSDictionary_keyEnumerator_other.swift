// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.keyEnumerator(), in another form than the public probe compile_NSDictionary_keyEnumerator.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_keyEnumerator_other(_ r: Recorder) {
    let e: NSEnumerator = NSDictionary().keyEnumerator()
    _ = e
    r.record("compiled", true)
}
