// SPDX-License-Identifier: Apache-2.0
// Pillow Linux PNG; observe source with creation option before and after feeding bytes.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_incremental_options_unknown(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgCAIAAADbtmxLAAAAWklEQVR4nO3QoRGAMAAEwSQ1YND0QmwUgq5SGAZNMSnhzAvEbQE/N1/f4ywJ19wiOy2yEmQQMYgYRAwiBhGDiEGk7uOLDD13j+z87iGDiEHEIGIQMYgYRAwiCyMVBSi0YTftAAAAAElFTkSuQmCC")!
    let source = CGImageSourceCreateIncremental([kCGImageSourceTypeIdentifierHint: "example.unknown"] as CFDictionary)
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
    func observe(_ label: String) {
        r.record(label + "_type", CGImageSourceGetType(source).map { String(describing: $0) })
        r.record(label + "_count", CGImageSourceGetCount(source))
        r.record(label + "_status", CGImageSourceGetStatus(source).rawValue)
        r.record(label + "_index_status", CGImageSourceGetStatusAtIndex(source, 0).rawValue)
        r.record(label + "_container", CGImageSourceCopyProperties(source, nil).map { json($0 as NSDictionary) })
        r.record(label + "_frame", CGImageSourceCopyPropertiesAtIndex(source, 0, nil).map { json($0 as NSDictionary) })
        r.record(label + "_image", CGImageSourceCreateImageAtIndex(source, 0, nil) != nil)
    }
    observe("empty")
    CGImageSourceUpdateData(source, Data(data.prefix(6)) as CFData, false)
    observe("short")
    CGImageSourceUpdateData(source, data as CFData, false)
    observe("full")
    CGImageSourceUpdateData(source, data as CFData, true)
    observe("final")
}
