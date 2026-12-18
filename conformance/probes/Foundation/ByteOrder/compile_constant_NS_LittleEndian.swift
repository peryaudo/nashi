// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_constant_NS_LittleEndian(_ r: Recorder) {
    let value: Int = NS_LittleEndian
    _ = value
    r.record("compiled", true)
}
