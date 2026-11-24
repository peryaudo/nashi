// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_mirror_child_values(_ r: Recorder) {
    let unit = UnitLength(symbol: "span", converter: UnitConverterLinear(coefficient: 0.2286))
    let mirror = Measurement(value: 7.5, unit: unit).customMirror
    let value = mirror.children.first { $0.label == "value" }?.value
    let child = mirror.children.first { $0.label == "unit" }?.value
    r.record("valueIsDouble", value is Double)
    r.record("value", value as? Double)
    r.record("unitPresent", child != nil)
    r.record("unitIsString", child is String)
    r.record("unitString", child as? String)
    r.record("unitIsUnitObject", child is Unit)
    r.record("unitIsUnitLength", child is UnitLength)
    r.record("unitObjectSymbol", (child as? Unit)?.symbol)
    r.record("unitObjectIdentical", (child as? Unit) === unit)
}
