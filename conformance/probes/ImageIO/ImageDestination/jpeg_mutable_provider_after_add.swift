// SPDX-License-Identifier: Apache-2.0
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_jpeg_mutable_provider_after_add(_ r: Recorder) {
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
    let pixels = NSMutableData(data: Data(Array(repeating: [UInt8(30), 90, 180, 255], count: 48*32).flatMap { $0 }))
    guard let provider = CGDataProvider(data: pixels as CFData),
          let input = CGImage(width: 48, height: 32, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 48*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent) else { r.record("inputCreated", false); return }
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg" as CFString, 1, nil) else { r.record("created", false); return }
    r.record("providerBefore", input.dataProvider?.data.map { Array(($0 as Data).prefix(4)) })
    CGImageDestinationAddImage(destination, input, [String(describing: kCGImageDestinationLossyCompressionQuality): 1.0] as CFDictionary)
    let bytes = pixels.mutableBytes.assumingMemoryBound(to: UInt8.self)
    for i in 0..<(48*32) {
        bytes[i*4] = 195
        bytes[i*4+1] = 45
        bytes[i*4+2] = 105
    }
    r.record("providerAfter", input.dataProvider?.data.map { Array(($0 as Data).prefix(4)) })
    r.record("finalized", CGImageDestinationFinalize(destination))
    observe(data as Data)
    withExtendedLifetime(pixels) {}
}
