// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_enumerateDates(_ r: Recorder) {
    let function: (Calendar) -> (Date, DateComponents, Calendar.MatchingPolicy, Calendar.RepeatedTimePolicy, Calendar.SearchDirection, (Date?, Bool, inout Bool) -> Void) -> Void = Calendar.enumerateDates(startingAfter:matching:matchingPolicy:repeatedTimePolicy:direction:using:)
    _ = function
    r.record("compiled", true)
}
