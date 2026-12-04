// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(dictionary:copyItems:), in another form than the public probe compile_NSDictionary_init_dictionary_copyItems.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_dictionary_copyItems_other(_ r: Recorder) {
    let f: ([AnyHashable: Any]) -> NSDictionary = { NSDictionary(dictionary: $0, copyItems: false) }
    _ = f
    r.record("compiled", true)
}
