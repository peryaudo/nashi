// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Predicate_threshold_switching_signs(_ r: Recorder) {
    let predicate = #Predicate<Int> { $0 >= 10 ? $0 != 12 : $0 <= 3 }
    r.record("results", [2, 3, 4, 10, 12, 13].map { try? predicate.evaluate($0) })
}
