// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v7_raw_isEqual_encoding_in_other_memory(_ r: Recorder) {
    let first = strdup("i")!
    let second = strdup("i")!
    defer { free(first); free(second) }
    let x: Int32 = 5
    let a = withUnsafeBytes(of: x) { NSValue(bytes: $0.baseAddress!, objCType: first) }
    let b = withUnsafeBytes(of: x) { NSValue(bytes: $0.baseAddress!, objCType: second) }
    r.record("distinctMemory", first != second)
    r.record("isEqual", a.isEqual(to: b))
}
