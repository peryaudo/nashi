// SPDX-License-Identifier: Apache-2.0
// Int(cg) truncates toward zero; only in-range finite values are used.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_convert_to_int(_ r: Recorder) {
    r.record("2.9", Int(CGFloat(2.9)))
    r.record("-2.9", Int(CGFloat(-2.9)))
    r.record("0.99", Int(CGFloat(0.99)))
    r.record("-0.5", Int(CGFloat(-0.5)))
    r.record("1e15", Int(CGFloat(1e15)))
    r.record("int32max", Int32(CGFloat(Int32.max)))
    r.record("uint8", UInt8(CGFloat(255)))
}
