// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

/// The default distances a view with text asks of its vertical neighbors.
internal struct TextSpacing {
    // Between two texts. A row that holds anything but texts and spacers is not one and has none.
    let leading: CGFloat?
    let above: CGFloat
    let below: CGFloat

    /// A horizontal stack takes the widest distances of the texts in it (SwiftUI/SystemFont default_spacing_*).
    init?(row texts: [TextSpacing], onlyTexts: Bool) {
        guard let above = texts.map(\.above).max(), let below = texts.map(\.below).max() else { return nil }
        (leading, self.above, self.below) = (onlyTexts ? texts.compactMap(\.leading).max() : nil, above, below)
    }

    init(font: UIFont, scale: CGFloat) {
        leading = font.leading
        // Text memo, "Stack spacing beside a view that is not text".
        above = -font.descender + (font.lineHeight * scale / 10).rounded(.up) / scale
        below = above + (font.ascender - font.capHeight)
    }
}

extension Image: InitialInputRefresh {
    var requiresInitialRefresh: Bool { true }
}

extension Text: InitialInputRefresh {
    var requiresInitialRefresh: Bool { true }
}

extension Image: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if let symbol { return symbolLayout(symbol, engine: engine, environment: environment) }
        let image = resolvedImage(in: environment)
        let intrinsic = image.size
        let rendered = caps.map { image.resizableImage(withCapInsets: UIEdgeInsets(top: $0.top, left: $0.leading, bottom: $0.bottom, right: $0.trailing), resizingMode: mode == .stretch ? .stretch : .tile) } ?? image
        return ViewLayout(isImage: true, count: 1, sizing: { offer in
            guard caps != nil else { return intrinsic }
            func dimension(_ value: CGFloat, ideal: CGFloat) -> CGFloat {
                value.isNaN || value == .greatestFiniteMagnitude ? ideal : max(0, value)
            }
            return CGSize(width: dimension(offer.width, ideal: intrinsic.width), height: dimension(offer.height, ideal: intrinsic.height))
        }, draw: { rect, _ in
            engine.accessibility.image(in: rect)
            if let template = environment.buttonTemplateColor {
                engine.drawImage(rendered, in: rect, scheme: environment.colorScheme, template: template)
            } else {
                self.draw(rendered, of: image, in: rect, engine: engine, node: node, environment: environment)
            }
            return [:]
        }).textless()
    }
}
