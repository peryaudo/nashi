// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_substring_with(_ r: Recorder) {
    let f: (NSString) -> (NSRange) -> String = NSString.substring(with:)
    _ = f
    r.record("compiled", true)
}
