// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private final class Journal: @unchecked Sendable {
    var reads: [String: [String]] = [:]
    var notes: [String: [String]] = [:]
    var actions: [String: () -> Void] = [:]
    func body(_ view: String, _ value: String = "") { reads[view, default: []].append(value) }
    func note(_ key: String, _ value: String) { notes[key, default: []].append(value) }
}

@MainActor
private func present<V: View>(_ root: V, _ journal: Journal, _ r: Recorder, steps: [(String, () -> Void)]) {
    let host = UIHostingController(rootView: root)
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.actions["close"]?()
        ProbeRunLoop.run(for: 0.05)
        journal.actions.removeAll()
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.1)
        window.layoutIfNeeded()
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle()
    r.record("mounted", journal.reads)
    for (phase, step) in steps {
        step()
        settle()
        r.record(phase, journal.reads)
        r.record(phase + "Presented", host.presentedViewController != nil)
    }
}

@Observable private final class Card {
    var title: String
    var revision = 0
    init(_ title: String) { self.title = title }
}

private struct Tile: View {
    let journal: Journal
    var label = "reader"
    @Environment(Card.self) private var model: Card?
    var body: some View {
        journal.body(label, model?.title ?? "nil")
        return Color.clear
    }
}

private struct Desk: View {
    let journal: Journal
    let card: Card
    @State private var open = false
    var body: some View {
        journal.actions["open"] = { open = true }
        journal.actions["close"] = { open = false }
        return VStack {
            Text("desk")
        }
        .sheet(isPresented: $open) { Tile(journal: journal, label: "inSheet") }
        .environment(card)
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_modal_tile_finds_provider(_ r: Recorder) {
    let journal = Journal()
    let card = Card("quartz")
    present(Desk(journal: journal, card: card), journal, r, steps: [
        ("opened", { journal.actions["open"]?() }),
        ("retitled", { card.title = "flint" })
    ])
}
