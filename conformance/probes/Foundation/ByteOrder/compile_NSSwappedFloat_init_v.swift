// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_NSSwappedFloat_init_v(_ r: Recorder) {
    let f: (UInt32) -> NSSwappedFloat = NSSwappedFloat.init(v:)
    _ = f
    r.record("compiled", true)
}
