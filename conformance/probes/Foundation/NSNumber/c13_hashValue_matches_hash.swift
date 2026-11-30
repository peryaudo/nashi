// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c13_hashValue_matches_hash(_ r: Recorder) {
    let numbers = [NSNumber(value: Int(42)), NSNumber(value: Double(1.5)), NSNumber(value: true)]
    r.record("equal", numbers.map { $0.hashValue == $0.hash })
}
