// SPDX-License-Identifier: Apache-2.0
// The printed name of the rounding mode type under both spellings (U13).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_enum_type_names_roundingmode(_ r: Recorder) {
    r.record("decimal", String(describing: Decimal.RoundingMode.self))
    r.record("nsdecimalnumber", String(describing: NSDecimalNumber.RoundingMode.self))
}
