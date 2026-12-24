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
func probe_SwiftUI_SystemFont_named_app_font_text_sizes(_ r: Recorder) {
    let text = Text(verbatim: "Hamburgefons 0123")
    let systemFamily = UIFont.systemFont(ofSize: 12).familyName
    record(r, "system", text.font(.system(size: 17)))
    record(r, "familyAlone", text.font(.custom("SF Pro", size: 17)))
    record(r, "systemFamily", text.font(.custom(systemFamily, size: 17)))
    record(r, "systemFamilyBold", text.font(.custom(systemFamily, size: 17).weight(.bold)))
}
