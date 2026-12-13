// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_symbol_plain(_ r: Recorder) {
    r.record("symbol", Unit(symbol: "pts").symbol)
}
