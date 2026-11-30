// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_init_bytes_objCType(_ r: Recorder) {
    let f: (UnsafeRawPointer, UnsafePointer<CChar>) -> NSValue = NSValue.init(bytes:objCType:)
    _ = f
    r.record("compiled", true)
}
