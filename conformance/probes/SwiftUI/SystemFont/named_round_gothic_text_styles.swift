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
func probe_SwiftUI_SystemFont_named_round_gothic_text_styles(_ r: Recorder) {
    let text = Text(verbatim: "青い屋根の灯台 Hamburgefons 123")
    let font = Font.custom("HiraMaruProN-W4", fixedSize: 17)
    record(r, "plain", text.font(font))
    record(r, "bold", text.bold().font(font))
    record(r, "weightBold", text.font(font.weight(.bold)))
    record(r, "italic", text.italic().font(font))
}
