// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_CustomFonts_custom_font_equality(_ r: Recorder) {
    let base = Font.custom("LiberationSans", size: 17)
    let same = Font.custom("LiberationSans", size: 17)
    r.record("sameArguments", base == same)
    r.record("sameHash", base.hashValue == same.hashValue)
    r.record("otherName", base == Font.custom("LiberationSans-Bold", size: 17))
    r.record("otherSize", base == Font.custom("LiberationSans", size: 18))
    r.record("relativeToBody", base == Font.custom("LiberationSans", size: 17, relativeTo: .body))
    r.record("relativeToTitle", base == Font.custom("LiberationSans", size: 17, relativeTo: .title))
    r.record("relativePair", Font.custom("LiberationSans", size: 17, relativeTo: .title)
        == Font.custom("LiberationSans", size: 17, relativeTo: .caption))
    r.record("fixedSize", base == Font.custom("LiberationSans", fixedSize: 17))
}
