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

private struct Subject: View {
    let driver: Driver
    let measured: Cell<[Double]>
    @State private var changed = false
    var body: some View {
        driver.steps = [{ withAnimation(.linear(duration: 0.1).repeatForever()) { changed = true } }]
        return Color(UIColor.red)
            .background {
                GeometryReader { proxy in
                    let _ = measured.value = [Double(proxy.size.width), Double(proxy.size.height)]
                    Color.clear
                }
            }
            .frame(width: changed ? 110 : 30, height: 30)
    }
}

@MainActor
func probe_SwiftUI_Animations_rest_repeat_forever_model(_ r: Recorder) {
    let measured = Cell<[Double]>([0])
    let driver = Driver()
    mounted(Subject(driver: driver, measured: measured)) { _ in
        driver.steps.first?()
        ProbeRunLoop.run(for: 0.45)
    }
    r.record("measured", measured.value, as: .geometry)
}
