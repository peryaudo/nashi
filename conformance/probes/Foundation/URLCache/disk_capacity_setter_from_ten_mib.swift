// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_disk_capacity_setter_from_ten_mib(_ r: Recorder) {
    let start = 10 * 1024 * 1024
    func readback(_ input: Int) -> [Int] {
        let cache = URLCache(memoryCapacity: 65536, diskCapacity: start, directory: nil)
        let before = cache.diskCapacity
        cache.diskCapacity = input
        return [before, cache.diskCapacity]
    }

    let inputs = [0, 1, 65_536, 262_144, 524_288, 1_048_576, 2_097_152, 10_485_760]
    for input in [-1] + inputs {
        r.record("input_\(input)", readback(input))
    }

    // Equal readbacks and exact preservation each describe one normalization rule.
    func rule(_ input: Int) -> String {
        let output = readback(input)[1]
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
        r.record("transition_\(lower)_\(upper)", [[left] + readback(left), [right] + readback(right)])
    }
}
