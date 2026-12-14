// SPDX-License-Identifier: Apache-2.0
// Spec memo RLS / OQS / OSS-DQ.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_operation_stride(_ r: Recorder) {
    func check(_ interval: TimeInterval) {
        func conforms<T: SignedNumeric & Comparable & Codable & Sendable & SchedulerTimeIntervalConvertible>(_ stride: T) {}
        typealias Stride = OperationQueue.SchedulerTimeType.Stride
        let a = Stride(interval)
        let exact = Stride(exactly: UInt16(1))
        let integer: Stride = 1
        let fraction: Stride = 0.5
        var b = a
        b.magnitude = integer.magnitude
        let raw: TimeInterval = b.timeInterval
        b += a
        b -= a
        b *= a
        let units: [Stride] = [.seconds(1), .seconds(0.5), .milliseconds(1), .microseconds(1), .nanoseconds(1)]
        conforms(b)
        _ = (exact, raw, units, fraction, a + b, a - b, a * b, a < b)
    }
    _ = check
    r.record("compiles", true)
}
