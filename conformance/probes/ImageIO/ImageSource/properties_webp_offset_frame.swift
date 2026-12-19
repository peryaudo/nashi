// SPDX-License-Identifier: Apache-2.0
// Linux Pillow, 48 x 32 canvas, 16 x 16 offset second frame.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_properties_webp_offset_frame(_ r: Recorder) {
    let data = Data(base64Encoded: "UklGRkwBAABXRUJQVlA4WAoAAAACAAAALwAAHwAAQU5JTQYAAAAAAAAAAQBBTk1GhAAAAAAAAAAAAC8AAB8AAGQAAAJWUDggbAAAAFAFAJ0BKjAAIAA+WSCMRaOiIR1UADgFhLMAWpDgXQfzf8AP1d/gG+AzPwKN8OqCvDblyAD+73bMOx3r9/cNL5e2317+//6o7aCx/1WXejDJ0t1u8nbk6fpK+YboL5gF8GhrxQdbcdNT049AAEFOTUZGAAAACAAABAAADwAADwAAbgAAAFZQOCAuAAAANAEAnQEqEAAQAAAAJiWgAANwAP7vZJf/9i+tv7Ixb//+vR//56P//PR/jhAAAEFOTUZGAAAAEAAACAAADwAADwAAeAAAAFZQOCAuAAAANAEAnQEqEAAQAAAAJiWgAANwAP7y63//+wd//5wH//OA/pg//tT7CO/ABAAAAA==")!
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
