// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 40.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_kelp_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhNAAoAIEAAOaqIyi0WhlQ3NIjRiwAAAAANAAoAEAIzQAHCBxIsKDBggESKlzIsCHDgxAjCnRIsWJCiRgRWty4UIDHjyBDigwJoKTJkyhTohzJsqVHlTBjlsxIcwDHmwFqZsTJ0aVPkjKDnvxJVIDQowCK/kQqVCdGnhudSoRqUWpEqhWtQsRKUetBrg6V+mQaVKxLsjLNtkQbUy1LtjDdjoSr0qtBsA3tasSrUC9Bvgv9DgTcV7BNwjkNI04seLHhw4QfO1aMWK5IuiktA8VsUjNIzkM9vwRdUvRo0qaNkk5qejVr0a5Tx269OiAAOw==")!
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
