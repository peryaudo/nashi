// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


private struct Key: PreferenceKey {
    static let defaultValue: [Int] = []
    nonisolated(unsafe) static var log: [[[Int]]] = []
    static func reduce(value: inout [Int], nextValue: () -> [Int]) {
        let next = nextValue()
        log.append([value, next])
        value += next
    }
}

@MainActor
func probe_SwiftUI_ViewCore_preference_reduce_order(_ r: Recorder) {
    let previous = Key.log
    Key.log = []
    defer { Key.log = previous }
    var events: [[Int]] = []
    let host = UIHostingController(rootView: Group {
        Color.clear.preference(key: Key.self, value: [1])
        Color.clear
        Color.clear.preference(key: Key.self, value: [2])
        Color.clear.preference(key: Key.self, value: [3])
    }.onPreferenceChange(Key.self) { events.append($0) })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record("calls", Key.log)
    r.record("events", events)
}
