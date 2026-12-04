// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.keysSortedByValue(using:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_keysSortedByValue_using(_ r: Recorder) {
    let f: (NSDictionary) -> (Selector) -> [Any] = NSDictionary.keysSortedByValue(using:)
    _ = f
    r.record("compiled", true)
}
