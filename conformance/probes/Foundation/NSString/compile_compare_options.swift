// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_compare_options(_ r: Recorder) {
    let f: (NSString) -> (String, NSString.CompareOptions) -> ComparisonResult = NSString.compare(_:options:)
    _ = f
    r.record("compiled", true)
}
