// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_non_dimension(_ r: Recorder) {
    let widget = Unit(symbol: "widget")
    let gadget = Unit(symbol: "gadget")
    r.record("sameUnit", Measurement(value: 3, unit: widget) == Measurement(value: 3, unit: widget))
    r.record("otherUnit", Measurement(value: 3, unit: widget) == Measurement(value: 3, unit: gadget))
    r.record("otherValue", Measurement(value: 3, unit: widget) == Measurement(value: 4, unit: widget))
}
