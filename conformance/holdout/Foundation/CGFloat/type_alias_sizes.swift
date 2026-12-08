// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_type_alias_sizes(_ r: Recorder) {
    r.record("RawSignificand", MemoryLayout<CGFloat.RawSignificand>.size)
    r.record("RawExponent", MemoryLayout<CGFloat.RawExponent>.size)
    r.record("NativeType", MemoryLayout<CGFloat.NativeType>.size)
    r.record("NativeTypeName", String(describing: type(of: CGFloat(0).native)))
}
