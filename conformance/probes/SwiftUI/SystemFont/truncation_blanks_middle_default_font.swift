// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal { var frames: [String: CGRect] = [:] }

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

@MainActor
private func frames<V: View>(_ content: V) -> [String: CGRect] {
    let journal = Journal()
    let host = UIHostingController(rootView: content
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.02)
    return journal.frames
}

// The shortened line beside every remainder of 8 to 13 characters of each end, with and without the blanks
// that stand at its cut, since a remainder that ends in a blank is also listed without it.
@MainActor
func probe_SwiftUI_SystemFont_truncation_blanks_middle_default_font(_ r: Recorder) {
    let string = "Notes on the garden plan for the spring"
    var candidates: [(String, String)] = []
    for front in 8...13 {
        for back in 8...13 {
            let head = String(string.prefix(front)), tail = String(string.suffix(back))
            candidates.append(("\(front)+\(back)", head + "\u{2026}" + tail))
        }
    }
    let found = frames(ZStack(alignment: .topLeading) {
        Text(verbatim: string).lineLimit(1).truncationMode(.middle).measured("cut")
            .frame(width: 190, alignment: .leading)
        ForEach(candidates, id: \.0) { name, remainder in
            Text(verbatim: remainder).fixedSize().measured(name)
        }
    })
    guard let cut = found["cut"] else {
        r.record("missing", true)
        return
    }
    func measurement(_ key: String, _ frame: CGRect, _ length: Int) {
        let width = Double(frame.width), height = Double(frame.height)
        r.record(key, text: TextMeasurement(lines: [.init(location: 0, length: length, width: width, height: height)],
                                            width: width, height: height))
    }
    measurement("cut", cut, string.count)
    var same: [String] = []
    for (name, remainder) in candidates {
        guard let frame = found[name] else { continue }
        measurement("kept" + name, frame, remainder.count)
        if abs(frame.width - cut.width) < 0.01 { same.append(name) }
    }
    r.record("remaindersAsWideAsTheCut", same)
}
