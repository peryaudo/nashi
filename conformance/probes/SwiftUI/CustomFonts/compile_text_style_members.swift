// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_CustomFonts_compile_text_style_members(_ r: Recorder) {
    let reference = {
        func requireCases<T: CaseIterable>(_ type: T.Type) {}
        func requireEquatable<T: Equatable>(_ type: T.Type) {}
        func requireHashable<T: Hashable>(_ type: T.Type) {}
        func requireSendable<T: Sendable>(_ type: T.Type) {}
        func requireMetatype<T: SendableMetatype>(_ type: T.Type) {}
        requireCases(Font.TextStyle.self)
        requireEquatable(Font.TextStyle.self)
        requireHashable(Font.TextStyle.self)
        requireSendable(Font.TextStyle.self)
        requireMetatype(Font.TextStyle.self)
        let _: [Font.TextStyle] = [.largeTitle, .title, .title2, .title3, .headline, .subheadline,
                                   .body, .callout, .footnote, .caption, .caption2]
        let _: [Font.TextStyle] = Font.TextStyle.allCases
    }
    _ = reference
    r.record("compiles", true)
}
