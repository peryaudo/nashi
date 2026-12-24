// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var counts: [String: Int] = [:]
    var events: [String: Int] = [:]
    var advance: (() -> Void)?
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(proxy.size.width), Double(proxy.size.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

@MainActor
func probe_SwiftUI_ViewEffects_content_shape_kinds_values(_ r: Recorder) {
    let kinds: [ContentShapeKinds] = [.interaction, .dragPreview, .contextMenuPreview, .hoverEffect, .accessibility]
    r.record("raw", kinds.map { $0.rawValue })
    let both: ContentShapeKinds = [.interaction, .accessibility]
    r.record("contains", kinds.map { both.contains($0) })
    r.record("empty", ContentShapeKinds().isEmpty)
    r.record("rawMade", ContentShapeKinds(rawValue: both.rawValue) == both)
}
