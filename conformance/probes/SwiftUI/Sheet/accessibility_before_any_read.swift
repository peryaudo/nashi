// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private final class Journal: @unchecked Sendable {
    var readings: [String: [Bool]] = [:]
    var changes: [String] = []
    var writes: [Bool] = []
    var setShown: ((Bool) -> Void)?
    var setPath: (([Int]) -> Void)?
}

private struct Reader: View {
    let journal: Journal
    let name: String
    @Environment(\.accessibilityEnabled) private var enabled

    var body: some View {
        journal.readings[name, default: []].append(enabled)
        return Color.red
            .frame(width: 80, height: 40)
            .onChange(of: enabled) { _, next in journal.changes.append(name + ":" + String(next)) }
    }
}

private struct Owner: View {
    let journal: Journal
    @State private var shown = false
    @State private var path: [Int] = []

    var body: some View {
        let sheet = Binding(get: { shown }, set: { next in
            journal.writes.append(next)
            shown = next
        })
        journal.setShown = { sheet.wrappedValue = $0 }
        journal.setPath = { path = $0 }
        return NavigationStack(path: $path) {
            Reader(journal: journal, name: "root")
                .navigationDestination(for: Int.self) { _ in Reader(journal: journal, name: "pushed") }
        }
        .background { Reader(journal: journal, name: "host") }
        .sheet(isPresented: sheet) { Reader(journal: journal, name: "sheet") }
    }
}

// Reads the accessibility members of every view under the window, and of every view an element list names.
@MainActor
private func readElements(of window: UIWindow) {
    var kept: [UIView] = []
    var seen: Set<ObjectIdentifier> = []
    var pending: [UIView] = [window]
    while let view = pending.popLast(), kept.count < 2000 {
        guard seen.insert(ObjectIdentifier(view)).inserted else { continue }
        kept.append(view)
        _ = view.isAccessibilityElement
        for element in view.accessibilityElements ?? [] {
            if let listed = element as? UIView { pending.append(listed) }
        }
        let count = view.accessibilityElementCount()
        if count != NSNotFound, count > 0 {
            for index in 0..<min(count, 200) {
                if let element = view.accessibilityElement(at: index) as? UIView {
                    pending.append(element)
                }
            }
        }
        pending.append(contentsOf: view.subviews)
    }
}

private enum Step {
    case present
    case dismiss
    case push
    case pop
    case read
}

@MainActor
private func observe(_ r: Recorder, _ steps: [(String, Step)]) {
    let journal = Journal()
    let host = UIHostingController(rootView: Owner(journal: journal))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.setShown?(false)
        ProbeRunLoop.run(for: 0.05)
        journal.setShown = nil
        journal.setPath = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()

    func capture(_ phase: String) {
        r.record(phase + "Values", journal.readings.compactMapValues { $0.last })
        r.record(phase + "Readings", journal.readings)
        r.record(phase + "Changes", journal.changes)
        r.record(phase + "Presented", host.presentedViewController != nil)
    }
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
    }

    window.layoutIfNeeded()
    capture("mountedImmediate")
    settle()
    capture("mounted")
    for (phase, step) in steps {
        switch step {
        case .present: journal.setShown?(true)
        case .dismiss: journal.setShown?(false)
        case .push: journal.setPath?([1])
        case .pop: journal.setPath?([])
        case .read: readElements(of: window)
        }
        window.layoutIfNeeded()
        capture(phase + "Immediate")
        settle()
        capture(phase)
    }
    r.record("writes", journal.writes)

    // Read last, so that it is no read ahead of the values above.
    let plain = UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 20))
    r.record("plainElementsIsNil", plain.accessibilityElements == nil)
    r.record("plainElementsLength", plain.accessibilityElements?.count)
    r.record("plainElementCount", plain.accessibilityElementCount())
    r.record("plainFirstElementIsNil", plain.accessibilityElement(at: 0) == nil)
}

@MainActor
func probe_SwiftUI_Sheet_accessibility_before_any_read(_ r: Recorder) {
    observe(r, [
        ("pushed", .push),
        ("popped", .pop),
        ("sheet", .present),
        ("sheetDismissed", .dismiss),
        ("sheetAgain", .present),
        ("sheetRead", .read),
        ("sheetReadDismissed", .dismiss),
        ("pushedLater", .push),
        ("pushedRead", .read),
        ("poppedRead", .pop)
    ])
}
