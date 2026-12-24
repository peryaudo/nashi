// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal { var frames: [String: [Double]] = [:] }

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}


@MainActor
func probe_SwiftUI_SystemFont_fonts_omitted_weight_in_header(_ r: Recorder) {
    let journal = Journal()
    let list = List {
        Section {
            Text(verbatim: "Row")
        } header: {
            VStack(spacing: 0) {
                Text(verbatim: "Hamburgefons").font(.system(size: 24)).measured("omitted")
                Text(verbatim: "Hamburgefons").font(.system(size: 24, weight: .regular)).measured("regular")
                Text(verbatim: "Hamburgefons").font(.system(size: 24, weight: .semibold)).measured("semibold")
            }
        }
    }
    let host = UIHostingController(rootView: list.environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record("names", journal.frames.keys.sorted())
    for name in journal.frames.keys.sorted() {
        guard let frame = journal.frames[name] else { continue }
        r.record(name, text: TextMeasurement(lines: [.init(location: 0, length: 12, width: frame[2], height: frame[3])],
                                             width: frame[2], height: frame[3]))
    }
}
