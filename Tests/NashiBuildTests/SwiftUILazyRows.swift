// SPDX-License-Identifier: Apache-2.0
// A modifier on a ForEach in a lazy stack applies to each element (docs/spec/SwiftUI/ScrollContainers.md).
import SwiftUI
import UIKit

private struct Unchanged: ViewModifier {
    func body(content: Content) -> some View { content }
}

private struct Key: PreferenceKey {
    static var defaultValue: Int { 0 }
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

@MainActor private final class Tops {
    var values: [Int: CGFloat] = [:]
}

@main @MainActor struct LazyRows {
    static func check(_ name: String, _ modified: (ForEach<Range<Int>, Int, AnyView>) -> some View) {
        let tops = Tops()
        let rows = ForEach(0..<3, id: \.self) { index in
            AnyView(Color.red.frame(width: 50, height: 20).background {
                GeometryReader { geometry -> Color in
                    tops.values[index] = geometry.frame(in: .global).minY
                    return Color.clear
                }
            })
        }
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 400))
        window.rootViewController = UIHostingController(rootView: ScrollView {
            LazyVStack(spacing: 4) { modified(rows) }
        })
        window.isHidden = false
        window.layoutIfNeeded()
        window.isHidden = true
        let found = (0..<3).compactMap { tops.values[$0] }
        // Each element is a row of its own, so the stack's spacing is between them.
        precondition(found.count == 3 && found[1] - found[0] == 24 && found[2] - found[1] == 24, "\(name): \(found)")
    }

    static func main() {
        check("custom modifier") { $0.modifier(Unchanged()) }
        check("tag") { $0.tag(1) }
        check("badge") { $0.badge(1) }
        check("preference observer") { $0.onPreferenceChange(Key.self) { _ in } }
        check("transition") { $0.transition(.opacity) }
        check("refreshable") { $0.refreshable {} }
        check("list style") { $0.listStyle(.plain) }
    }
}
