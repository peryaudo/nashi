// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_mirror_child_values(_ r: Recorder) {
    let unit = UnitLength(symbol: "span", converter: UnitConverterLinear(coefficient: 0.2286))
    let mirror = Measurement(value: 7.5, unit: unit).customMirror
    let value = mirror.children.first { $0.label == "value" }?.value as? Double
    let child = mirror.children.first { $0.label == "unit" }?.value as? UnitLength
    r.record("value", value)
    r.record("unitIdentical", child === unit)
}
