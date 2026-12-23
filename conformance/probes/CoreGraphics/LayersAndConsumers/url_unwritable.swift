// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ImageIO
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_url_unwritable(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func picture() -> CGImage {
        let c = bitmap(4, 4)
        c.setFillColor(red: 0.75, green: 0.25, blue: 0.5, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        return c.makeImage()!
    }
    func write(_ image: CGImage, _ consumer: CGDataConsumer) -> Bool {
        let destination = CGImageDestinationCreateWithDataConsumer(consumer, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        return CGImageDestinationFinalize(destination)
    }
    let web = CGDataConsumer(url: URL(string: "https://example.invalid/a.png")! as CFURL)
    r.record("webURL", web != nil)
    if let web {
        r.record("webFinalized", write(picture(), web))
    }
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-consumer-missing-folder")
    try? FileManager.default.removeItem(at: folder)
    let file = folder.appendingPathComponent("a.png")
    let consumer = CGDataConsumer(url: file as CFURL)
    r.record("missingFolder", consumer != nil)
    if let consumer {
        r.record("finalized", write(picture(), consumer))
    }
    r.record("folderMade", FileManager.default.fileExists(atPath: folder.path))
    r.record("fileMade", FileManager.default.fileExists(atPath: file.path))
    try? FileManager.default.removeItem(at: folder)
}
