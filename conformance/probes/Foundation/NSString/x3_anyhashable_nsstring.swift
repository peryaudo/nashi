// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x3_anyhashable_nsstring(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("abc")
    r.record("equal", AnyHashable(x) == AnyHashable("abc"))
}
