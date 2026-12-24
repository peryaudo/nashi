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
func probe_SwiftUI_SystemFont_named_round_gothic_text_sizes(_ r: Recorder) {
    for size in [17, 28] {
        let font = Font.custom("HiraMaruProN-W4", fixedSize: CGFloat(size))
        record(r, "size\(size).one", Text(verbatim: "青い屋根の灯台 Abg 123").font(font))
        record(r, "size\(size).three", Text(verbatim: "山羊が坂を登る\nsecond line\n灯台守は眠らない").font(font))
    }
}
