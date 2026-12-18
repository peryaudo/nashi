// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_struct_NSSwappedDouble(_ r: Recorder) {
    let type: Any.Type = NSSwappedDouble.self
    _ = type
    r.record("compiled", true)
}
