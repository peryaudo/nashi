// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a1_init_isEqual_empty(_ r: Recorder) {
    r.record("equal", NSString().isEqual(to: ""))
}
