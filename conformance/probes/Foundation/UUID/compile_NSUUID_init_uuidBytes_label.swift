// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.init(uuidBytes:) takes an optional byte pointer.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_uuidBytes_label(_ r: Recorder) {
    let p: UnsafePointer<UInt8>? = nil
    let o: NSUUID = NSUUID(uuidBytes: p)
    _ = o
    r.record("compiles", true)
}
