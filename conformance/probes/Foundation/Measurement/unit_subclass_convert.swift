// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class Span: UnitLength, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_subclass_convert(_ r: Recorder) {
    let span = Span(symbol: "span", converter: UnitConverterLinear(coefficient: 0.2286))
    let meters = Measurement(value: 10, unit: span).converted(to: UnitLength.meters)
    r.record("meters", meters.value)
    r.record("unitIsLength", span is UnitLength)
}
