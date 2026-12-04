// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.keysSortedByValue(comparator:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_keysSortedByValue_comparator(_ r: Recorder) {
    let f: (NSDictionary) -> ((Any, Any) -> ComparisonResult) -> [Any] = NSDictionary.keysSortedByValue(comparator:)
    _ = f
    r.record("compiled", true)
}
