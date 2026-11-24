// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_nextDate(_ r: Recorder) {
    let function: (Calendar) -> (Date, DateComponents, Calendar.MatchingPolicy, Calendar.RepeatedTimePolicy, Calendar.SearchDirection) -> Date? = Calendar.nextDate(after:matching:matchingPolicy:repeatedTimePolicy:direction:)
    _ = function
    r.record("compiled", true)
}
