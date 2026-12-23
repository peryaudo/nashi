// SPDX-License-Identifier: Apache-2.0
// What draws into a context from UIKit or QuartzCore takes the device scale, which the ctm of a layer
// made in a view's drawing leaves out (docs/spec/CoreGraphics/LayersAndConsumers.md U3).
import XCTest

private let layerScaleProgram = #"""
    import UIKit

    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                  space: CGColorSpaceCreateDeviceRGB(),
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    // A bitmap of scale 2 with its origin at the top left.
    func flipped() -> CGContext {
        let c = bitmap(32, 32)
        c.translateBy(x: 0, y: 32)
        c.scaleBy(x: 2, y: -2)
        return c
    }
    func bytes(_ c: CGContext) -> [UInt8] {
        [UInt8](UnsafeRawBufferPointer(start: c.data!, count: c.bytesPerRow * c.height))
    }
    // Twelve columns of different reds, two pixels to the point, with caps of one point.
    let source = bitmap(12, 12)
    for x in 0..<12 {
        source.setFillColor(red: CGFloat(x) / 11, green: 0, blue: 0, alpha: 1)
        source.fill(CGRect(x: x, y: 0, width: 1, height: 12))
    }
    let resizable = UIImage(cgImage: source.makeImage()!, scale: 2, orientation: .up)
        .resizableImage(withCapInsets: UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 1),
                        resizingMode: .stretch)
    func drawParts(_ c: CGContext) {
        UIGraphicsPushContext(c)
        resizable.draw(in: CGRect(x: 0, y: 0, width: 8, height: 6))
        UIGraphicsPopContext()
    }
    let tiled = CALayer()
    tiled.frame = CGRect(x: 0, y: 0, width: 8, height: 6)
    tiled.contents = source.makeImage()!
    tiled.contentsScale = 2
    tiled.contentsCenter = CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.5)

    @MainActor final class Drawing: UIView {
        var checked = false
        override func draw(_ rect: CGRect) {
            let current = UIGraphicsGetCurrentContext()!
            for (name, draw) in [("parts", drawParts), ("contents", { tiled.render(in: $0) })] {
                let layer = CGLayer(current, size: CGSize(width: 8, height: 6), auxiliaryInfo: nil)!
                draw(layer.context!)
                let through = flipped(), direct = flipped()
                through.draw(layer, at: .zero)
                draw(direct)
                print(name, bytes(through) == bytes(direct), bytes(direct).contains { $0 != 0 })
            }
            checked = true
        }
    }
    MainActor.assumeIsolated {
        let view = Drawing(frame: CGRect(x: 0, y: 0, width: 16, height: 16))
        view.isOpaque = false
        view.contentScaleFactor = 2
        view.layer.setNeedsDisplay()
        view.layer.displayIfNeeded()
        print("drawn", view.checked)
    }
    """#

final class LayerDeviceScaleTests: XCTestCase {
    func testImagesInAViewsLayerAreDrawnAtItsScale() throws {
        let build = try ModuleBuild.made()
        let compiled = try build.compile(layerScaleProgram, name: "layer-device-scale", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertEqual(ran.errors, "")
        XCTAssertTrue(ran.status == 0 && !ran.signalled, "status \(ran.status)")
        XCTAssertEqual(ran.output, "parts true true\ncontents true true\ndrawn true\n")
    }
}
