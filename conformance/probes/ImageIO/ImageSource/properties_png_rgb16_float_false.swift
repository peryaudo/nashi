// SPDX-License-Identifier: Apache-2.0
// Linux fixture; compare whole properties with the option supplied at creation or property copy.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_properties_png_rgb16_float_false(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgEAIAAACLJrAIAAAAa0lEQVR4nO3QIRXAIAAFQGqgMSSZRhNxmiToaXIsxMzfe2cuwJW9W7uuHHtfa84cS0KKIEGCBKWYkCJIkCBBKQoSJEiQIEE/Dqp1jOfJ8Zz7bi1HQYIECRIkSJAgQSEmpAgSJEhQioIEffMFAyY78UYSJj0AAAAASUVORK5CYII=")!
    let options = [kCGImageSourceShouldAllowFloat: false] as CFDictionary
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
    func observe(_ creation: CFDictionary?, _ copy: CFDictionary?, _ label: String) {
        guard let source = CGImageSourceCreateWithData(data as CFData, creation) else {
            r.record(label + "_created", false)
            return
        }
        r.record(label + "_created", true)
        r.record(label + "_container", CGImageSourceCopyProperties(source, copy).map { json($0 as NSDictionary) })
        r.record(label + "_frame", CGImageSourceCopyPropertiesAtIndex(source, 0, copy).map { json($0 as NSDictionary) })
    }
    observe(nil, nil, "baseline")
    observe(options, nil, "creation")
    observe(nil, options, "copy")
}
