// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Predicate_conditional(_ r: Recorder) {
    let predicate = #Predicate<Int> { $0 < 0 ? $0 < -5 : $0 > 5 }
    r.record("results", [-6, -5, -1, 0, 5, 6].map { try? predicate.evaluate($0) })
}
