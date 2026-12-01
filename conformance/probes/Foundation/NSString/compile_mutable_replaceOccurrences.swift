// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_mutable_replaceOccurrences(_ r: Recorder) {
    let f: (NSMutableString) -> (String, String, NSString.CompareOptions, NSRange) -> Int = NSMutableString.replaceOccurrences(of:with:options:range:)
    _ = f
    r.record("compiled", true)
}
