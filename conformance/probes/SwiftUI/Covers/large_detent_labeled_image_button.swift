// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var writes: [Bool] = []
    var taps = 0
    var frame: [Double] = []
    var show: (() -> Void)?
}

private struct Root: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        let binding = Binding(get: { shown }, set: { next in
            journal.writes.append(next)
            shown = next
        })
        journal.show = { shown = true }
        return Color.clear.sheet(isPresented: binding) {
            Color.clear
                .overlay(alignment: .topTrailing) {
                    Button {
                        journal.taps += 1
                        binding.wrappedValue = false
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Close panel")
                    .background {
                        GeometryReader { proxy in
                            let rect = proxy.frame(in: .global)
                            let _ = journal.frame = [Double(rect.minX), Double(rect.minY),
                                                     Double(rect.width), Double(rect.height)]
                            Color.clear
                        }
                    }
                }
                .presentationDetents([.large])
        }
    }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func subtree(_ view: UIView) -> [UIView] {
    if view.isHidden || view.alpha < 0.01 { return [] }
    return [view] + view.subviews.flatMap { subtree($0) }
}

// On iOS the elements of SwiftUI content are objects that are no views; where NSObject has no
// accessibility members, they are views.
#if canImport(Darwin)
private typealias Element = NSObject
#else
private typealias Element = UIView
#endif

@MainActor
private func elements(_ root: UIView) -> [Element] {
    var found: [Element] = []
    var seen: Set<ObjectIdentifier> = []
    var pending: [Element] = [root]
    while !pending.isEmpty, seen.count < 500 {
        let next = pending.removeFirst()
        guard seen.insert(ObjectIdentifier(next)).inserted else { continue }
        if let view = next as? UIView, view.isHidden || view.alpha < 0.01 { continue }
        if next.isAccessibilityElement {
            found.append(next)
            continue
        }
        if let listed = next.accessibilityElements, !listed.isEmpty {
            pending.append(contentsOf: listed.compactMap { $0 as? Element })
            continue
        }
        let count = next.accessibilityElementCount()
        if count != NSNotFound, count > 0 {
            for index in 0..<min(count, 50) {
                if let element = next.accessibilityElement(at: index) as? Element { pending.append(element) }
            }
            continue
        }
        if let view = next as? UIView { pending.append(contentsOf: view.subviews) }
    }
    return found
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

@MainActor
func probe_SwiftUI_Covers_large_detent_labeled_image_button(_ r: Recorder) {
    let journal = Journal()
    let controller = UIHostingController(rootView: Root(journal: journal)
        .environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        controller.dismiss(animated: false)
        ProbeRunLoop.run(for: 0.05)
        journal.show = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)
    journal.show?()
    settle(window)
    settle(window)

    r.record("presented", controller.presentedViewController != nil)
    r.record("buttonFrameInView", journal.frame, as: journal.frame.isEmpty ? .value : .geometry)

    // The accessibility hierarchy, from the window down.
    let found = elements(window).filter { $0.accessibilityLabel == "Close panel" }
    r.record("elementMatches", found.count)
    r.record("elementButton", found.map { $0.accessibilityTraits.contains(.button) })
    let frames = found.map { numbers($0.accessibilityFrame) }
    r.record("elementFrames", frames, as: frames.isEmpty ? .value : .geometry)

    // The views of the in-process tree that carry the label themselves.
    let views = subtree(window).filter { $0.accessibilityLabel == "Close panel" }
    r.record("viewMatches", views.count)
    let viewFrames = views.map { numbers($0.convert($0.bounds, to: window)) }
    r.record("viewFrames", viewFrames, as: viewFrames.isEmpty ? .value : .geometry)

    // Hittable: the hit test at the middle of the element found by the label ends inside the sheet.
    if let element = found.first, let sheet = controller.presentedViewController?.view {
        let rect = element.accessibilityFrame
        let hit = window.hitTest(CGPoint(x: rect.midX, y: rect.midY), with: nil)
        r.record("hitInsideSheet", hit?.isDescendant(of: sheet) ?? false)
    }

    r.record("activated", found.first?.accessibilityActivate())
    settle(window)
    settle(window)
    r.record("taps", journal.taps)
    r.record("writes", journal.writes)
    r.record("presentedAfter", controller.presentedViewController != nil)
}
