// SPDX-License-Identifier: Apache-2.0
// C2: isKind(of:) against a Swift root class that is not an NSObject subclass.
import Foundation
import ProbeKit

private class Plain {}

func probe_Foundation_NSObject_c2_plain_root(_ r: Recorder) {
    r.record("kind_of_plain", NSObject().isKind(of: Plain.self))
    r.record("member_of_plain", NSObject().isMember(of: Plain.self))
}
