// SPDX-License-Identifier: Apache-2.0
// U30: the base unit of the dimension.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_storage_base_unit(_ r: Recorder) {
    let base = UnitInformationStorage.baseUnit()
    r.record("symbol", base.symbol)
    r.record("isBits", base == UnitInformationStorage.bits)
}
