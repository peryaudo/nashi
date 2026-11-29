// SPDX-License-Identifier: Apache-2.0
// Compile probe: upstream of Publishers.Multicast is a read-only property of the upstream's type.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Multicast_upstream(_ r: Recorder) {
    let path: KeyPath<Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>, Just<Int>> = \.upstream
    _ = path
    r.record("compiles", true)
}
