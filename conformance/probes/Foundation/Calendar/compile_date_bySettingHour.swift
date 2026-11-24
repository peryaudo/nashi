// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_date_bySettingHour(_ r: Recorder) {
    let function: (Calendar) -> (Int, Int, Int, Date, Calendar.MatchingPolicy, Calendar.RepeatedTimePolicy, Calendar.SearchDirection) -> Date? = Calendar.date(bySettingHour:minute:second:of:matchingPolicy:repeatedTimePolicy:direction:)
    _ = function
    r.record("compiled", true)
}
