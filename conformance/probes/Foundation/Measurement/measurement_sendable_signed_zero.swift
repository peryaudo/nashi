// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_measurement_sendable_signed_zero(_ r: Recorder) {
    let measurement = Measurement(value: -0.0, unit: UnitLength.meters)
    let read: @Sendable () -> Bool = {
        measurement.value.sign == .minus
    }
    let negative = DispatchQueue(label: "measurement.read").sync(execute: read)
    r.record("negative", negative)
}
