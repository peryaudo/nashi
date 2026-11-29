// SPDX-License-Identifier: Apache-2.0
// Compile probe: upstream of Publishers.Autoconnect is a read-only property of the upstream's type.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Autoconnect_upstream(_ r: Recorder) {
    let path: KeyPath<Publishers.Autoconnect<Publishers.MakeConnectable<Just<Int>>>, Publishers.MakeConnectable<Just<Int>>> = \.upstream
    _ = path
    r.record("compiles", true)
}
