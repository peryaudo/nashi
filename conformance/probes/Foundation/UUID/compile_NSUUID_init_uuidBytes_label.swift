// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.init(uuidBytes:) takes an optional byte pointer and is labeled.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_uuidBytes_label(_ r: Recorder) {
    let p: UnsafePointer<UInt8>? = nil
    let o: NSUUID = NSUUID(uuidBytes: p)
    let g: (UnsafePointer<UInt8>?) -> NSUUID = NSUUID.init(uuidBytes:)
    _ = (o, g)
    r.record("compiles", true)
}
