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
private final class Journal {
    var frames: [String: [Double]] = [:]
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
    }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ label: String, _ root: V) {
    let journal = Journal()
    let host = UIHostingController(rootView: root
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
    window.layoutIfNeeded()
    if journal.frames.isEmpty { r.record(label, journal.frames) }
    else { r.record(label, journal.frames, as: .geometry) }
}

@MainActor private var block: some View { Color.red.frame(width: 12, height: 20) }

@MainActor
private func withFace(_ r: Recorder, _ file: String, _ name: String, _ observe: () -> Void) {
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: file, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + file + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: name, size: 20)?.fontName == name else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

@MainActor
func probe_SwiftUI_Text_stack_spacing_row_biz(_ r: Recorder) {
    withFace(r, "BIZUDGothic-Regular", "BIZUDGothic-Regular") {
        for size in [10.0, 20, 100] as [CGFloat] {
            observe(r, "size" + String(Int(size)), HStack {
                block.measured("before")
                Text(verbatim: "Ag").font(.custom("BIZUDGothic-Regular", fixedSize: size)).fixedSize().measured("text")
                block.measured("after")
            }.measured("stack"))
        }
        let size: CGFloat = 20
        observe(r, "threeLines", HStack {
                block.measured("before")
                Text(verbatim: "Ag\nAg\nAg").font(.custom("BIZUDGothic-Regular", fixedSize: size)).fixedSize().measured("text")
                block.measured("after")
            }.measured("stack"))
    }
}
