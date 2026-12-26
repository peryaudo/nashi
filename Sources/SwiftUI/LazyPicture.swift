// SPDX-License-Identifier: Apache-2.0

// Pixels made when a picture first asks for them: docs/spec/SwiftUI/Canvas.md, "When pixels are
// made".
import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

/// An image of `scale` pixels per point that is painted on its first use and kept. What paints it
/// calls no code of the app and traps on nothing the pass that made it would have trapped on.
@MainActor internal final class LazyPicture {
    nonisolated let scale: CGFloat
    private var paint: (@MainActor () -> CGImage)?
    private var painted: CGImage?

    init(scale: CGFloat, _ paint: @escaping @MainActor () -> CGImage) {
        (self.scale, self.paint) = (scale, paint)
    }

    var image: CGImage {
        if let paint {
            (painted, self.paint) = (paint(), nil)
        }
        return painted!
    }
}

/// A layer whose contents are the picture, painted when they are read: by a picture of the screen or
/// of a view, or a layer rendered into a context, never by a layout pass alone.
private final class LazyPictureLayer: CALayer {
    private var picture: LazyPicture?

    init(_ picture: LazyPicture) {
        self.picture = picture
        super.init()
        contentsScale = picture.scale
    }

    required init?(coder: NSCoder) { nashiUnimplemented("CALayer.init(coder:)") }

    override var contents: Any? {
        get { picture.map { picture in onMain { picture.image } } ?? super.contents }
        set {
            picture = nil
            super.contents = newValue
        }
    }
}

extension ViewEngine {
    /// `drawImage` for a picture that need not be painted yet.
    func drawPicture(_ picture: LazyPicture, in rect: CGRect) {
        guard !HiddenLayout.active, let host else { return }
        let layer = LazyPictureLayer(picture)
        let destination = drawingView ?? host
        layer.frame = destination.convert(rect, from: host.window)
        destination.layer.addSublayer(layer)
        colorLayers.append(layer)
    }
}
