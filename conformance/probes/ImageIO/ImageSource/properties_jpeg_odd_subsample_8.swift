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

func probe_ImageIO_ImageSource_properties_jpeg_odd_subsample_8(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjL/wAARCAAfAC8DASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDmqKTev94fnRvX+8PzrH2FX+V/cfov1qh/OvvRNbf8fUX++P510Fc9akNdwqpyxkUADvzXT/Zbj/n3l/74Nc1dezaU9PXQ/PONP31ek6XvWT216+RDRU32W4/595f++DR9luP+feX/AL4NYe0h3R8X9XrfyP7mcTRRRX64d5c0n/kMWP8A18R/+hCvUa8u0n/kMWP/AF8R/wDoQr1GvzHj3/eaP+F/mfUZB/Dn6hRRRXwR75//2Q==")!
    let options = [kCGImageSourceSubsampleFactor: 8] as CFDictionary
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
