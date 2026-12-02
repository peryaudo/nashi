// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_mode_hash_into(_ r: Recorder) {
    func feed<T: Hashable>(_ value: T, _ hasher: inout Hasher) { value.hash(into: &hasher) }
    let f: (RunLoop.Mode, inout Hasher) -> Void = feed
    _ = f
    r.record("compiled", true)
}
