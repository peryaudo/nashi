// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_dimension_converter(_ r: Recorder) {
    let path: KeyPath<Dimension, UnitConverter> = \Dimension.converter
    r.record("writable", path is WritableKeyPath<Dimension, UnitConverter>)
}
