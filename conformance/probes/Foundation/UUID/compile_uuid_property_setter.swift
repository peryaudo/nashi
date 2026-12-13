// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.uuid is a settable 16-tuple of UInt8.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_uuid_property_setter(_ r: Recorder) {
    var u = UUID()
    u.uuid = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15)
    let t: uuid_t = u.uuid
    _ = t.0
    r.record("compiles", true)
}
