// SPDX-License-Identifier: Apache-2.0
// Adding and comparing measurements across units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_storage_arithmetic(_ r: Recorder) {
    let kilo = Measurement(value: 1, unit: UnitInformationStorage.kilobytes)
    let kibi = Measurement(value: 1, unit: UnitInformationStorage.kibibytes)
    let sum = kilo + kibi
    r.record("value", sum.value)
    r.record("symbol", sum.unit.symbol)
    r.record("less", kilo < kibi)
    r.record("byteIsEightBits", Measurement(value: 1, unit: UnitInformationStorage.bytes) == Measurement(value: 8, unit: UnitInformationStorage.bits))
}
