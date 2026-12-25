// SPDX-License-Identifier: Apache-2.0
// The content of a sectioned grid in a scroll view after its width changes (docs/spec/SwiftUI/LazyGrids.md).
import Observation
import SwiftUI
import UIKit

@Observable private final class Model {
    var width: CGFloat = 300
}

private struct Root: View {
    let model: Model
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible())], spacing: 0) {
                Section {
                    ForEach(0..<5, id: \.self) { _ in Color.red.frame(height: 70) }
                } header: {
                    Color.blue.frame(height: 24)
                }
            }
        }
        .frame(width: model.width, height: 200)
    }
}

@MainActor private func scrollView(_ view: UIView) -> UIScrollView? {
    view as? UIScrollView ?? view.subviews.lazy.compactMap(scrollView).first
}

@main @MainActor struct LazyGridResize {
    static func main() {
        let model = Model()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        window.rootViewController = UIHostingController(rootView: Root(model: model))
        window.isHidden = false
        for width: CGFloat in [300, 220, 350] {
            model.width = width
            for _ in 0..<5 {
                window.layoutIfNeeded()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
            }
            guard let scroll = scrollView(window) else { preconditionFailure("no scroll view") }
            // The header and the five rows, at every width.
            precondition(scroll.contentSize == CGSize(width: width, height: 374), "\(width): \(scroll.contentSize)")
        }
    }
}
