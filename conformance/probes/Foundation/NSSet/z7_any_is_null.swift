// SPDX-License-Identifier: Apache-2.0
// Z7: (NSNull() as Any) is NSNull.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z7_any_is_null(_ r: Recorder) {
    let x: Any = NSNull()
    r.record("is_nsnull", x is NSNull)
}
