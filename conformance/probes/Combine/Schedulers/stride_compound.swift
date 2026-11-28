// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude after +=, -=, and *= for the pairs (3, 4), (-3, 4), (0, 4) (memo item S12).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_compound(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let pairs: [(Stride, Stride)] = [(Stride(3), Stride(4)), (Stride(-3), Stride(4)), (Stride(0), Stride(4))]
    var added: [Int] = []
    var subtracted: [Int] = []
    var multiplied: [Int] = []
    for (lhs, rhs) in pairs {
        var a = lhs
        a += rhs
        added.append(a.magnitude)
        var b = lhs
        b -= rhs
        subtracted.append(b.magnitude)
        var c = lhs
        c *= rhs
        multiplied.append(c.magnitude)
    }
    r.record("+=", added)
    r.record("-=", subtracted)
    r.record("*=", multiplied)
}
