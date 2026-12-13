// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Score: Unit, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_init_symbol_subclass(_ r: Recorder) {
    let score = Score(symbol: "pts")
    r.record("isSubclass", type(of: score) == Score.self)
    r.record("symbol", score.symbol)
}
