// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether AnyHashable of a CGFloat equals AnyHashable of the same Double or Int.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_anyhashable(_ r: Recorder) {
    r.record("double", AnyHashable(CGFloat(1)) == AnyHashable(Double(1)))
    r.record("int", AnyHashable(CGFloat(1)) == AnyHashable(1))
    r.record("cgfloat", AnyHashable(CGFloat(1)) == AnyHashable(CGFloat(1.0)))
    r.record("base", String(describing: type(of: AnyHashable(CGFloat(1)).base)))
}
