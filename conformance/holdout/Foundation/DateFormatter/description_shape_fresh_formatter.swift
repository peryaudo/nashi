// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_description_shape_fresh_formatter(_ r: Recorder) {
    let f = DateFormatter()
    let text = f.description
    let token = String(text.dropFirst().prefix { $0 != ":" && $0 != " " && $0 != ">" })
    r.record("startsWithAngleBracket", text.hasPrefix("<"))
    r.record("endsWithAngleBracket", text.hasSuffix(">"))
    r.record("classToken", token)
    r.record("namesDateFormatter", text.contains("DateFormatter"))
    r.record("debugEqual", f.debugDescription == text)
}
