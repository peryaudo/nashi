// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_replacingOccurrences_options_range(_ r: Recorder) {
    let f: (NSString) -> (String, String, NSString.CompareOptions, NSRange) -> String = NSString.replacingOccurrences(of:with:options:range:)
    _ = f
    r.record("compiled", true)
}
