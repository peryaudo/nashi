// SPDX-License-Identifier: Apache-2.0
// C2: init(object:) with NSNull(): count, whether the member is NSNull.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c2_object_null(_ r: Recorder) {
    let s = NSSet(object: NSNull())
    r.record("count", s.count)
    r.record("any_is_nsnull", s.anyObject() is NSNull)
}
