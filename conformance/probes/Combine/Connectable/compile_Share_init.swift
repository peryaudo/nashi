// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Share has init(upstream:) taking the upstream.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Share_init(_ r: Recorder) {
    let make: (Just<Int>) -> Publishers.Share<Just<Int>> = Publishers.Share<Just<Int>>.init(upstream:)
    _ = make
    r.record("compiles", true)
}
