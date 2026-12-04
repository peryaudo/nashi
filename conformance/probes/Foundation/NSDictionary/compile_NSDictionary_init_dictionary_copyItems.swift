// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(dictionary:copyItems:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_dictionary_copyItems(_ r: Recorder) {
    let f: ([AnyHashable: Any], Bool) -> NSDictionary = NSDictionary.init(dictionary:copyItems:)
    _ = f
    r.record("compiled", true)
}
