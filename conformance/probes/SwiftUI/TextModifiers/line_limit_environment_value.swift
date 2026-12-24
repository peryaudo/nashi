// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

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
func probe_SwiftUI_TextModifiers_line_limit_environment_value(_ r: Recorder) {
let seen = Seen()
mount(VStack(spacing: 0) {
    Reader(seen: seen, name: "plain")
    Reader(seen: seen, name: "none").lineLimit(nil)
    Reader(seen: seen, name: "zero").lineLimit(0)
    Reader(seen: seen, name: "two").lineLimit(2)
    Reader(seen: seen, name: "closed").lineLimit(2...4)
    Reader(seen: seen, name: "from").lineLimit(2...)
    Reader(seen: seen, name: "through").lineLimit(...4)
    Reader(seen: seen, name: "reserved").lineLimit(2, reservesSpace: true)
    Reader(seen: seen, name: "unreserved").lineLimit(2, reservesSpace: false)
})
r.record("values", seen.values)
}
