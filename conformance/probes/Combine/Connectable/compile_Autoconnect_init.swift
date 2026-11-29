// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Autoconnect has init(upstream:) taking the connectable upstream.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Autoconnect_init(_ r: Recorder) {
    let make: (Publishers.MakeConnectable<Just<Int>>) -> Publishers.Autoconnect<Publishers.MakeConnectable<Just<Int>>> = Publishers.Autoconnect<Publishers.MakeConnectable<Just<Int>>>.init(upstream:)
    _ = make
    r.record("compiles", true)
}
