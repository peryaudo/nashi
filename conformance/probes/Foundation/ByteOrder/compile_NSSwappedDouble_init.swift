// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_NSSwappedDouble_init(_ r: Recorder) {
    let f: () -> NSSwappedDouble = NSSwappedDouble.init
    _ = f
    r.record("compiled", true)
}
