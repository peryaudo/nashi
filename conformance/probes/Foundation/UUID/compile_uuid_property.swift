// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.uuid, a 16-tuple of UInt8.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_uuid_property(_ r: Recorder) {
    let t: (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8) = UUID().uuid
    _ = t
    r.record("compiles", true)
}
