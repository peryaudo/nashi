// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_disk_capacity_disk_path_sweep(_ r: Recorder) {
    func readback(_ input: Int) -> Int {
        URLCache(memoryCapacity: 65536, diskCapacity: input, diskPath: nil).diskCapacity
    }

    let inputs = [0, 1, 65_536, 262_144, 524_288, 1_048_576, 2_097_152, 10_485_760]
    for input in inputs {
        r.record("input_\(input)", readback(input))
    }

    // Equal readbacks and exact preservation each describe one normalization rule.
    func rule(_ input: Int) -> String {
        let output = readback(input)
        return output == input ? "exact" : String(output)
    }

    for (lower, upper) in zip(inputs, inputs.dropFirst()) {
        let lowerRule = rule(lower)
        guard rule(upper) != lowerRule else { continue }
        // Find adjacent inputs that demonstrate the change bracketed by the samples.
        var left = lower
        var right = upper
        while right - left > 1 {
            let middle = left + (right - left) / 2
            if rule(middle) == lowerRule {
                left = middle
            } else {
                right = middle
            }
        }
        r.record("transition_\(lower)_\(upper)", [left, readback(left), right, readback(right)])
    }
}
