// SPDX-License-Identifier: Apache-2.0
// Compile probe: createSubject of Publishers.Multicast is a read-only property holding a closure without parameters that returns the subject type.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Multicast_createSubject(_ r: Recorder) {
    let path: KeyPath<Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>, () -> PassthroughSubject<Int, Never>> = \.createSubject
    _ = path
    r.record("compiles", true)
}
