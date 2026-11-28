// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride.*=(_:_:), ImmediateScheduler.SchedulerTimeType.Stride.-(_:_:), ImmediateScheduler.SchedulerTimeType.Stride:AdditiveArithmetic: *= by 0, by -1, and by 1, a stride minus itself, and += of zero.
// The public set observes the same behavior with other inputs in stride_compound_boundary.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_compound_boundary_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    var a = Stride(16)
    a *= Stride(0)
    var b = Stride(16)
    b *= Stride(-1)
    var c = Stride(16)
    c *= Stride(1)
    var d = Stride(16)
    d += .zero
    r.record("*= 0", a.magnitude)
    r.record("*= -1", b.magnitude)
    r.record("*= 1", c.magnitude)
    r.record("+= zero", d.magnitude)
    r.record("minus itself", (Stride(16) - Stride(16)).magnitude)
    r.record("minus itself is zero", Stride(16) - Stride(16) == .zero)
}
