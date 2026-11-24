// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_hash_equal_dates(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 5)
    let b = Date(timeIntervalSince1970: 978307205)
    r.record("equal", a == b)
    r.record("sameHash", a.hashValue == b.hashValue)
}
