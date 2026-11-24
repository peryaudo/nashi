// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_members_values(_ r: Recorder) {
    let fromReference: (TimeInterval) -> Date = Date.init(timeIntervalSinceReferenceDate:)
    let from1970: (TimeInterval) -> Date = Date.init(timeIntervalSince1970:)
    let relative: (TimeInterval, Date) -> Date = Date.init(timeInterval:since:)
    let sinceReference: KeyPath<Date, TimeInterval> = \Date.timeIntervalSinceReferenceDate
    let since1970: KeyPath<Date, TimeInterval> = \Date.timeIntervalSince1970
    let interval: (Date) -> (Date) -> TimeInterval = Date.timeIntervalSince(_:)
    let adding: (Date) -> (TimeInterval) -> Date = Date.addingTimeInterval(_:)
    let advanced: (Date) -> (TimeInterval) -> Date = Date.advanced(by:)
    let distance: (Date) -> (Date) -> TimeInterval = Date.distance(to:)
    let compare: (Date) -> (Date) -> ComparisonResult = Date.compare(_:)
    let describe: (Date) -> (Locale?) -> String = Date.description(with:)
    _ = (fromReference, from1970, relative, sinceReference, since1970, interval)
    _ = (adding, advanced, distance, compare, describe)
    r.record("compiled", true)
}
