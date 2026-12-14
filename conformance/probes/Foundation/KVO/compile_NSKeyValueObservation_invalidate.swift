// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservation.invalidate(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservation_invalidate(_ r: Recorder) {
    let f: (NSKeyValueObservation) -> Void = { $0.invalidate() }
    _ = f
    r.record("compiled", true)
}
