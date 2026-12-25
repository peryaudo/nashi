// SPDX-License-Identifier: Apache-2.0
// When a view under a transition is mounted and retired (docs/spec/SwiftUI/Transitions.md).
import SwiftUI
import UIKit

private func require(_ condition: Bool, _ message: String) {
    if !condition { fatalError(message) }
}

/// Stays half way until released.
private final class Dial: @unchecked Sendable {
    var released = false
}

private struct Held: CustomAnimation {
    let dial: Dial
    static func == (lhs: Held, rhs: Held) -> Bool { lhs.dial === rhs.dial }
    func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(dial)) }
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        if dial.released { return nil }
        var half = value
        half.scale(by: 0.5)
        return half
    }
}

@MainActor private final class Journal {
    var log: [String] = []
    var show: ((Bool) -> Void)?
    var read: CGFloat?
}

private struct Counted: View {
    let journal: Journal
    @State private var times = 0
    var body: some View {
        Color(UIColor.red).frame(width: 80, height: 40)
            .onAppear {
                times += 1
                journal.log.append("appear \(times)")
            }
            .onDisappear { journal.log.append("disappear \(times)") }
    }
}

private struct Screen: View {
    let journal: Journal
    @State private var shown = true
    var body: some View {
        journal.show = { shown = $0 }
        return VStack {
            if shown { Counted(journal: journal) }
            if shown {
                Color(UIColor.blue).frame(width: 80, height: 40)
                    .overlay(GeometryReader { proxy in
                        let _ = journal.read = proxy.frame(in: .global).minX
                        Color.clear
                    })
                    .transition(.move(edge: .leading))
                    .transition(.opacity)
            }
        }
    }
}

/// Where the only view of some content can go, leaving that content with nothing to draw.
private enum Around: CaseIterable {
    case overlay, overlayOfGroups, background, backgroundWithLayerGoingToo
}

private struct Named: View {
    let name: String
    let journal: Journal
    @State private var times = 0
    var body: some View {
        Color(UIColor.red).frame(width: 80, height: 40)
            .onAppear {
                times += 1
                journal.log.append("\(name) appear \(times)")
            }
            .onDisappear { journal.log.append("\(name) disappear \(times)") }
    }
}

private struct Emptied: View {
    let around: Around
    let journal: Journal
    @State private var shown = true
    private var only: some View { Group { if shown { Named(name: "content", journal: journal) } } }
    var body: some View {
        journal.show = { shown = $0 }
        return VStack {
            switch around {
            case .overlay: only.overlay { Color.clear }
            case .overlayOfGroups: Group { only }.overlay { Color.clear }
            case .background: only.background { Color.clear }
            case .backgroundWithLayerGoingToo:
                only.background { if shown { Named(name: "layer", journal: journal) } }
            }
            Color(UIColor.blue).frame(width: 80, height: 40)
        }
    }
}

@MainActor private func settle(_ window: UIWindow) {
    for _ in 0..<5 {
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
    }
}

@main @MainActor struct TransitionLifetimes {
    static func main() {
        if CommandLine.arguments.dropFirst().first == "nan-scale" { _ = AnyTransition.scale(scale: .nan) }
        if CommandLine.arguments.dropFirst().first == "infinite-anchor" {
            _ = AnyTransition.scale(scale: 1, anchor: UnitPoint(x: .infinity, y: 0))
        }
        let journal = Journal()
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Screen(journal: journal))
        window.makeKeyAndVisible()
        settle(window)
        require(journal.log == ["appear 1"], "mounting: \(journal.log)")

        // Without an animation the view goes at once.
        journal.show?(false)
        settle(window)
        require(journal.log == ["appear 1", "disappear 1"], "removal without animation: \(journal.log)")
        journal.show?(true)
        settle(window)
        require(journal.log == ["appear 1", "disappear 1", "appear 1"], "return without animation: \(journal.log)")

        // With one it stays mounted while it leaves, and coming back keeps its state.
        journal.log = []
        let still = journal.read!
        let first = Dial()
        withAnimation(Animation(Held(dial: first))) { journal.show?(false) }
        settle(window)
        require(journal.log == [], "held removal: \(journal.log)")
        // The inner transition counts, and a geometry reader finds the view where its move ends.
        require(journal.read == still - 80, "read while leaving: \(journal.read!) from \(still)")
        withAnimation(Animation(Held(dial: first))) { journal.show?(true) }
        settle(window)
        require(journal.log == [], "return while leaving: \(journal.log)")

        // It disappears when the animation of its removal ends.
        first.released = true
        settle(window)
        let second = Dial()
        withAnimation(Animation(Held(dial: second))) { journal.show?(false) }
        settle(window)
        require(journal.log == [], "held second removal: \(journal.log)")
        second.released = true
        settle(window)
        require(journal.log == ["disappear 1"], "removal ended: \(journal.log)")

        for around in Around.allCases {
            removalEnds(around, in: window)
        }
    }

    /// A removal with an animation ends, and the view that comes back is a new one.
    private static func removalEnds(_ around: Around, in window: UIWindow) {
        let journal = Journal()
        window.rootViewController = UIHostingController(rootView: Emptied(around: around, journal: journal))
        settle(window)
        // A layer around nothing is not drawn, so only the content is sure to say it left.
        let content = { journal.log.filter { $0.hasPrefix("content") } }
        require(content() == ["content appear 1"], "\(around) mounting: \(journal.log)")
        journal.log = []
        let dial = Dial()
        withAnimation(Animation(Held(dial: dial))) { journal.show?(false) }
        settle(window)
        require(content() == [], "\(around) held removal: \(journal.log)")
        dial.released = true
        settle(window)
        require(content() == ["content disappear 1"], "\(around) removal ended: \(journal.log)")
        journal.log = []
        journal.show?(true)
        settle(window)
        require(content() == ["content appear 1"], "\(around) return: \(journal.log)")
    }
}
