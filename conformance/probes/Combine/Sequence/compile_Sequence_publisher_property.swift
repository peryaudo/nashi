// SPDX-License-Identifier: Apache-2.0
// Compile probe: every sequence has the property publisher, a sequence publisher of itself that cannot fail.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_publisher_property(_ r: Recorder) {
    func use<Elements: Sequence>(_ elements: Elements) -> Publishers.Sequence<Elements, Never> {
        elements.publisher
    }
    let array: ([Int]) -> Publishers.Sequence<[Int], Never> = { $0.publisher }
    _ = array
    r.record("compiles", true)
}
