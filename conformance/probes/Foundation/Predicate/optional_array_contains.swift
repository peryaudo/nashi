// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Predicate_optional_array_contains(_ r: Recorder) {
    let predicate = #Predicate<[Int]?> { $0?.contains(3) ?? false }
    let inputs: [[Int]?] = [nil, [], [3], [1, 2], [1, 3, 5]]
    r.record("results", inputs.map { try? predicate.evaluate($0) })
}
