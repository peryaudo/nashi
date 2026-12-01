// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_replacingOccurrences(_ r: Recorder) {
    let f: (NSString) -> (String, String) -> String = NSString.replacingOccurrences(of:with:)
    _ = f
    r.record("compiled", true)
}
