// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private final class ProbeSubclassRenderer: UIGraphicsRenderer {
    nonisolated(unsafe) static var events: [String] = []

    override class func context(with format: UIGraphicsRendererFormat) -> CGContext? {
        events.append("context")
        return CGContext(data: nil, width: 24, height: 16, bitsPerComponent: 8, bytesPerRow: 0,
                         space: CGColorSpaceCreateDeviceRGB(),
                         bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    }

    override class func prepare(_ context: CGContext, with rendererContext: UIGraphicsRendererContext) {
        events.append("prepare")
    }

    override class func rendererContextClass() -> AnyClass {
        events.append("class")
        return UIGraphicsImageRendererContext.self
    }
}

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_renderer_subclass(_ r: Recorder) {
    ProbeSubclassRenderer.events = []
    defer { ProbeSubclassRenderer.events = [] }
    let renderer = ProbeSubclassRenderer(bounds: CGRect(x: 0, y: 0, width: 24, height: 16))
    var contexts: [CGContext] = []
    do {
        for _ in 0..<2 {
            try renderer.runDrawingActions { context in
                ProbeSubclassRenderer.events.append("draw")
                contexts.append(context.cgContext)
            }
        }
        r.record("threw", false)
    } catch {
        r.record("threw", true)
    }
    r.record("events", ProbeSubclassRenderer.events)
    if contexts.count == 2 { r.record("reused", contexts[0] === contexts[1]) }
}
