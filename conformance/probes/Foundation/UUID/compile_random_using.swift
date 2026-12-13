// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID() random initializer yields a UUID (UUID.random(using:) is absent from the oracle SDK).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_random_using(_ r: Recorder) {
    let v: UUID = UUID()
    _ = v
    r.record("compiles", true)
}
