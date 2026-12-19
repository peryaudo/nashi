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

func probe_ImageIO_ImageSource_properties_gif_offset_frame(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODlhMAAgAIEAAOaqIyi0WhlQ3NIjRiH/C05FVFNDQVBFMi4wAwEBAAAh+QQACgAAACwAAAAAMAAgAAAIsAAHCBxIsKDBgQESKlzIsKHCgxAjOpxIMaLFghQzMrzIcYDGjwE6XgSpUaRFkhlNSkQ5USVEli1dGoTpUOZMmhttEsSZU6dAngt9IgSaUOhPoiGNIk0qdKmAp1CjSp0KFYDVq1izar1KtavXrWDDeh0rNazZrGTTCjjLFoBasm3Pvh0b1+zcr3XB3u2aV+/eqX23/gUcGO3gqIUNH36aGOviqo2tPmYc2e3kypYfYw4IACH5BAELAAUALBAACAAQABAAguaqI1DceCi0WtIjRhlQ3AAAAAAAAAAAAAgdAAMIHEiwoMGDCBMqXMiwocOHECNKnEixosWBAQEAIfkEAQwABgAsIAAQABAAEACCUNx4KLRa5qojGVDc0iNGaSi+AAAAAAAACB0ACwgcSLCgwYMIEypcyLChw4cQI0qcSLGixYEBAQA7")!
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
