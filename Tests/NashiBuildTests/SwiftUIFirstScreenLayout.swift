// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [CGRect]] = [:]
    static func reduce(value: inout [String: [CGRect]], nextValue: () -> [String: [CGRect]]) {
        value.merge(nextValue(), uniquingKeysWith: { $0 + $1 })
    }
}

@MainActor private final class Measurements {
    var frames: [String: [CGRect]] = [:]
}

private extension View {
    func measured(_ key: String) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [key: [proxy.frame(in: .global)]])
            }
        }
    }
}

@main @MainActor struct FirstScreenLayout {
    static func main() {
        groupModifiers()
        overlayAxes()
        groupBackgroundControls()
        navigationPlacement()
        switchFillTransitions()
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
                }.padding(3).background { Color.clear.measured("horizontalBackground") }
                Color.red.frame(width: 15, height: 13).measured("horizontalNeighbor")
            }
        ).overlay(
            VStack(spacing: 9) {
                Group {
                    Color.red.frame(width: 17, height: 19).measured("top")
                    Color(UIColor.blue).frame(width: 17, height: 19).measured("bottom")
                }.padding(2).background { Color.clear.measured("verticalBackground") }
                Color.red.frame(width: 17, height: 11).measured("verticalNeighbor")
            }
        ).onPreferenceChange(Frames.self) { read.frames = $0 }
        mounted(content) { _, _ in
            let left = read.frames["left"]!.first!, right = read.frames["right"]!.first!
            let top = read.frames["top"]!.first!, bottom = read.frames["bottom"]!.first!
            precondition(right.minX - left.maxX == 13 && right.midY == left.midY)
            precondition(read.frames["horizontalNeighbor"]!.first!.minX - right.maxX == 10)
            precondition(read.frames["horizontalBackground"]! == [left.insetBy(dx: -3, dy: -3), right.insetBy(dx: -3, dy: -3)])
            precondition(bottom.minY - top.maxY == 13 && bottom.midX == top.midX)
            precondition(read.frames["verticalNeighbor"]!.first!.minY - bottom.maxY == 11)
            precondition(read.frames["verticalBackground"]! == [top.insetBy(dx: -2, dy: -2), bottom.insetBy(dx: -2, dy: -2)])
        }
    }

    private static func groupBackgroundControls() {
        let content = VStack(spacing: 12) {
            Group {
                Color.clear.frame(width: 100, height: 36)
                Color.clear.frame(width: 100, height: 36)
            }.background {
                Toggle(isOn: .constant(false)) { Color.clear.frame(width: 20, height: 12) }
            }
        }
        mounted(content) { host, window in
            let switches = descendants(host.view, of: UISwitch.self)
            precondition(switches.count == 2 && switches[0] !== switches[1])
            let first = switches[0].convert(switches[0].bounds, to: window)
            let second = switches[1].convert(switches[1].bounds, to: window)
            precondition(second.minY - first.minY == 48 && first.minX == second.minX)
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

    private static func switchFillTransitions() {
        func content(_ on: Bool) -> some View { Toggle(isOn: .constant(on)) { Text("Sound") } }
        for initialOn in [false, true] {
            mounted(content(initialOn)) { host, window in
                let initialControl = descendants(host.view, of: UISwitch.self).first!
                @MainActor func fill(expectedOn: Bool) -> UIImageView {
                    let control = descendants(host.view, of: UISwitch.self).first!
                    precondition(control === initialControl && control.isOn == expectedOn)
                    let images = descendants(control, of: UIImageView.self)
                    let fill = images.first { $0.bounds.width > control.bounds.width }!
                    let expectedX = expectedOn ? CGFloat.zero : -9 * control.bounds.width
                    precondition(fill.frame == CGRect(x: expectedX, y: 0, width: 10 * control.bounds.width, height: 31))
                    precondition(fill.alpha == 1)
                    return fill
                }
                let initial = fill(expectedOn: initialOn)
                precondition(initial.isHidden)
                if initialOn {
                    let background = initial.superview!.backgroundColor!
                    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                    precondition(background.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
                    precondition(abs(red - 52.0 / 255) < 0.00001 && abs(green - 199.0 / 255) < 0.00001 && abs(blue - 89.0 / 255) < 0.00001 && alpha == 1)
                } else {
                    precondition(initial.superview?.backgroundColor == nil)
                }
                host.rootView = content(!initialOn)
                window.layoutIfNeeded()
                let changed = fill(expectedOn: !initialOn)
                precondition(!changed.isHidden && changed.superview?.backgroundColor == nil)
                host.rootView = content(initialOn)
                window.layoutIfNeeded()
                let returned = fill(expectedOn: initialOn)
                precondition(!returned.isHidden && returned.superview?.backgroundColor == nil)
            }
        }
    }
}
