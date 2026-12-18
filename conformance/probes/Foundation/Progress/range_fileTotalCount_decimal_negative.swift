// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_range_fileTotalCount_decimal_negative(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    p.setUserInfoObject(NSDecimalNumber(string: "-9223372036854775809", locale: Locale(identifier: "en_US_POSIX")), forKey: .fileTotalCountKey)
    r.record("stored", (p.userInfo[.fileTotalCountKey] as? NSNumber)?.stringValue)
    r.record("property", p.fileTotalCount.map { String($0) })
}
