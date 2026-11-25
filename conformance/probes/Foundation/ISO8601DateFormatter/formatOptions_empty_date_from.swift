// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_formatOptions_empty_date_from(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = []
    r.record("emptyText", f.date(from: "")?.timeIntervalSinceReferenceDate)
    r.record("internetText", f.date(from: "2016-06-13T16:00:00Z")?.timeIntervalSinceReferenceDate)
}
