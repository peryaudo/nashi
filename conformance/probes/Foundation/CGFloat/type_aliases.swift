// SPDX-License-Identifier: Apache-2.0
// The types the associated type aliases name.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_type_aliases(_ r: Recorder) {
    r.record("NativeType", String(describing: CGFloat.NativeType.self))
    r.record("RawSignificand", String(describing: CGFloat.RawSignificand.self))
    r.record("RawExponent", String(describing: CGFloat.RawExponent.self))
    r.record("Exponent", String(describing: CGFloat.Exponent.self))
    r.record("Magnitude", String(describing: CGFloat.Magnitude.self))
    r.record("Stride", String(describing: CGFloat.Stride.self))
}
