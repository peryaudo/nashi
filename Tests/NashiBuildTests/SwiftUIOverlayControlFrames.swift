// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue()) { $1 }
    }
}

private struct NarrowestWidth: PreferenceKey {
    static let defaultValue: CGFloat = 300
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        let next = nextValue()
        if next > 40 { value = min(value, next) }
    }
}

@MainActor private final class Measurements {
    var frames: [String: CGRect] = [:]
    var values: [String: Int] = [:]
}

private struct Number: PreferenceKey {
    static let defaultValue = 0
    static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
}

private struct Wrapping: ViewModifier {
    // A body other than the bare content, so that the content is built through its placeholder.
    func body(content: Content) -> some View { content.padding(0) }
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

private struct WidthFollowingPanel: View {
    @State private var width: CGFloat = 300
    var body: some View {
        VStack {
            Color.red.frame(width: 90, height: 10)
            HStack(spacing: 0) {
                Color.red.frame(width: 16, height: 10)
                Slider(value: .constant(0.5), in: 0...1)
                    .background { GeometryReader { Color.clear.preference(key: NarrowestWidth.self, value: $0.size.width) } }
                    .frame(maxWidth: width, alignment: .trailing)
            }
        }
        .onPreferenceChange(NarrowestWidth.self) { width = $0 }
    }
}

@main @MainActor struct OverlayControlFrames {
    static func main() {
        verticalStackKeepsItsProposal()
        horizontalStackKeepsItsProposal()
        overlayControlsFollowTheNarrowProposal()
        controlCornersAreRoundedToPixels()
        preferencesPassModifierContent()
        preferencesPassAspectRatio()
        aspectRatioPassesItsOwnProposal()
    }

    private static func mounted<V: View>(_ root: V, check: @MainActor (UIWindow) -> Void) {
        let host = UIHostingController(rootView: root)
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        for _ in 0..<3 {
            window.layoutIfNeeded()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
        }
        check(window)
    }

    private static func descendants<T: UIView>(_ root: UIView, of type: T.Type) -> [T] {
        (root as? T).map { [$0] } ?? root.subviews.flatMap { descendants($0, of: type) }
    }

    private static func close(_ lhs: CGFloat, _ rhs: CGFloat) -> Bool { abs(lhs - rhs) < 0.001 }

    private static func verticalStackKeepsItsProposal() {
        let read = Measurements()
        let content = VStack {
            Color.red.frame(width: 90, height: 10).measured("rigid")
            Color.red.frame(height: 10).padding(.horizontal, 3).measured("flexible")
        }
        .frame(width: 40, height: 60)
        .onPreferenceChange(Frames.self) { read.frames = $0 }
        mounted(content) { _ in
            let rigid = read.frames["rigid"]!, flexible = read.frames["flexible"]!
            precondition(close(rigid.width, 90))
            precondition(close(flexible.width, 40), "\(flexible)")
            precondition(close(flexible.midX, rigid.midX))
        }
    }

    private static func horizontalStackKeepsItsProposal() {
        let read = Measurements()
        let content = HStack {
            Color.red.frame(width: 10, height: 90).measured("rigid")
            Color.red.frame(width: 10).measured("flexible")
        }
        .frame(width: 60, height: 40)
        .onPreferenceChange(Frames.self) { read.frames = $0 }
        mounted(content) { _ in
            let rigid = read.frames["rigid"]!, flexible = read.frames["flexible"]!
            precondition(close(rigid.height, 90))
            precondition(close(flexible.height, 40), "\(flexible)")
            precondition(close(flexible.midY, rigid.midY))
        }
    }

    private static func overlayControlsFollowTheNarrowProposal() {
        let read = Measurements()
        let content = Color.clear.frame(width: 50, height: 50)
            .overlay(WidthFollowingPanel(), alignment: .bottomTrailing)
            .measured("base")
            .onPreferenceChange(Frames.self) { read.frames = $0 }
        mounted(content) { window in
            let sliders = descendants(window, of: UISlider.self)
            precondition(sliders.count == 1)
            let frame = sliders[0].convert(sliders[0].bounds, to: window)
            let base = read.frames["base"]!
            // The row is proposed the base's 50 points; 16 are taken by its neighbor.
            precondition(close(frame.width, 34), "\(frame)")
            // The 50-point row is centered in the 90-point stack, which ends where the base ends.
            precondition(close(frame.maxX, base.maxX - 20), "\(frame) \(base)")
        }
    }

    private static func controlCornersAreRoundedToPixels() {
        let read = Measurements()
        let content = Color.clear.frame(width: 44, height: 44)
            .overlay(Toggle(isOn: .constant(false)) { EmptyView() }.frame(width: 69).measured("toggle"))
            .onPreferenceChange(Frames.self) { read.frames = $0 }
        mounted(content) { window in
            let switches = descendants(window, of: UISwitch.self)
            precondition(switches.count == 1)
            let frame = switches[0].convert(switches[0].bounds, to: window)
            let toggle = read.frames["toggle"]!
            let scale = UIScreen.main.scale
            // The switch starts 61 points before the toggle's trailing edge, half way between pixels.
            let exact = toggle.maxX - 61
            precondition(!close((exact * scale).rounded(), exact * scale), "\(toggle)")
            precondition(close(frame.minX, (exact * scale).rounded() / scale), "\(frame) \(toggle)")
            precondition(close(frame.width, 63), "\(frame)")
        }
    }

    private static func preferencesPassModifierContent() {
        let read = Measurements()
        let content = Color.red
            .preference(key: Number.self, value: 7)
            .onPreferenceChange(Number.self) { read.values["inner"] = $0 }
            .modifier(Wrapping())
            .onPreferenceChange(Number.self) { read.values["outer"] = $0 }
        mounted(content) { _ in
            precondition(read.values == ["inner": 7, "outer": 7], "\(read.values)")
        }
    }

    private static func preferencesPassAspectRatio() {
        let read = Measurements()
        let content = Color.red
            .preference(key: Number.self, value: 7)
            .onPreferenceChange(Number.self) { read.values["inner"] = $0 }
            .aspectRatio(1, contentMode: .fit)
            .onPreferenceChange(Number.self) { read.values["outer"] = $0 }
        mounted(content) { _ in
            precondition(read.values == ["inner": 7, "outer": 7], "\(read.values)")
        }
    }

    private static func aspectRatioPassesItsOwnProposal() {
        let read = Measurements()
        let content = VStack { Color.red.measured("color") }
            .aspectRatio(2, contentMode: .fill)
            .frame(width: 40, height: 40)
            .onPreferenceChange(Frames.self) { read.frames = $0 }
        mounted(content) { _ in
            let color = read.frames["color"]!
            precondition(close(color.width, 80) && close(color.height, 40), "\(color)")
        }
    }
}
