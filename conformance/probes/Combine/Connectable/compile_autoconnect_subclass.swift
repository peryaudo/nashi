// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a class of the probe can inherit from Publishers.Autoconnect (memo item K5); a build error that the class is not open answers it.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_autoconnect_subclass(_ r: Recorder) {
    final class Mine: Publishers.Autoconnect<Publishers.MakeConnectable<Just<Int>>> {}
    func use() {
        let p = Mine(upstream: Just(1).makeConnectable())
        _ = p
    }
    _ = use
    r.record("compiles", true)
}
