// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSRangePointer is a mutable pointer to NSRange.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_typealias_NSRangePointer(_ r: Recorder) {
    let a: (NSRangePointer) -> UnsafeMutablePointer<NSRange> = { $0 }
    let b: (UnsafeMutablePointer<NSRange>) -> NSRangePointer = { $0 }
    _ = (a, b)
    r.record("compiles", true)
}
