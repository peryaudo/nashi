// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_evaluation_fresh_double_allow(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "self", ascending: false)
    let first = NSNumber(value: 1)
    let second = NSNumber(value: 2)
    let before = descriptor.compare(first, to: second)
    descriptor.allowEvaluation()
    descriptor.allowEvaluation()
    r.record("comparison_unchanged", descriptor.compare(first, to: second) == before)
}
