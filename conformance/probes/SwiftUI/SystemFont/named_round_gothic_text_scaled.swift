// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func record<V: View>(_ r: Recorder, _ key: String, _ view: V) {
    let host = UIHostingController(rootView: view.environment(\.locale, Locale(identifier: "en_US")))
    let size = host.sizeThatFits(in: CGSize(width: 10000, height: 10000))
    r.record(key, [Double(size.width), Double(size.height)], as: .geometry)
}

@MainActor
func probe_SwiftUI_SystemFont_named_round_gothic_text_scaled(_ r: Recorder) {
    let text = Text(verbatim: "青い屋根の灯台 Abg 123")
        .font(.custom("HiraMaruProN-W4", size: 17, relativeTo: .body))
    record(r, "large", text.environment(\.sizeCategory, .large))
    record(r, "accessibility3", text.environment(\.sizeCategory, .accessibilityExtraLarge))
}
