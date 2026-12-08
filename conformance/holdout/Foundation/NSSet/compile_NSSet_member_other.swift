// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.member(_:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_member_other(_ r: Recorder) {
    let m: Any? = NSSet().member(NSNumber(value: 1))
    _ = m
    r.record("compiled", true)
}
