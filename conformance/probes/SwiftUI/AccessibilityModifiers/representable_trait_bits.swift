// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

// A plain UIView of the probe's own, so that a written property can be read back by its tag.
private struct Native: UIViewRepresentable {
    let tag: Int
    var element = false
    var label: String?
    var value: String?
    var traits: UIAccessibilityTraits = []

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.tag = tag
        if element { view.isAccessibilityElement = true }
        if let label { view.accessibilityLabel = label }
        if let value { view.accessibilityValue = value }
        if !traits.isEmpty { view.accessibilityTraits = traits }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

@MainActor
private final class Stage {
    let window = UIWindow(frame: UIScreen.main.bounds)
    private let original: UIWindow?
    private let animations = UIView.areAnimationsEnabled
    private(set) var host: UIViewController?

    init() {
        let keys = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
        original = keys.count == 1 ? keys.first : nil
        UIView.setAnimationsEnabled(false)
    }

    func mount(_ content: some View, settle seconds: Double = 0.05) {
        let next = UIHostingController(rootView: content.environment(\.locale, Locale(identifier: "en_US")))
        host = next
        window.rootViewController = next
        window.makeKeyAndVisible()
        settle(seconds)
    }

    func settle(_ seconds: Double = 0.05) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: seconds)
        window.layoutIfNeeded()
    }

    func close() {
        window.isHidden = true
        window.rootViewController = nil
        host = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }

    // Records every view that is tagged, is an element, or holds a label, value, trait or element list.
    func read(_ r: Recorder, _ key: String) {
        var entries: [String] = []
        var frames: [[Double]] = []
        var elementFrames: [[Double]] = []
        var pending: [UIView] = host.map { [$0.view as UIView] } ?? []
        while let view = pending.popLast() {
            pending.append(contentsOf: view.subviews.reversed())
            let element = view.isAccessibilityElement
            let label: String? = view.accessibilityLabel
            let value: String? = view.accessibilityValue
            let traits = UInt64(view.accessibilityTraits.rawValue)
            let listed = view.accessibilityElements?.count ?? 0
            if view.tag == 0 && !element && label == nil && value == nil && traits == 0 && listed == 0 { continue }
            let name: String
            if view.tag != 0 {
                name = "tag" + String(view.tag)
            } else if view is UISwitch {
                name = "switch"
            } else if view is UISlider {
                name = "slider"
            } else if view is UILabel {
                name = "label"
            } else if view is UIImageView {
                name = "image"
            } else {
                name = "other"
            }
            var text = name + " element=" + String(element)
            text += " label=" + (label.map { "'" + $0 + "'" } ?? "nil")
            text += " value=" + (value.map { "'" + $0 + "'" } ?? "nil")
            text += " traits=" + String(traits) + " listed=" + String(listed)
            entries.append(text)
            let inWindow = view.convert(view.bounds, to: window)
            frames.append([Double(inWindow.minX), Double(inWindow.minY), Double(inWindow.width), Double(inWindow.height)])
            let own = view.accessibilityFrame
            elementFrames.append([Double(own.minX), Double(own.minY), Double(own.width), Double(own.height)])
        }
        r.record(key + ".entries", entries)
        if !frames.isEmpty {
            r.record(key + ".frames", frames, as: .geometry)
            r.record(key + ".elementFrames", elementFrames, as: .geometry)
        }
    }

    func tree(_ r: Recorder, _ key: String) {
        if let view = host?.view { r.snapshotCurrent(key + ".tree", view) }
    }
}

@MainActor
func probe_SwiftUI_AccessibilityModifiers_representable_trait_bits(_ r: Recorder) {
    let stage = Stage()
    defer { stage.close() }
    stage.mount(VStack(spacing: 1) {
        Native(tag: 1, element: true).accessibilityAddTraits(.allowsDirectInteraction).frame(width: 60, height: 6)
        Native(tag: 2, element: true).accessibilityAddTraits(.causesPageTurn).frame(width: 60, height: 6)
        Native(tag: 3, element: true).accessibilityAddTraits(.isButton).frame(width: 60, height: 6)
        Native(tag: 4, element: true).accessibilityAddTraits(.isHeader).frame(width: 60, height: 6)
        Native(tag: 5, element: true).accessibilityAddTraits(.isImage).frame(width: 60, height: 6)
        Native(tag: 6, element: true).accessibilityAddTraits(.isKeyboardKey).frame(width: 60, height: 6)
        Native(tag: 7, element: true).accessibilityAddTraits(.isLink).frame(width: 60, height: 6)
        Native(tag: 8, element: true).accessibilityAddTraits(.isModal).frame(width: 60, height: 6)
        Native(tag: 9, element: true).accessibilityAddTraits(.isSearchField).frame(width: 60, height: 6)
    })
    stage.read(r, "firstNine")
    stage.mount(VStack(spacing: 1) {
        Native(tag: 10, element: true).accessibilityAddTraits(.isSelected).frame(width: 60, height: 6)
        Native(tag: 11, element: true).accessibilityAddTraits(.isStaticText).frame(width: 60, height: 6)
        Native(tag: 12, element: true).accessibilityAddTraits(.isSummaryElement).frame(width: 60, height: 6)
        Native(tag: 13, element: true).accessibilityAddTraits(.isToggle).frame(width: 60, height: 6)
        Native(tag: 14, element: true).accessibilityAddTraits(.playsSound).frame(width: 60, height: 6)
        Native(tag: 15, element: true).accessibilityAddTraits(.startsMediaSession).frame(width: 60, height: 6)
        Native(tag: 16, element: true).accessibilityAddTraits(.updatesFrequently).frame(width: 60, height: 6)
        Native(tag: 17, element: true).accessibilityAddTraits(.isTabBar).frame(width: 60, height: 6)
    })
    stage.read(r, "lastEight")
}
