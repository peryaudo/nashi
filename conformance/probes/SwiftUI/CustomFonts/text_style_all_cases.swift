// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_CustomFonts_text_style_all_cases(_ r: Recorder) {
    let all = Font.TextStyle.allCases
    r.record("names", all.map { String(describing: $0) })
    r.record("distinct", Set(all).count)
    r.record("bodyEqualsBody", Font.TextStyle.body == Font.TextStyle.body)
    r.record("titleEqualsTitle2", Font.TextStyle.title == Font.TextStyle.title2)
}
