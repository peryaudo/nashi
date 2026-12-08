// SPDX-License-Identifier: Apache-2.0
// K11: NSData values compare with == and enter a Set without a declaration of the probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k11_nsdata_eq_set(_ r: Recorder) {
    let a = NSData(data: Data([1]))
    let b = NSData(data: Data([1]))
    let s: Set<NSData> = [a, b]
    r.record("eq", a == b)
    r.record("count", s.count)
}
