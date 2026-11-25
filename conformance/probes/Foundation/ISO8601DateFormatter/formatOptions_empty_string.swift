// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_formatOptions_empty_string(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    f.formatOptions = []
    let text = f.string(from: Date(timeIntervalSinceReferenceDate: 487526400))
    r.record("readsBackEmpty", f.formatOptions.isEmpty)
    r.record("text", text)
}
