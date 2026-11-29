// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Multicast has init(upstream:createSubject:) taking the upstream and an escaping closure that makes the subject.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Multicast_init(_ r: Recorder) {
    let make: (Just<Int>, @escaping () -> PassthroughSubject<Int, Never>) -> Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>> = Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>.init(upstream:createSubject:)
    _ = make
    r.record("compiles", true)
}
