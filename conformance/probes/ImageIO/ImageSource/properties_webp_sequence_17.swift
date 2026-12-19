// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35), then solid (80,220,120). ANMF durations 17 and 110 ms.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_properties_webp_sequence_17(_ r: Recorder) {
    let data = Data(base64Encoded: "UklGRhQBAABXRUJQVlA4WAoAAAACAAAALwAAHwAAQU5JTQYAAAAAAAAAAwBBTk1GhAAAAAAAAAAAAC8AAB8AABEAAAJWUDggbAAAAFAFAJ0BKjAAIAA+WSCMRaOiIR1UADgFhLMAWpDgXQfzf8AP1d/gG+AzPwKN8OqCvDblyAD+73bMOx3r9/cNL5e2317+//6o7aCx/1WXejDJ0t1u8nbk6fpK+YboL5gF8GhrxQdbcdNT049AAEFOTUZcAAAAAAAAAAAALwAAHwAAbgAAAFZQOCBEAAAAFAMAnQEqMAAgAD5tLpFIglYAANiWcA0PqAAqcMfvX7gAAP7tr9/43m81rW//6MP/ww//DD+vX+Ax7y+/9Ax5QooAAAA=")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    func json(_ object: Any) -> Any {
        if let dictionary = object as? [String: Any] {
            return dictionary.mapValues(json)
        }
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
    r.record("container", CGImageSourceCopyProperties(source, nil).map { json($0 as NSDictionary) })
    for i in 0..<CGImageSourceGetCount(source) {
        r.record("frame_\(i)", CGImageSourceCopyPropertiesAtIndex(source, i, nil).map { json($0 as NSDictionary) })
    }
}
