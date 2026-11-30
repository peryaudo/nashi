// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_isEqual_to(_ r: Recorder) {
    let f: (NSNumber) -> (NSNumber) -> Bool = NSNumber.isEqual(to:)
    _ = f
    r.record("compiled", true)
}
