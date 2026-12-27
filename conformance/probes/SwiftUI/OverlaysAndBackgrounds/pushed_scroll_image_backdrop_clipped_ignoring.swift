// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

@Observable
private final class Model {
    var path: [Int] = []
}

// Twice as wide as tall, so that filling a tall page overflows it sideways.
private func picture() -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: CGSize(width: 40, height: 20), format: format).image { context in
        UIColor(red: 1, green: 0, blue: 0, alpha: 1).setFill()
        context.fill(CGRect(x: 0, y: 0, width: 40, height: 20))
    }
}

private struct Destination: View {
    let image: UIImage

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { _ in
                    Color.clear.frame(height: 40)
                }
            }
        }
        .background(alignment: .center) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
        }
        .navigationTitle("Detail")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct Root: View {
    let image: UIImage
    @Bindable var model: Model

    var body: some View {
        NavigationStack(path: $model.path) {
            Color.clear.navigationDestination(for: Int.self) { _ in
                Destination(image: image)
            }
        }
    }
}

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

// Depth below the root, frame in the window, alpha, clipsToBounds and isHidden of each view, in tree order. The bars
// of the navigation stack are left out with all they hold.
@MainActor
private func walk(_ view: UIView, _ depth: Int, _ window: UIWindow, _ all: inout [[Double]], _ images: inout [[Double]]) {
    if view is UINavigationBar { return }
    let frame = view.convert(view.bounds, to: window)
    let row: [Double] = [Double(depth), Double(frame.minX), Double(frame.minY), Double(frame.width),
                         Double(frame.height), Double(view.alpha), view.clipsToBounds ? 1 : 0, view.isHidden ? 1 : 0]
    all.append(row)
    if view is UIImageView { images.append(row) }
    for child in view.subviews { walk(child, depth + 1, window, &all, &images) }
}

@MainActor
func probe_SwiftUI_OverlaysAndBackgrounds_pushed_scroll_image_backdrop_clipped_ignoring(_ r: Recorder) {
    let model = Model()
    let controller = UIHostingController(rootView: Root(image: picture(), model: model)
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
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window, 0.08)
    model.path = [1]
    settle(window, 0.4)
    var all: [[Double]] = []
    var images: [[Double]] = []
    walk(window, 0, window, &all, &images)
    r.record("viewCount", all.count)
    r.record("views", all, as: .geometry)
    r.record("imageViewCount", images.count)
    if !images.isEmpty { r.record("imageViews", images, as: .geometry) }
}
