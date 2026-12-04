// SPDX-License-Identifier: Apache-2.0
// A2: as the public probe a2_init_set_secure, on an archiver from
// init(forWritingWith: NSMutableData()): requiresSecureCoding read back after it is set to
// true.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a2_forwritingwith_set_secure_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(forWritingWith: NSMutableData())
    let before = archiver.requiresSecureCoding
    archiver.requiresSecureCoding = true
    r.record("before", before)
    r.record("after", archiver.requiresSecureCoding)
}
