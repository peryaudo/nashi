// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_hash_into(_ r: Recorder) {
    let f: (URLRequest, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = f
    r.record("compiled", true)
}
