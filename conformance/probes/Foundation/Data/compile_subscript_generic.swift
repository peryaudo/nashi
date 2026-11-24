// SPDX-License-Identifier: Apache-2.0
// Compile probe: the subscript with any range expression over a fixed-width integer reads and writes a Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_subscript_generic(_ r: Recorder) {
    func get<R>(_ d: Data, _ x: R) -> Data where R: RangeExpression, R.Bound: FixedWidthInteger { d[x] }
    func set<R>(_ d: inout Data, _ x: R, _ v: Data) where R: RangeExpression, R.Bound: FixedWidthInteger { d[x] = v }
    let a: (Data, ClosedRange<UInt16>) -> Data = { get($0, $1) }
    let b: (inout Data, PartialRangeFrom<Int8>, Data) -> Void = { set(&$0, $1, $2) }
    _ = (a, b)
    r.record("compiles", true)
}
