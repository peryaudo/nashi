// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_range_of_options_range(_ r: Recorder) {
    let f: (NSString) -> (String, NSString.CompareOptions, NSRange) -> NSRange = NSString.range(of:options:range:)
    _ = f
    r.record("compiled", true)
}
