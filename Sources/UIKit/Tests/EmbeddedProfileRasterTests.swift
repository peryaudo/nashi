// SPDX-License-Identifier: Apache-2.0
import XCTest

final class EmbeddedProfileRasterTests: XCTestCase {
    func testDecodedICCImagesCanBeReencodedAndRedrawn() throws {
        let build = try ModuleBuild.made()
        let program = try build.compile(embeddedProfileRasterProgram, name: "embedded-profile-raster", with: build.flags)
        guard program.ended.silentSuccess else { return XCTFail(program.ended.everything) }
        let ran = try execute([program.program.path])
        XCTAssertTrue(ran.status == 0 && !ran.signalled, ran.everything)
        XCTAssertEqual(ran.output, "round trips and redraws passed\n")
    }
}

private let embeddedProfileRasterProgram = #"""
import Foundation
import CoreGraphics
import ImageIO
import UIKit

func word(_ value: Int, bytes: Int = 4) -> [UInt8] {
    (0..<bytes).reversed().map { UInt8(truncatingIfNeeded: value >> (8 * $0)) }
}

func fixed(_ value: Double) -> [UInt8] { word(Int((value * 65536).rounded())) }

func matrixProfile(_ colorants: [[Double]]) -> [UInt8] {
    let curve = Array("para".utf8) + word(0) + word(3, bytes: 2) + word(0, bytes: 2)
        + [2.4, 1 / 1.055, 0.055 / 1.055, 1 / 12.92, 0.04045].flatMap(fixed)
    let xyz = colorants.map { Array("XYZ ".utf8) + word(0) + $0.flatMap(fixed) }
    var header = [UInt8](repeating: 0, count: 128)
    let dataStart = 128 + 4 + 6 * 12
    header.replaceSubrange(0..<4, with: word(dataStart + 60 + curve.count))
    header[8] = 4
    header.replaceSubrange(12..<24, with: "mntrRGB XYZ ".utf8)
    header.replaceSubrange(36..<40, with: "acsp".utf8)
    header.replaceSubrange(68..<80, with: [0.9642, 1, 0.8249].flatMap(fixed))
    var tags = word(6)
    for (channel, tag) in ["rXYZ", "gXYZ", "bXYZ"].enumerated() {
        tags += Array(tag.utf8) + word(dataStart + 20 * channel) + word(20)
    }
    for tag in ["rTRC", "gTRC", "bTRC"] {
        tags += Array(tag.utf8) + word(dataStart + 60) + word(curve.count)
    }
    return header + tags + xyz.flatMap { $0 } + curve
}

func bitmap(_ space: CGColorSpace, gray: Bool = false) -> CGContext {
    CGContext(data: nil, width: 8, height: 8, bitsPerComponent: 8, bytesPerRow: 0, space: space,
              bitmapInfo: gray ? 0 : CGImageAlphaInfo.premultipliedLast.rawValue)!
}

func drawn(_ image: CGImage, to context: CGContext) -> Data {
    context.draw(image, in: CGRect(x: 0, y: 0, width: 8, height: 8))
    return Data(bytes: context.data!, count: context.bytesPerRow * context.height)
}

let srgb = CGColorSpace(name: CGColorSpace.sRGB)!
let input = bitmap(srgb)
input.setFillColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
input.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
let jpeg = UIImage(cgImage: input.makeImage()!).jpegData(compressionQuality: 1)!
let gray = CGColorSpaceCreateDeviceGray()

// D50-adapted sRGB and Display P3 colorants from the published primaries.
for (name, colorants) in [
    (CGColorSpace.sRGB, [[0.436075, 0.222505, 0.013932], [0.385065, 0.716879, 0.097105],
                       [0.143080, 0.060617, 0.714173]]),
    (CGColorSpace.displayP3, [[0.515121, 0.241196, -0.001053], [0.291977, 0.692245, 0.041885],
                             [0.157104, 0.066574, 0.784073]])
] {
    let payload = Array("ICC_PROFILE\0".utf8) + [1, 1] + matrixProfile(colorants)
    let app2 = [UInt8(0xff), 0xe2] + word(payload.count + 2, bytes: 2) + payload
    var tagged = jpeg
    tagged.insert(contentsOf: app2, at: 2)
    let image = UIImage(data: tagged)!
    let decoded = image.cgImage!
    let embedded = decoded.colorSpace!
    precondition(embedded.name == nil && embedded.isWideGamutRGB == (name == CGColorSpace.displayP3))

    let png = image.pngData()!
    let reopenedPNG = UIImage(data: png)!.cgImage!
    precondition(reopenedPNG.colorSpace?.name == name)
    let reference = drawn(decoded, to: bitmap(srgb))
    precondition(reference.first! > 0 && drawn(reopenedPNG, to: bitmap(srgb)) == reference)

    let output = NSMutableData()
    let destination = CGImageDestinationCreateWithData(output as CFMutableData, "public.png", 1, nil)!
    CGImageDestinationAddImage(destination, decoded, nil)
    precondition(CGImageDestinationFinalize(destination))
    let finalized = UIImage(data: output as Data)!.cgImage!
    precondition(drawn(finalized, to: bitmap(srgb)) == reference)

    let reopenedJPEG = UIImage(data: image.jpegData(compressionQuality: 1)!)!.cgImage!
    precondition(reopenedJPEG.width == decoded.width && reopenedJPEG.height == decoded.height)
    precondition(reopenedJPEG.colorSpace?.isWideGamutRGB == embedded.isWideGamutRGB)
    precondition(drawn(decoded, to: bitmap(embedded)) ==
                 drawn(decoded, to: bitmap(CGColorSpace(name: name)!)))
    if name == CGColorSpace.sRGB {
        precondition(drawn(decoded, to: bitmap(gray, gray: true)) ==
                     drawn(UIImage(data: jpeg)!.cgImage!, to: bitmap(gray, gray: true)))
    }
}
print("round trips and redraws passed")
"""#
