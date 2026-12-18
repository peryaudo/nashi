// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_struct_NSSwappedFloat(_ r: Recorder) {
    let type: Any.Type = NSSwappedFloat.self
    _ = type
    r.record("compiled", true)
}
