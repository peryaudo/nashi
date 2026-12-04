// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.keysSortedByValue(comparator:), in another form than the public probe compile_NSDictionary_keysSortedByValue_comparator.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_keysSortedByValue_comparator_other(_ r: Recorder) {
    let f: (NSDictionary) -> [Any] = { $0.keysSortedByValue(comparator: { _, _ in ComparisonResult.orderedAscending }) }
    _ = f
    r.record("compiled", true)
}
