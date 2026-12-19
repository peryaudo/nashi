// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_properties_gif(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhMAAgAIEAAOaqIyi0WhlQ3NIjRiwAAAAAMAAgAEAIsgAHCBxIsKDBgQESKlzIsKHCgxAjOpxIUYDFixgzarwIoKPHjyBDetxIsqTIkygjqixIsSXDlTAHuJwZoKTNjChzgrzJU4DOnwBirqTpUqhKoi2NSkQ6USlEphN73gSqU6pNqjmtmsR6UitJriedHoTqUKxBsg3NskS7UC1Btm3dCoT7UK5MugHs3qWrF29NrxrBigQcWPBOwhgNH0ZsUfFHxhwdd4TcWDIAyj4tY7YMICAAOw==")!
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
