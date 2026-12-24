// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
private func withFaces(_ r: Recorder, _ names: [String], _ body: () -> Void) {
    let manager = FileManager.default
    var added: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    for name in names {
        let file = name == "LiberationSans" ? "LiberationSans-Regular" : name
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
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) { added.append(url) }
        guard UIFont(name: name, size: 20)?.fontName == name else {
            r.record("testFontAvailable", false); return
        }
    }
    r.record("testFontAvailable", true)
    body()
}

@MainActor
private func fitted<V: View>(_ view: V) -> CGSize {
    let host = UIHostingController(rootView: view.environment(\.locale, Locale(identifier: "en_US")))
    return host.sizeThatFits(in: CGSize(width: 100000, height: 100000))
}

@MainActor
private func pair<V: View>(_ view: V) -> [Double] {
    let size = fitted(view)
    return [Double(size.width), Double(size.height)]
}

@MainActor
private func record<V: View>(_ r: Recorder, _ key: String, _ view: V) {
    r.record(key, pair(view), as: .geometry)
}

@MainActor
func probe_SwiftUI_CustomFonts_custom_bold_with_bold_face(_ r: Recorder) {
    withFaces(r, ["LiberationSans", "LiberationSans-Bold"]) {
        let string = "Hamburgefons WWW"
        let font = Font.custom("LiberationSans", fixedSize: 40)
        record(r, "plain", Text(verbatim: string).font(font))
        record(r, "fontBold", Text(verbatim: string).font(font.bold()))
        record(r, "textBold", Text(verbatim: string).font(font).bold())
        record(r, "textBoldTrue", Text(verbatim: string).font(font).bold(true))
        record(r, "viewBold", Text(verbatim: string).font(font).environment(\.locale, Locale(identifier: "en_US")).bold())
        record(r, "weightBold", Text(verbatim: string).font(font.weight(.bold)))
    }
}
