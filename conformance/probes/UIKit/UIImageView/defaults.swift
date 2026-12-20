// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
#if canImport(Darwin)
import CoreFoundation
#endif
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_defaults(_ r: Recorder) {
    func layerRow(_ v: UIImageView, _ image: UIImage?) -> [String: Any] {
        let l = v.layer
        #if !canImport(Darwin)
        let cg = l.contents as? CGImage
        #else
        let cg: CGImage?
        if let contents = l.contents, CFGetTypeID(contents as CFTypeRef) == CGImage.typeID {
            cg = contents as! CGImage
        } else {
            cg = nil
        }
        #endif
        return ["kind": l.contents == nil ? "nil" : cg != nil ? "CGImage" : l.contents is UIImage ? "UIImage" : "other",
                "pixels": cg.map { [$0.width, $0.height] } ?? [], "same": cg != nil && cg === image?.cgImage,
                "gravity": l.contentsGravity.rawValue, "scale": Double(l.contentsScale),
                "rect": [l.contentsRect.origin.x, l.contentsRect.origin.y, l.contentsRect.width, l.contentsRect.height].map { Double($0) },
                "center": [l.contentsCenter.origin.x, l.contentsCenter.origin.y, l.contentsCenter.width, l.contentsCenter.height].map { Double($0) },
                "opaque": l.isOpaque, "masks": l.masksToBounds, "redraw": l.needsDisplayOnBoundsChange,
                "subviews": v.subviews.count, "sublayers": l.sublayers?.count ?? 0]
    }
    let v = UIImageView()
    r.record("mode", v.contentMode.rawValue)
    r.record("opaque", v.isOpaque)
    r.record("clipping", v.clipsToBounds)
    r.record("scale", Double(v.contentScaleFactor))
    r.record("backgroundNil", v.backgroundColor == nil)
    r.record("clears", v.clearsContextBeforeDrawing)
    r.record("priorities", [v.contentHuggingPriority(for: .horizontal).rawValue, v.contentHuggingPriority(for: .vertical).rawValue,
                            v.contentCompressionResistancePriority(for: .horizontal).rawValue, v.contentCompressionResistancePriority(for: .vertical).rawValue])
    r.record("animationArraysNil", [v.animationImages == nil, v.highlightedAnimationImages == nil])
    r.record("duration", v.animationDuration)
    r.record("repeat", v.animationRepeatCount)
    r.record("animating", v.isAnimating)
    r.record("layer", layerRow(v, nil))
}
