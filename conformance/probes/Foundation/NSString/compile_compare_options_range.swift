// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_compare_options_range(_ r: Recorder) {
    let f: (NSString) -> (String, NSString.CompareOptions, NSRange) -> ComparisonResult = NSString.compare(_:options:range:)
    _ = f
    r.record("compiled", true)
}
