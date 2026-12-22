// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var replace: ((Int) -> Void)?
    var add: (() -> Void)?
    var reveal: (() -> Void)?
    var screenShown = false
    var buttonShown = false
    var listShown = false
    var rowsShown = 0
    var text = ""

    var binding: Binding<String> {
        Binding(get: { self.text }, set: { self.text = $0 })
    }
}

private final class Turn: @unchecked Sendable {
    var done = false
}

/// Gives what an event left queued time to run before the next reading: eight times a block in turn on the
/// main run loop, a further short run of the loop, then layout.
@MainActor
private func settle(_ window: UIWindow) {
    for _ in 0..<8 {
        let turn = Turn()
        RunLoop.main.perform { turn.done = true }
        ProbeRunLoop.run(until: { turn.done }, timeout: 0.1)
        ProbeRunLoop.run(for: 0.01)
        window.layoutIfNeeded()
    }
}

private struct Screen: View {
    let journal: Journal
    @State var loaded = false
    @State var count = 0
    @State var button = false

    var body: some View {
        journal.replace = { rows in
            loaded = true
            count = rows
        }
        journal.add = { count = 2 }
        journal.reveal = { button = true }
        return NavigationStack {
            content
                .toolbar {
                    ToolbarItem {
                        if button {
                            Button(action: {}, label: { Text("Go").onAppear { journal.buttonShown = true } })
                        }
                    }
                }
                .navigationTitle("Root")
        }
    }

    @ViewBuilder private var content: some View {
        if !loaded {
            ProgressView()
                .onAppear { journal.screenShown = true }
        } else {
            List {
                ForEach(0..<count, id: \.self) { _ in
                    Color.red.frame(height: 44).onAppear { journal.rowsShown += 1 }
                }
            }
            .onAppear { journal.listShown = true }
            .searchable(text: journal.binding)
        }
    }
}

@MainActor
func probe_SwiftUI_SystemFont_arriving_search_seen_button_order_of_appearance(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Screen(journal: journal)
        .environment(\.locale, Locale(identifier: "en_US")))
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    r.record("screenUp", ProbeRunLoop.run(until: { journal.screenShown }, timeout: 0.4))
    settle(window)
    journal.reveal?()
    r.record("buttonAppeared", ProbeRunLoop.run(until: { journal.buttonShown }, timeout: 0.4))
    settle(window)
    r.record("buttonAppearedBeforeList", journal.buttonShown && !journal.listShown)
    journal.replace?(0)
    r.record("listAppeared", ProbeRunLoop.run(until: { journal.listShown }, timeout: 0.4))
    settle(window)
    journal.add?()
    r.record("rowsAppeared", ProbeRunLoop.run(until: { journal.rowsShown >= 2 }, timeout: 0.4))
    settle(window)
}
