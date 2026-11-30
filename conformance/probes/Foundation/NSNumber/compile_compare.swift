// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_compare(_ r: Recorder) {
    let f: (NSNumber) -> (NSNumber) -> ComparisonResult = NSNumber.compare(_:)
    _ = f
    r.record("compiled", true)
}
