// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe description_shape, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_description_shape_other_settings(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let text = f.description
    r.record("startsWithAngleBracket", text.hasPrefix("<"))
    r.record("endsWithAngleBracket", text.hasSuffix(">"))
    r.record("namesISO8601DateFormatter", text.contains("ISO8601DateFormatter"))
    r.record("namesTimeZone", text.contains(f.timeZone.identifier))
}
