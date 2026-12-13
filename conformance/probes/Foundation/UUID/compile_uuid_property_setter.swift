// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.uuid is readable as a 16-tuple of UInt8.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_uuid_property_setter(_ r: Recorder) {
    let u = UUID()
    let t: uuid_t = u.uuid
    _ = t.0
    r.record("compiles", true)
}
