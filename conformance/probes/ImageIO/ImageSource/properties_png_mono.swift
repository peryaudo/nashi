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

func probe_ImageIO_ImageSource_properties_png_mono(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgAQAAAAB8r8axAAAA4UlEQVR4nC3Ir0sDYRjA8e/z7kXnBREZIgwMYy9yBjFZLILBu7hmGJgMhr3Bv8FglGP+AcI1+925NCz+aLL4LC4YPA0TTxxTi5/4kVj9Ohj1GSBJPt4B+c/x9hog/avXfZB4b6MORp/PAOtXPm7AFk+XCyBhyBHY03xYA5vrNWDUfwOSFA8HYIvjX4C2TctMpSPD1CXmttp1SSydkUSxM9Ne0+dKGGyVWWmahy+PztO6SNW/SRR8niwPxE2WJtWdRN35YHaOW22Us55E3Z9GFUjrvXavbbspX+r6VueLLon+AIrbTI3DteV8AAAAAElFTkSuQmCC")!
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
