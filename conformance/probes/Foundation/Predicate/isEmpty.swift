// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Predicate_isEmpty(_ r: Recorder) {
    let predicate = #Predicate<[Int]> { $0.isEmpty }
    r.record("results", [[], [0], [1, 2]].map { try? predicate.evaluate($0) })
}
