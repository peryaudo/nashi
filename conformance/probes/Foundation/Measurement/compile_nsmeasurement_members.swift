// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_nsmeasurement_members(_ r: Recorder) {
    let make: (Double, Unit) -> NSMeasurement = NSMeasurement.init(doubleValue:unit:)
    _ = make
    let unit: KeyPath<NSMeasurement, Unit> = \NSMeasurement.unit
    let value: KeyPath<NSMeasurement, Double> = \NSMeasurement.doubleValue
    r.record("unitWritable", unit is WritableKeyPath<NSMeasurement, Unit>)
    r.record("doubleValueWritable", value is WritableKeyPath<NSMeasurement, Double>)
}
