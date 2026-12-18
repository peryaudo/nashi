// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_NSSwappedFloat_v(_ r: Recorder) {
    let field: WritableKeyPath<NSSwappedFloat, UInt32> = \NSSwappedFloat.v
    _ = field
    r.record("compiled", true)
}
