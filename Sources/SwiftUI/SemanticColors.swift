// SPDX-License-Identifier: Apache-2.0

// Red, blue and green have no resolved value yet (docs/known-gaps/SwiftUI/EnvironmentActions.md).

import QuartzCore
internal import NashiRuntime

// What a use of an unresolved color ends in, under the name the app asked for.
internal func unresolvedColor(_ name: String?) -> Never {
    nashiUnimplemented(name == nil || name == "red" ? "Color.red resolution" : "ShapeStyle.\(name!)")
}

extension Color {
    // Red is a foreground style; the others are not yet.
    func requireForegroundStyle() {
        if let semantic, semantic != "red" { unresolvedColor(semantic) }
    }
}

extension ShapePaint {
    // A shape painted red is drawn as a red view is; one painted otherwise has nothing to draw.
    func requireDrawable() {
        if let semantic, semantic != "red" { unresolvedColor(semantic) }
    }
}

final class UnresolvedRedLayer: CALayer {
    var semantic: String?
    override var backgroundColor: CGColor? {
        get { unresolvedColor(semantic) }
        set { unresolvedColor(semantic) }
    }
}
