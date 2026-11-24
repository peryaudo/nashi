// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_convert_copy_independent(_ r: Recorder) {
    let original = Measurement(value: 3, unit: UnitLength.kilometers)
    var copy = original
    copy.convert(to: .meters)
    r.record("originalValue", original.value)
    r.record("originalSymbol", original.unit.symbol)
    r.record("copyValue", copy.value)
    r.record("copySymbol", copy.unit.symbol)
}
