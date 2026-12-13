// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_valid_nanosecond_boundary(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    func v(_ n: Int) -> Bool { DateComponents(calendar: cal, year: 2024, month: 3, day: 9, nanosecond: n).isValidDate }
    r.record("n999999999", v(999_999_999))
    r.record("n1000000000", v(1_000_000_000))
    r.record("nMinus1", v(-1))
    r.record("n0", v(0))
}
