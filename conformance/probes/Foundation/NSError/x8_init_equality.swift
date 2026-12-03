// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x8_init_equality(_ r: Recorder) {
    r.record("before", true)
    let e = NSError()
    let f = NSError()
    r.record("equal", e == f)
    r.record("hashes_equal", e.hash == f.hash)
    withExtendedLifetime((e, f)) {}
}
