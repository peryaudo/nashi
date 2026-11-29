// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MakeConnectable has init(upstream:) taking the upstream.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_MakeConnectable_init(_ r: Recorder) {
    let make: (Just<Int>) -> Publishers.MakeConnectable<Just<Int>> = Publishers.MakeConnectable<Just<Int>>.init(upstream:)
    _ = make
    r.record("compiles", true)
}
