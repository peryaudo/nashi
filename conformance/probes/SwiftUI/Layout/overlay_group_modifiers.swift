// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [[Double]]] = [:]
    static func reduce(value: inout [String: [[Double]]], nextValue: () -> [String: [[Double]]]) {
        value.merge(nextValue(), uniquingKeysWith: { $0 + $1 })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [[Double]]] = [:]
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [[
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
            ]]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background { Marker(name: name) }
    }
}

private struct Content: View {
    let horizontal: Bool
    let wrapped: Bool

    private var members: some View {
        Group {
            Color.red.frame(width: 20, height: 12).measured("first")
            Color(UIColor.blue).frame(width: 32, height: 18).measured("second")
        }
        .frame(width: 48, height: 30)
        .padding(5)
    }

    private var neighbor: some View {
        Color(UIColor.green).frame(width: 14, height: 10).measured("neighbor")
    }

    var body: some View {
        Color.clear.frame(width: 220, height: 180).measured("base")
            .overlay(alignment: .bottomTrailing) {
                if horizontal && wrapped {
                    HStack(spacing: 7) {
                        members.background { Marker(name: "groupBackground") }
                        neighbor
                    }.measured("stack")
                } else if horizontal {
                    HStack(spacing: 7) { members; neighbor }.measured("stack")
                } else if wrapped {
                    VStack(spacing: 7) {
                        members.background { Marker(name: "groupBackground") }
                        neighbor
                    }.measured("stack")
                } else {
                    VStack(spacing: 7) { members; neighbor }.measured("stack")
                }
            }
    }
}

@MainActor
private func capture(_ r: Recorder, horizontal: Bool, wrapped: Bool) {
    let journal = Journal()
    let host = UIHostingController(rootView: Content(horizontal: horizontal, wrapped: wrapped)
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.08)
    window.layoutIfNeeded()

    let frames = journal.frames
    let prefix = (horizontal ? "horizontal" : "vertical") + (wrapped ? ".wrapped" : ".plain")
    r.record(prefix + ".frames", frames, as: frames.isEmpty ? .value : .geometry)
    let axis = horizontal ? 0 : 1
    if let first = frames["first"]?.first, let second = frames["second"]?.first,
       let neighbor = frames["neighbor"]?.first {
        r.record(prefix + ".contentGaps", [
            second[axis] - first[axis] - first[axis + 2],
            neighbor[axis] - second[axis] - second[axis + 2]
        ], as: .geometry)
    }
}

@MainActor
func probe_SwiftUI_Layout_overlay_group_modifiers(_ r: Recorder) {
    for horizontal in [true, false] {
        for wrapped in [false, true] {
            capture(r, horizontal: horizontal, wrapped: wrapped)
        }
    }
}
