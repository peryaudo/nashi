// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.compare(_:), taking a UUID.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_compare(_ r: Recorder) {
    let c: ComparisonResult = NSUUID().compare(UUID())
    _ = c
    r.record("compiles", true)
}
