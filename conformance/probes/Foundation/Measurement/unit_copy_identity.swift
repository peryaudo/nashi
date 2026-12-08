// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_copy_identity(_ r: Recorder) {
    let plain = Unit(symbol: "u")
    r.record("plainSame", (plain.copy() as AnyObject) === plain)
    let length = UnitLength.meters
    r.record("lengthSame", (length.copy() as AnyObject) === length)
    let custom = UnitMass(symbol: "q", converter: UnitConverterLinear(coefficient: 3))
    r.record("customSame", (custom.copy() as AnyObject) === custom)
}
