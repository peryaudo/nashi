// SPDX-License-Identifier: Apache-2.0
// The generic init(_: BinaryInteger) with types other than Int.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_init_from_other_integers(_ r: Recorder) {
    r.record("int32min", CGFloat(Int32.min).bitPattern)
    r.record("int16max", CGFloat(Int16.max).bitPattern)
    r.record("uint8max", CGFloat(UInt8.max).bitPattern)
    r.record("uint64max", CGFloat(UInt64.max).bitPattern)
    r.record("uintMax", CGFloat(UInt.max).bitPattern)
    r.record("uint32max", CGFloat(UInt32.max).bitPattern)
    r.record("int64min", CGFloat(Int64.min).bitPattern)
}
