// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_secure_archive_field_forms(_ r: Recorder) {
    let original = NSSortDescriptor(
        key: "name", ascending: false, selector: NSSelectorFromString("caseInsensitiveCompare:")
    )
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        guard let archive = plist as? [String: Any], let objects = archive["$objects"] as? [Any],
              let fields = objects.compactMap({ $0 as? [String: Any] }).first(where: { $0["$class"] != nil }) else {
            r.record("found_descriptor_fields", false)
            return
        }

        var forms: [String: String] = [:]
        for (key, value) in fields where key != "$class" {
            switch value {
            case let number as NSNumber:
                // XML property lists distinguish booleans from numeric zero and one.
                let xml = try PropertyListSerialization.data(fromPropertyList: [number], format: .xml, options: 0)
                let serialized = String(decoding: xml, as: UTF8.self)
                forms[key] = serialized.contains("<true/>") || serialized.contains("<false/>")
                    ? "boolean:" + String(number.boolValue)
                    : "number:" + number.stringValue
            case let string as String:
                forms[key] = "string:" + string
            case let bytes as Data:
                forms[key] = "data:" + bytes.base64EncodedString()
            default:
                // Compare with the class reference's property-list representation without reading its type name.
                forms[key] = type(of: value) == type(of: fields["$class"]!) ? "reference" : "other"
            }
        }
        r.record("fields", forms)
        r.record("object_table_strings", objects.compactMap { $0 as? String }.sorted())
    } catch let error as NSError {
        r.record("error_domain", error.domain)
        r.record("error_code", error.code)
    }
}
