// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.keysSortedByValue(options:usingComparator:) and its default options: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_keysSortedByValue_options_usingComparator(_ r: Recorder) {
    let f: (NSDictionary) -> (NSSortOptions, (Any, Any) -> ComparisonResult) -> [Any] = NSDictionary.keysSortedByValue(options:usingComparator:)
    let g: (NSDictionary) -> [Any] = { $0.keysSortedByValue(usingComparator: { _, _ in .orderedSame }) }
    _ = (f, g)
    r.record("compiled", true)
}
