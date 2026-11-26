// SPDX-License-Identifier: Apache-2.0
// a send() on one ObservableObjectPublisher delivers nothing to the subscriber of another.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_instances_independent(_ r: Recorder) {
    let one = ObservableObjectPublisher()
    let two = ObservableObjectPublisher()
    var ones = 0
    var twos = 0
    let first = one.sink { _ in ones += 1 }
    let second = two.sink { _ in twos += 1 }
    for _ in 0..<1 { two.send() }
    r.record("ones", ones)
    r.record("twos", twos)
    r.record("same object", one === two)
    withExtendedLifetime((first, second)) {}
}
