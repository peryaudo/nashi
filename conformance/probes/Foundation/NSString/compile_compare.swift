// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_compare(_ r: Recorder) {
    let f: (NSString) -> (String) -> ComparisonResult = NSString.compare(_:)
    _ = f
    r.record("compiled", true)
}
