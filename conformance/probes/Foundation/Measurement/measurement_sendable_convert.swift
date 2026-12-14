// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_measurement_sendable_convert(_ r: Recorder) {
    let measurement = Measurement(value: 1.25, unit: UnitLength.kilometers)
    let convert: @Sendable () -> Measurement<UnitLength> = {
        var copy = measurement
        copy.convert(to: .meters)
        return copy
    }
    let converted = DispatchQueue(label: "measurement.convert").sync(execute: convert)
    r.record("convertedValue", converted.value)
    r.record("originalValue", measurement.value)
}
