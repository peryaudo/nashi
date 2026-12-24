// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

/// A value behind a lock: an animation may be asked from any thread.
private final class Cell<T>: @unchecked Sendable {
    private let lock = ProbeLock()
    private var stored: T
    init(_ value: T) { stored = value }
    var value: T {
        get { lock.lock(); defer { lock.unlock() }; return stored }
        set { lock.lock(); defer { lock.unlock() }; stored = newValue }
    }
}

@MainActor
private final class Driver {
    var steps: [() -> Void] = []
}

/// Puts the content at the top left of a white full-screen window and hands the window over.
@MainActor
private func mounted<V: View>(_ content: V, _ body: (UIWindow) -> Void) {
    let page = ZStack(alignment: .topLeading) {
        Color(UIColor.white)
        content
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .ignoresSafeArea()
    let host = UIHostingController(rootView: page)
    let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    body(window)
}

private struct Request: Sendable {
    let name: String
    let animation: Animation
    let times: [Double]
    /// One context for all the times, in order, as consecutive frames would have it.
    var shared = false
    var amount = 1.0
}

private func evaluate<V: VectorArithmetic>(_ request: Request, _ context: AnimationContext<V>) -> [Double?] {
    var kept = context.withState(AnimationState<Double>())
    return request.times.map { time in
        var fresh = context.withState(AnimationState<Double>())
        if request.shared { return request.animation.animate(value: request.amount, time: time, context: &kept) }
        return request.animation.animate(value: request.amount, time: time, context: &fresh)
    }
}

/// An animation that, the first time it is asked, asks the requested animations for their values.
private struct Sampler: CustomAnimation {
    let id: Int
    let requests: [Request]
    let answers: Cell<[String: [Double?]]?>
    static func == (lhs: Sampler, rhs: Sampler) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        if answers.value == nil {
            var found: [String: [Double?]] = [:]
            for request in requests { found[request.name] = evaluate(request, context) }
            answers.value = found
        }
        return nil
    }
}

private struct Trigger: View {
    let driver: Driver
    let animation: Animation
    @State private var changed = false
    var body: some View {
        driver.steps = [{ withAnimation(animation) { changed = true } }]
        return Color(UIColor.red).frame(width: 60, height: 60).opacity(changed ? 0.25 : 1)
    }
}

@MainActor
private func sample(_ requests: [Request]) -> [String: [Double?]]? {
    let answers = Cell<[String: [Double?]]?>(nil)
    let driver = Driver()
    let animation = Animation(Sampler(id: 1, requests: requests, answers: answers))
    mounted(Trigger(driver: driver, animation: animation)) { _ in
        driver.steps.first?()
        _ = ProbeRunLoop.run(until: { answers.value != nil }, timeout: 0.5)
    }
    return answers.value
}

@MainActor
func probe_SwiftUI_Animations_ending_times_parameters(_ r: Recorder) {
    let grid: [Double] = (0...1000).map { Double($0) / 100 }
    let found = sample([
        Request(name: "critical", animation: .interpolatingSpring(stiffness: 100, damping: 20), times: grid),
        Request(name: "overdamped", animation: .interpolatingSpring(stiffness: 100, damping: 40), times: grid),
        Request(name: "light", animation: .interpolatingSpring(stiffness: 100, damping: 4), times: grid),
        Request(name: "massive", animation: .interpolatingSpring(mass: 2, stiffness: 100, damping: 10), times: grid),
        Request(name: "pushed", animation: .interpolatingSpring(stiffness: 100, damping: 10, initialVelocity: 8), times: grid),
        Request(name: "pulled", animation: .interpolatingSpring(stiffness: 100, damping: 20, initialVelocity: -8), times: grid),
        Request(name: "timed", animation: .interpolatingSpring(duration: 0.5, bounce: 0), times: grid),
        Request(name: "timedBouncy", animation: .interpolatingSpring(duration: 0.8, bounce: 0.3), times: grid),
        Request(name: "unargumentedLarge", animation: .spring(), times: grid, amount: 1000.0),
        Request(name: "unargumentedSmall", animation: .spring(), times: grid, amount: 0.01),
        Request(name: "bouncyLarge", animation: .bouncy, times: grid, amount: 1000.0),
        Request(name: "bouncySmall", animation: .bouncy, times: grid, amount: 0.01),
        Request(name: "responseLarge", animation: .spring(response: 0.5, dampingFraction: 0.825), times: grid, amount: 1000.0),
        Request(name: "responseSmall", animation: .spring(response: 0.5, dampingFraction: 0.825), times: grid, amount: 0.01),
        Request(name: "zeroUnargumented", animation: .spring(), times: [0.0, 0.5, 1.0], amount: 0.0),
        Request(name: "zeroResponse", animation: .spring(response: 0.5, dampingFraction: 0.825), times: [0.0, 0.5, 1.0], amount: 0.0)
    ])
    r.record("sampled", found != nil)
    for (name, values) in (found ?? [:]).sorted(by: { $0.key < $1.key }) where !name.hasPrefix("zero") {
        let end = values.firstIndex { $0 == nil }
        r.record(name + "FirstEndStep", end)
        r.record(name + "LastValue", end.flatMap { $0 > 0 ? values[$0 - 1] : nil })
    }
    r.record("zeroValues", found?.filter { $0.key.hasPrefix("zero") })
}
