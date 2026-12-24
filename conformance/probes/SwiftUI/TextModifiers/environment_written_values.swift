// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
private func withFaces(_ r: Recorder, _ body: () -> Void) {
    let manager = FileManager.default
    var added: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    for name in ["BIZUDGothic-Regular", "LiberationSans"] {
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

private func gothic(_ size: CGFloat) -> Font { .custom("BIZUDGothic-Regular", fixedSize: size) }
private func sans(_ size: CGFloat) -> Font { .custom("LiberationSans", fixedSize: size) }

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

// Records each measured frame relative to the whole content, which is named "stack".
@MainActor
private func layout<V: View>(_ r: Recorder, _ key: String, _ content: V) {
    let journal = Journal()
    let host = UIHostingController(rootView: content.measured("stack")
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
    let names = journal.frames.keys.sorted()
    r.record(key + "_names", names)
    guard let origin = journal.frames["stack"] else { return }
    for name in names {
        let frame = journal.frames[name]!
        if name == "stack" {
            r.record(key + "_stack", [frame[2], frame[3]], as: .geometry)
        } else {
            r.record(key + "_" + name, [frame[0] - origin[0], frame[1] - origin[1], frame[2], frame[3]], as: .geometry)
        }
    }
}

// Mounts the content, so that the environment readers in it are evaluated.
@MainActor
private func mount<V: View>(_ content: V) {
    let host = UIHostingController(rootView: content.environment(\.locale, Locale(identifier: "en_US")))
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.02)
}

@MainActor
private final class Seen { var values: [String: String] = [:] }

private struct Reader: View {
    let seen: Seen
    let name: String
    @Environment(\.lineLimit) private var lineLimit
    @Environment(\.lineSpacing) private var lineSpacing
    @Environment(\.minimumScaleFactor) private var minimumScaleFactor
    @Environment(\.truncationMode) private var truncationMode
    @Environment(\.textCase) private var textCase
    var body: some View {
        seen.values[name] = describe(lineLimit, lineSpacing, minimumScaleFactor, truncationMode, textCase)
        return Color.clear.frame(width: 1, height: 1)
    }
}

private func describe(_ limit: Int?, _ spacing: CGFloat, _ factor: CGFloat,
                      _ mode: Text.TruncationMode, _ textCase: Text.Case?) -> String {
    let modeName: String
    switch mode {
    case .head: modeName = "head"
    case .middle: modeName = "middle"
    case .tail: modeName = "tail"
    default: modeName = "other"
    }
    let caseName: String
    switch textCase {
    case .some(.uppercase): caseName = "uppercase"
    case .some(.lowercase): caseName = "lowercase"
    case .none: caseName = "nil"
    default: caseName = "other"
    }
    let limitName = limit.map { String($0) } ?? "nil"
    return "limit=\(limitName) spacing=\(Double(spacing)) factor=\(Double(factor)) mode=\(modeName) case=\(caseName)"
}

@MainActor
func probe_SwiftUI_TextModifiers_environment_written_values(_ r: Recorder) {
    withFaces(r) {
    var values = EnvironmentValues()
    values.lineLimit = -2
    values.lineSpacing = -4
    values.minimumScaleFactor = 2
    values.truncationMode = .middle
    values.textCase = .lowercase
    r.record("written", describe(values.lineLimit, values.lineSpacing, values.minimumScaleFactor, values.truncationMode, values.textCase))
    layout(r, "set", Text(verbatim: "aaaa bbbb cccc dddd").measured("text")
        .frame(width: 95, alignment: .leading)
        .environment(\.lineLimit, 2).environment(\.lineSpacing, 6).font(gothic(20)))
    }
}
