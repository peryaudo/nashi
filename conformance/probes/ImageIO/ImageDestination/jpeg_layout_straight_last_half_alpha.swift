// SPDX-License-Identifier: Apache-2.0
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_jpeg_layout_straight_last_half_alpha(_ r: Recorder) {
    func image() -> CGImage {
        let colors: [[UInt8]] = [[191, 67, 109, 127], [43, 183, 91, 128], [25, 81, 221, 128], [231, 171, 35, 127]]
        var bytes: [UInt8] = []
        for y in 0..<32 {
            for x in 0..<48 {
                bytes.append(contentsOf: colors[(x >= 24 ? 1 : 0) + (y >= 16 ? 2 : 0)])
            }
        }
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        return CGImage(width: 48, height: 32, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 48*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }
    func json(_ object: Any) -> Any {
        if let dictionary = object as? [String: Any] { return dictionary.mapValues(json) }
        if let array = object as? [Any] { return array.map(json) }
        if let number = object as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() { return number.boolValue }
            if ["d", "f"].contains(String(cString: number.objCType)) { return number.doubleValue }
            return number.int64Value
        }
        if let string = object as? String { return string }
        if let bytes = object as? Data { return Array(bytes) }
        return String(describing: object)
    }
    func observe(_ data: Data) {
        r.record("empty", data.isEmpty)
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { r.record("readable", false); return }
        r.record("readable", true)
        let type = CGImageSourceGetType(source).map { String(describing: $0) }
        r.record("type", type)
        r.record("count", CGImageSourceGetCount(source))
        r.record("status", CGImageSourceGetStatus(source).rawValue)
        func properties(_ properties: CFDictionary?, _ label: String) {
            guard let properties, var dictionary = (properties as NSDictionary) as? [String: Any] else { r.record(label, nil); return }
            if let size = dictionary.removeValue(forKey: String(describing: kCGImagePropertyFileSize)) as? NSNumber {
                r.record(label + "_fileSizeMatches", size.intValue == data.count)
            }
            r.record(label, json(dictionary))
        }
        properties(CGImageSourceCopyProperties(source, nil), "container")
        for i in 0..<CGImageSourceGetCount(source) {
            let label = "frame_\(i)"
            r.record(label + "_status", CGImageSourceGetStatusAtIndex(source, i).rawValue)
            properties(CGImageSourceCopyPropertiesAtIndex(source, i, nil), label)
            guard let decoded = CGImageSourceCreateImageAtIndex(source, i, nil) else { r.record(label + "_decoded", false); continue }
            let w = decoded.width, h = decoded.height
            r.record(label + "_size", [w,h])
            r.record(label + "_layout", [decoded.bitsPerComponent, decoded.bitsPerPixel, Int(decoded.alphaInfo.rawValue)])
            let points = [(w/4,h/4),(3*w/4,h/4),(w/4,3*h/4),(3*w/4,3*h/4)]
            if type == "public.png", let bytes = decoded.dataProvider?.data {
                let raw = Array(bytes as Data)
                let stride = (decoded.bitsPerPixel+7)/8
                r.record(label + "_provider", points.compactMap { x,y -> [UInt8]? in
                    let offset = y*decoded.bytesPerRow+x*decoded.bitsPerPixel/8
                    guard offset+stride <= raw.count else { return nil }
                    return Array(raw[offset..<offset+stride])
                })
            }
            guard let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), let memory = context.data else { continue }
            context.draw(decoded, in: CGRect(x: 0, y: 0, width: w, height: h))
            let bytes = memory.assumingMemoryBound(to: UInt8.self)
            let samples = points.map { x,y in (0..<4).map { bytes[y*w*4+x*4+$0] } }
            if type == "public.jpeg" { r.record(label + "_drawn", samples.map { $0.map { Double($0)/255 } }, as: .sample) }
            else { r.record(label + "_drawn", samples) }
        }
    }
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg" as CFString, 1, nil) else { r.record("created", false); return }
    r.record("created", true)

    CGImageDestinationAddImage(destination, image(), [String(describing: kCGImageDestinationLossyCompressionQuality): 1.0] as CFDictionary)

    r.record("finalized", CGImageDestinationFinalize(destination))
    observe(data as Data)

}
