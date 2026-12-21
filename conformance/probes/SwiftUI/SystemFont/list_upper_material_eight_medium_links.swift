// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func frame(_ view: UIView, in window: UIWindow) -> [Double] {
    let rect = view.convert(view.bounds, to: window)
    return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
func probe_SwiftUI_SystemFont_list_upper_material_eight_medium_links(_ r: Recorder) {
    let root = NavigationStack {
        List {
            ForEach(0..<8, id: \.self) { index in
                NavigationLink(value: index) { Color.red.frame(height: 60) }
            }
        }
        .navigationDestination(for: Int.self) { _ in EmptyView() }
        .navigationTitle("Root")
        .searchable(text: .constant(""))
        .refreshable { }
    }
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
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
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
    let views = descendants(host.view)
    let images = views.compactMap { $0 as? UIImageView }
    r.record("imageFrames", images.map { frame($0, in: window) }, as: .geometry)
    r.record("imageHidden", images.map { $0.isHidden })
    r.record("imageAlpha", images.map { Double($0.alpha) })
    r.record("imageOpacity", images.map { Double($0.layer.opacity) })
    let scrolls = views.compactMap { $0 as? UIScrollView }
    let scrollGeometry = scrolls.map { scroll -> [Double] in
        let content = scroll.contentSize
        let offset = scroll.contentOffset
        let inset = scroll.contentInset
        let adjusted = scroll.adjustedContentInset
        return frame(scroll, in: window) + [Double(content.width), Double(content.height),
            Double(offset.x), Double(offset.y), Double(inset.top), Double(inset.left),
            Double(inset.bottom), Double(inset.right), Double(adjusted.top),
            Double(adjusted.left), Double(adjusted.bottom), Double(adjusted.right)]
    }
    r.record("scrollGeometry", scrollGeometry, as: .geometry)
    r.snapshotCurrent("hierarchy", host.view)
}
