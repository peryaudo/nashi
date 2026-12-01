// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_substring_from(_ r: Recorder) {
    let f: (NSString) -> (Int) -> String = NSString.substring(from:)
    _ = f
    r.record("compiled", true)
}
