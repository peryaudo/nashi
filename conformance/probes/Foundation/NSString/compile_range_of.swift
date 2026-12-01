// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_range_of(_ r: Recorder) {
    let f: (NSString) -> (String) -> NSRange = NSString.range(of:)
    _ = f
    r.record("compiled", true)
}
