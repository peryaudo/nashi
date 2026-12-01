// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g1_range_init_empty(_ r: Recorder) {
    let x = NSRange()
    r.record("fields", [x.location, x.length])
}
