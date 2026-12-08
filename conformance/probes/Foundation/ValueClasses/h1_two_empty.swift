// SPDX-License-Identifier: Apache-2.0
// H1: hash of NSData() and of an empty NSMutableData: equal or not.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_h1_two_empty(_ r: Recorder) {
    let a = NSData()
    let b = NSMutableData()
    r.record("equal_hash", a.hash == b.hash)
}
