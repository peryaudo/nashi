// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a copy of a Published made after its projectedValue was read shares later values with the original.
import Combine
import ProbeKit

func probe_Combine_Published_published_copy_after_projection(_ r: Recorder) {
    var first = Published(wrappedValue: 1)
    _ = first.projectedValue
    var second = first
    Just(2).assign(to: &first.projectedValue)
    var firstValues: [Int] = []
    var secondValues: [Int] = []
    let one = first.projectedValue.sink { firstValues.append($0) }
    let two = second.projectedValue.sink { secondValues.append($0) }
    r.record("first", firstValues)
    r.record("second", secondValues)
    withExtendedLifetime((one, two)) {}
}
