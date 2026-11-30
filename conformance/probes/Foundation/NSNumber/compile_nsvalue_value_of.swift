// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_value_of(_ r: Recorder) {
    let v = NSValue(range: NSRange(location: 1, length: 2))
    let range: NSRange? = v.value(of: NSRange.self)
    let f: (NSValue) -> (Int32.Type) -> Int32? = NSValue.value(of:)
    _ = f
    _ = range
    r.record("compiled", true)
}
