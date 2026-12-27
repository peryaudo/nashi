// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var show: ((Bool) -> Void)?
    var appeared = 0
    var disappeared = 0
}

private struct Content: View {
    let journal: Journal
    let image: UIImage
    let explicit: Bool
    @State private var shown = false

    var body: some View {
        Color.red.frame(width: 120, height: 80)
            .overlay {
                if shown {
                    if explicit {
                        picture.transition(.opacity)
                    } else {
                        picture
                    }
                }
            }
            .onAppear {
                journal.show = { value in
                    withAnimation(.linear(duration: 0.12)) { shown = value }
                }
            }
    }

    private var picture: some View {
        Image(uiImage: image).resizable()
            .onAppear { journal.appeared += 1 }
            .onDisappear { journal.disappeared += 1 }
    }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    view.subviews.flatMap { [$0] + descendants($0) }
}

// The image views of the public class itself, in the order of the window's tree.
@MainActor
private func observe(_ r: Recorder, _ key: String, _ window: UIWindow, _ journal: Journal) {
    let images = descendants(window)
        .filter { String(describing: type(of: $0)) == "UIImageView" }
        .compactMap { $0 as? UIImageView }
    let frames = images.map { numbers($0.convert($0.bounds, to: window)) }
    r.record(key + "Frames", frames, as: frames.isEmpty ? .value : .geometry)
    r.record(key + "Hidden", images.map { $0.isHidden })
    r.record(key + "ImageMissing", images.map { $0.image == nil })
    r.record(key + "Appeared", journal.appeared)
    r.record(key + "Disappeared", journal.disappeared)
}

@MainActor
private func settle(_ window: UIWindow, _ time: Double) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: time)
    window.layoutIfNeeded()
}

@MainActor
func probe_SwiftUI_Covers_cover_overlay_image_transition(_ r: Recorder) {
    guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
        r.record("sceneAvailable", false)
        return
    }
    let image = UIGraphicsImageRenderer(size: CGSize(width: 24, height: 16)).image { context in
        UIColor.blue.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 24, height: 16))
    }
    let original = scene.keyWindow
    let animations = UIView.areAnimationsEnabled
    defer {
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    for (key, explicit) in [("plain", false), ("opacity", true)] {
        let journal = Journal()
        let root = Color.white.fullScreenCover(isPresented: .constant(true)) {
            Content(journal: journal, image: image, explicit: explicit)
        }
        let host = UIHostingController(rootView: root)
        // The cover comes up without animation; only the toggles are animated.
        UIView.setAnimationsEnabled(false)
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer {
            host.dismiss(animated: false)
            journal.show = nil
            window.isHidden = true
            window.rootViewController = nil
        }
        settle(window, 0.05)
        UIView.setAnimationsEnabled(true)
        r.record(key + "Presented", host.presentedViewController != nil)
        observe(r, key + "Before", window, journal)
        journal.show?(true)
        settle(window, 0.04)
        observe(r, key + "Inserting", window, journal)
        settle(window, 0.14)
        observe(r, key + "Inserted", window, journal)
        journal.show?(false)
        settle(window, 0.04)
        observe(r, key + "Removing", window, journal)
        settle(window, 0.14)
        observe(r, key + "Removed", window, journal)
    }
}
