// SPDX-License-Identifier: Apache-2.0
// Symbols and coefficients of a few units read through a Dimension.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_storage_symbols(_ r: Recorder) {
    let units: [Dimension] = [UnitInformationStorage.yobibits, UnitInformationStorage.kilobits, UnitInformationStorage.nibbles, UnitInformationStorage.exabytes]
    r.record("symbol", units.map { $0.symbol })
    r.record("coefficient", units.map { ($0.converter as? UnitConverterLinear)?.coefficient })
}
