// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_range_of_options(_ r: Recorder) {
    let f: (NSString) -> (String, NSString.CompareOptions) -> NSRange = NSString.range(of:options:)
    _ = f
    r.record("compiled", true)
}
