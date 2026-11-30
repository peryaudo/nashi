// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_isEqual_to(_ r: Recorder) {
    let f: (NSValue) -> (NSValue) -> Bool = NSValue.isEqual(to:)
    _ = f
    r.record("compiled", true)
}
