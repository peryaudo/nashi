// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_CustomFonts_compile_font_and_modifier_members(_ r: Recorder) {
    let reference = {
        let _: Font = .custom("LiberationSans", size: 17)
        let _: Font = .custom("LiberationSans", size: 17, relativeTo: .title)
        let _: Font = .custom("LiberationSans", fixedSize: 17)
        let _: Font = .system(size: 17)
        let _: Font = .system(size: 17, weight: .medium, design: .rounded)
        let _: Font = .system(.body)
        let _: Font = .system(.title, design: .serif, weight: .bold)
        let _: Font = Font.body.italic()
        let _: Font = Font.body.monospacedDigit()
        let _: Font = Font.body.bold()
        let text = Text(verbatim: "sample")
        let _: Text = text.bold(true)
        let _: Text = text.italic()
        let _: Text = text.italic(false)
        let _: Text = text.monospacedDigit()
        let _: any View = Color.clear.bold()
        let _: any View = Color.clear.bold(false)
        let _: any View = Color.clear.italic()
        let _: any View = Color.clear.italic(false)
        let _: any View = Color.clear.monospacedDigit()
    }
    _ = reference
    r.record("compiles", true)
}
