// SPDX-License-Identifier: Apache-2.0
// Compile probe: the stride conforms to the ten protocols its page lists.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_conformances_Stride(_ r: Recorder) {
    func need<T: ExpressibleByFloatLiteral & ExpressibleByIntegerLiteral & Comparable & Equatable & AdditiveArithmetic & Numeric & SignedNumeric & Decodable & Encodable & SchedulerTimeIntervalConvertible>(_: T.Type) {}
    need(ImmediateScheduler.SchedulerTimeType.Stride.self)
    r.record("compiles", true)
}
