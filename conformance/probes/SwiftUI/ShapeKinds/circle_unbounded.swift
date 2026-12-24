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
    var advance: (() -> Void)?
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
private func observe<V: View>(_ r: Recorder, _ label: String, _ root: V, proposals: [CGSize] = []) {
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
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    r.record(label + "Frames", journal.frames, as: .geometry)
    for (index, proposal) in proposals.enumerated() {
        let size = host.sizeThatFits(in: proposal)
        r.record(label + "Fit" + String(index), [Double(size.width), Double(size.height)], as: .geometry)
    }
}

@MainActor
private func withFace(_ r: Recorder, _ observe: () -> Void) {
    let name = "BIZUDGothic-Regular"
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: name, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + name + ".ttf")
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
func probe_SwiftUI_ShapeKinds_circle_unbounded(_ r: Recorder) {
    observe(r, "both", Circle().measured("shape").fixedSize().measured("outer"))
    observe(r, "wide", Circle().measured("shape").fixedSize(horizontal: true, vertical: false)
        .frame(height: 57).measured("outer"))
    observe(r, "tall", Circle().measured("shape").fixedSize(horizontal: false, vertical: true)
        .frame(width: 73).measured("outer"))
    withFace(r) {
        let face = Font.custom("BIZUDGothic-Regular", fixedSize: 20)
        let words = "alpha beta gamma delta epsilon"
        observe(r, "textWrap", Text(verbatim: words).measured("text").fixedSize(horizontal: false, vertical: true)
            .frame(width: 130, height: 20).measured("outer").font(face))
        observe(r, "textLine", Text(verbatim: words).measured("text").fixedSize()
            .frame(width: 90, height: 50).measured("outer").font(face))
        observe(r, "textColumn", VStack {
            Text(verbatim: words).fixedSize(horizontal: false, vertical: true).measured("first")
            Text(verbatim: "zeta").measured("second")
            Rectangle().measured("rest")
        }.measured("stack").frame(width: 130, height: 180).font(face))
        observe(r, "textRow", HStack {
            Text(verbatim: "alpha beta").fixedSize().measured("first")
            Text(verbatim: "gamma delta").measured("second")
        }.measured("stack").frame(width: 170, height: 90).font(face))
        observe(r, "group", VStack(spacing: 5) {
            Group {
                Text(verbatim: words).measured("text")
                Rectangle().measured("block")
            }.fixedSize()
        }.measured("stack").frame(width: 130, height: 180).font(face))
        observe(r, "groupVertical", HStack {
            Group {
                Text(verbatim: words).measured("text")
                Circle().measured("round")
            }.fixedSize(horizontal: false, vertical: true)
        }.measured("stack").frame(width: 170, height: 40).font(face))
    }
}
