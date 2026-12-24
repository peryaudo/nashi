// SPDX-License-Identifier: Apache-2.0
// Compile probe of Text.DateStyle.
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TextContents_compile_date_style(_ r: Recorder) {
    let reference = {

        let styles: [Text.DateStyle] = [.date, .time, .relative, .offset, .timer]
        let _: Bool = Text.DateStyle.date == Text.DateStyle.time
        let _: any Sendable.Type = Text.DateStyle.self
        let data = try JSONEncoder().encode(styles)
        let _: [Text.DateStyle] = try JSONDecoder().decode([Text.DateStyle].self, from: data)
    }
    _ = reference
    r.record("compiles", true)
}
