// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_NSSwappedDouble_v(_ r: Recorder) {
    let field: WritableKeyPath<NSSwappedDouble, UInt64> = \NSSwappedDouble.v
    _ = field
    r.record("compiled", true)
}
