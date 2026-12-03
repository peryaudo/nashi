// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a1_init_hash_vs_literal(_ r: Recorder) {
    let a = NSString()
    let b: NSString = ""
    r.record("equal", a.hash == b.hash)
}
