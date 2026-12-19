// SPDX-License-Identifier: Apache-2.0
// Python zlib and struct on Linux, 48 x 32, four RGB quadrants: (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_properties_png_interlaced(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgCAIAAAGssVzdAAAAhklEQVR4nGO4pOwGQRpboiCIAYuQZMAdCHq2ShmCsAnRxCxME7CYjk8R3HBMW7C4AJ8i6rlpMPqOluFEjFeICoFhYxBmQBITtETFyLAxaPDF2qhBQ9GgwZeyRw0aigYRkyCplWiplkNGHTTqoFEHDSsHEVOgUavQo1oJO+qgUQeNOmg4OQgAw0gd+WpFBMsAAAAASUVORK5CYII=")!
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
