// SPDX-License-Identifier: Apache-2.0
// Compile probe of Text.LineStyle.
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TextContents_compile_line_style(_ r: Recorder) {
    let reference = {

        let plain = Text.LineStyle()
        let _: Text.LineStyle = Text.LineStyle(pattern: .dot, color: .red)
        let _: Text.LineStyle? = Text.LineStyle(nsUnderlineStyle: NSUnderlineStyle.single)
        let _: Bool = plain == Text.LineStyle.single
        var hasher = Hasher()
        plain.hash(into: &hasher)
        let _: any Hashable & Sendable = plain
        let patterns: [Text.LineStyle.Pattern] = [.solid, .dot, .dash, .dashDot, .dashDotDot]
        let _: any Sendable = patterns[0]
        func sendable<T: SendableMetatype>(_: T.Type) {}
        sendable(Text.LineStyle.Pattern.self)
    }
    _ = reference
    r.record("compiles", true)
}
