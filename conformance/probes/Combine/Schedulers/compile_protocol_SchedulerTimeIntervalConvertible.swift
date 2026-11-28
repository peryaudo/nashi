// SPDX-License-Identifier: Apache-2.0
// Compile probe: a type conforms to SchedulerTimeIntervalConvertible by writing the five static methods; .seconds(1) and .seconds(1.5) name the two forms.
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_protocol_SchedulerTimeIntervalConvertible(_ r: Recorder) {
    struct Span: SchedulerTimeIntervalConvertible {
        var nanoseconds: Int
        static func seconds(_ s: Int) -> Span { return Span(nanoseconds: s * 1_000_000_000) }
        static func seconds(_ s: Double) -> Span { return Span(nanoseconds: Int(s * 1_000_000_000)) }
        static func milliseconds(_ ms: Int) -> Span { return Span(nanoseconds: ms * 1_000_000) }
        static func microseconds(_ us: Int) -> Span { return Span(nanoseconds: us * 1_000) }
        static func nanoseconds(_ ns: Int) -> Span { return Span(nanoseconds: ns) }
    }
    let whole: Span = .seconds(1)
    let part: Span = .seconds(1.5)
    _ = (whole, part)
    r.record("compiles", true)
}
