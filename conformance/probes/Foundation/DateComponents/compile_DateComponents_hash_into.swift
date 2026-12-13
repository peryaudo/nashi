// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_hash_into(_ r: Recorder) {
    let f: (DateComponents) -> (inout Hasher) -> Void = DateComponents.hash(into:)
    _ = f
    r.record("compiled", true)
}
