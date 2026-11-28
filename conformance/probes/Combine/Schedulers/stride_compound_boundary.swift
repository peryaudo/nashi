// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride.*=(_:_:), ImmediateScheduler.SchedulerTimeType.Stride.-(_:_:), ImmediateScheduler.SchedulerTimeType.Stride:AdditiveArithmetic: *= by 0, by -1, and by 1, a stride minus itself, and += of zero.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_compound_boundary(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    var a = Stride(7)
    a *= Stride(0)
    var b = Stride(7)
    b *= Stride(-1)
    var c = Stride(7)
    c *= Stride(1)
    var d = Stride(7)
    d += .zero
    r.record("*= 0", a.magnitude)
    r.record("*= -1", b.magnitude)
    r.record("*= 1", c.magnitude)
    r.record("+= zero", d.magnitude)
    r.record("minus itself", (Stride(7) - Stride(7)).magnitude)
    r.record("minus itself is zero", Stride(7) - Stride(7) == .zero)
}
