// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_dimension_converter_predefined(_ r: Recorder) {
    let linear = UnitLength.kilometers.converter as? UnitConverterLinear
    r.record("isLinear", linear != nil)
    r.record("coefficient", linear?.coefficient)
    r.record("constant", linear?.constant)
}
