// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_constant_NS_BigEndian(_ r: Recorder) {
    let value: Int = NS_BigEndian
    _ = value
    r.record("compiled", true)
}
