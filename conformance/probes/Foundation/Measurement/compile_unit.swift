// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unit(_ r: Recorder) {
    let path: KeyPath<Measurement<UnitLength>, UnitLength> = \Measurement<UnitLength>.unit
    r.record("writable", path is WritableKeyPath<Measurement<UnitLength>, UnitLength>)
}
