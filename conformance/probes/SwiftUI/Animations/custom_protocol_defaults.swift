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

/// Notes what the default members of the protocol answer while it is asked.
private struct Asker: CustomAnimation {
    let id: Int
    let notes = Cell<[String: Bool]?>(nil)
    static func == (lhs: Asker, rhs: Asker) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        if notes.value == nil {
            let speed = velocity(value: value, time: time, context: context)
            let merges = shouldMerge(previous: .linear, value: value, time: time, context: &context)
            notes.value = ["velocityIsNil": speed == nil, "merges": merges]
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
func probe_SwiftUI_Animations_custom_protocol_defaults(_ r: Recorder) {
    let asker = Asker(id: 1)
    let driver = Driver()
    mounted(Trigger(driver: driver, animation: Animation(asker))) { _ in
        driver.steps.first?()
        _ = ProbeRunLoop.run(until: { asker.notes.value != nil }, timeout: 0.5)
    }
    r.record("answers", asker.notes.value)
}
