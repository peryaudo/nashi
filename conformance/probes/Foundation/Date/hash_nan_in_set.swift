// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_hash_nan_in_set(_ r: Recorder) {
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    var dates: Set<Date> = []
    dates.insert(undefined)
    dates.insert(undefined)
    r.record("count", dates.count)
    r.record("contains", dates.contains(undefined))
    r.record("sameHash", undefined.hashValue == undefined.hashValue)
}
