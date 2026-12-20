// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Predicate_missing_bucket_membership(_ r: Recorder) {
    let predicate = #Predicate<[Int]?> { $0?.contains(-2) ?? false }
    let inputs: [[Int]?] = [nil, [], [-2, 4], [0, 2]]
    r.record("results", inputs.map { try? predicate.evaluate($0) })
}
