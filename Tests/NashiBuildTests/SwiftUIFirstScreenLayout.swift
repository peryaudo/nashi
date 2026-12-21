// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, next in next })
    }
}

@MainActor private final class Measurements {
    var frames: [String: CGRect] = [:]
}

private extension View {
    func measured(_ key: String) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [key: proxy.frame(in: .global)])
            }
        }
    }
}

@main @MainActor struct FirstScreenLayout {
    static func main() {
        groupModifiers()
        overlayAxes()
        navigationPlacement()
        initialSwitchFill()
    }

    private static func mounted<V: View>(_ root: V, check: @MainActor (UIHostingController<V>, UIWindow) -> Void) {
        let host = UIHostingController(rootView: root)
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        window.layoutIfNeeded()
        check(host, window)
    }

    private static func descendants<T: UIView>(_ root: UIView, of type: T.Type) -> [T] {
        (root as? T).map { [$0] } ?? root.subviews.flatMap { descendants($0, of: type) }
    }

    private static func groupModifiers() {
        let content = HStack(spacing: 5) {
            Group { Color.red; Color(UIColor.blue) }.frame(width: 23, height: 31).padding(4)
        }
        let host = UIHostingController(rootView: content)
        precondition(host.sizeThatFits(in: CGSize(width: 200, height: 200)) == CGSize(width: 67, height: 39))
    }

    private static func overlayAxes() {
        let read = Measurements()
        let content = Color.clear.frame(width: 120, height: 120).overlay(
            HStack(spacing: 7) {
                Group {
                    Color.red.frame(width: 21, height: 13).measured("left")
                    Color(UIColor.blue).frame(width: 21, height: 13).measured("right")
                }.padding(3).background { Color.clear }
            }
        ).overlay(
            VStack(spacing: 9) {
                Group {
                    Color.red.frame(width: 17, height: 19).measured("top")
                    Color(UIColor.blue).frame(width: 17, height: 19).measured("bottom")
                }.padding(2).background { Color.clear }
            }
        ).onPreferenceChange(Frames.self) { read.frames = $0 }
        mounted(content) { _, _ in
            let left = read.frames["left"]!, right = read.frames["right"]!
            let top = read.frames["top"]!, bottom = read.frames["bottom"]!
            precondition(right.minX - left.maxX == 14 && right.midY == left.midY)
            precondition(bottom.minY - top.maxY == 12 && bottom.midX == top.midX)
        }
    }

    private static func navigationPlacement() {
        @MainActor func layout<V: View>(_ root: V) -> CGRect {
            var placement = CGRect.zero
            mounted(root) { host, window in
                let bar = descendants(host.view, of: UINavigationBar.self).first!
                let frame = bar.convert(bar.bounds, to: window)
                precondition(window.safeAreaInsets.top > 0 && frame.height > 0)
                precondition(frame.minY >= window.safeAreaInsets.top)
                precondition(frame.maxY <= window.bounds.maxY - window.safeAreaInsets.bottom)
                precondition(!descendants(bar, of: UILabel.self).contains { $0.font.pointSize == 34 })
                let scroll = descendants(host.view, of: UIScrollView.self).first!
                precondition(descendants(scroll, of: UILabel.self).contains { $0.font.pointSize == 34 && $0.text == "Trees" })
                placement = scroll.convert(scroll.bounds, to: window)
                precondition(placement.height > 0)
            }
            return placement
        }
        let direct = NavigationStack { List { Text("Maple") }.navigationTitle("Trees") }.ignoresSafeArea()
        let show = true
        let conditional = NavigationStack {
            if show { List { Text("Maple") }.navigationTitle("Trees") }
        }.ignoresSafeArea()
        precondition(layout(direct) == layout(conditional))
    }

    private static func initialSwitchFill() {
        func content(_ on: Bool) -> some View { Toggle(isOn: .constant(on)) { Text("Sound") } }
        mounted(content(true)) { host, window in
            @MainActor func fill(expectedOn: Bool) -> UIImageView {
                let control = descendants(host.view, of: UISwitch.self).first!
                precondition(control.isOn == expectedOn)
                let images = descendants(control, of: UIImageView.self)
                return images.first { $0.bounds.width > control.bounds.width }!
            }
            let initial = fill(expectedOn: true)
            precondition(initial.isHidden && initial.frame.minX == 0)
            let background = initial.superview!.backgroundColor!
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            precondition(background.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
            precondition(abs(red - 52.0 / 255) < 0.00001 && abs(green - 199.0 / 255) < 0.00001 && abs(blue - 89.0 / 255) < 0.00001 && alpha == 1)
            host.rootView = content(false)
            window.layoutIfNeeded()
            let off = fill(expectedOn: false)
            precondition(!off.isHidden && off.frame.minX < 0 && off.superview?.backgroundColor == nil)
            host.rootView = content(true)
            window.layoutIfNeeded()
            let on = fill(expectedOn: true)
            precondition(!on.isHidden && on.frame.minX == 0 && on.superview?.backgroundColor == nil)
        }
    }
}
