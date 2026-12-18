// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_NSSwappedDouble_init_v(_ r: Recorder) {
    let f: (UInt64) -> NSSwappedDouble = NSSwappedDouble.init(v:)
    _ = f
    r.record("compiled", true)
}
