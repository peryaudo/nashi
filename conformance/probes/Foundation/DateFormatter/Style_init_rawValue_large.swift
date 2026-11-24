// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Style_init_rawValue_large(_ r: Recorder) {
    func name(_ style: DateFormatter.Style?) -> String {
        guard let style else { return "nil" }
        if style == .none { return "none" }
        if style == .short { return "short" }
        if style == .medium { return "medium" }
        if style == .long { return "long" }
        if style == .full { return "full" }
        return "other"
    }
    let style = DateFormatter.Style(rawValue: 1000)
    r.record("name", name(style))
    r.record("rawValue", style?.rawValue)
}
