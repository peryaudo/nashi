// SPDX-License-Identifier: Apache-2.0
// Pillow Linux PNG and JPEG; replace all accumulated bytes with different format.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_incremental_replace_format_before_final(_ r: Recorder) {
    let first = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgCAIAAADbtmxLAAAAWklEQVR4nO3QoRGAMAAEwSQ1YND0QmwUgq5SGAZNMSnhzAvEbQE/N1/f4ywJ19wiOy2yEmQQMYgYRAwiBhGDiEGk7uOLDD13j+z87iGDiEHEIGIQMYgYRAwiCyMVBSi0YTftAAAAAElFTkSuQmCC")!
    let replacement = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoKCgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgr/wAARCAAgADADAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD5rr48/wBVAoAKAPpSvmz/AJrwoAKAPmuvpD/pQCgAoA+lK+bP+a8KACgD4/r/AGQP2AKACgD9dK/5iz/UAKACgD8i6/6dD/L8KACgD9dK/wCYs/1ACgAoA//Z")!
    let source = CGImageSourceCreateIncremental(nil)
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
    CGImageSourceUpdateData(source, first as CFData, false)
    observe("initial")
    CGImageSourceUpdateData(source, replacement as CFData, false)
    observe("replacement")
    CGImageSourceUpdateData(source, replacement as CFData, true)
    observe("replacement_final")
}
