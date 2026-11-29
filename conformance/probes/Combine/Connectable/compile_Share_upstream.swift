// SPDX-License-Identifier: Apache-2.0
// Compile probe: upstream of Publishers.Share is a read-only property of the upstream's type.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Share_upstream(_ r: Recorder) {
    let path: KeyPath<Publishers.Share<Just<Int>>, Just<Int>> = \.upstream
    _ = path
    r.record("compiles", true)
}
