// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 56 x 42.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_pine_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhOAAqAIEAAOaqIyi0WhlQ3NIjRiwAAAAAOAAqAEAI2wAHCBxIsKDBgwESKlzIsKHDgxAjEnRIseJCiRgRWtzYUIDHjyBDihwJoKTJkyhTqhzJsiVIlTBjnnRJk6TMmykz6hzIsafCnTt9+gSqU2jPmkg/4lxqMmlSpkyJZjTKUSpGqhutSsRqUWtErhW9QgRL0SlSqEvN1kSLUy1NtjfduoQrU25LujHFaiTLUK9Bvg39FgTcVzBPwj8NC0ScWDHjhIoXP4484HEAypYxP7bLEi9MzjY9owQtUnRK0iFNj0atVHVT1h5dv4YtuyTs2LVvC6gNQDdv37UDAgA7")!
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
