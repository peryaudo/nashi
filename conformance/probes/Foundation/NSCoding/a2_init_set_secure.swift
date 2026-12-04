// SPDX-License-Identifier: Apache-2.0
// A2: requiresSecureCoding read back after it is set to true on an archiver from the deprecated
// init().
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a2_init_set_secure(_ r: Recorder) {
    let archiver = NSKeyedArchiver()
    let before = archiver.requiresSecureCoding
    archiver.requiresSecureCoding = true
    r.record("before", before)
    r.record("after", archiver.requiresSecureCoding)
}
