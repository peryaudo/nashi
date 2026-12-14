// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d28_container_to_dictionary_value(_ r: Recorder) {
    enum ConversionError: Int, Error {
        case invalidObject = 1
        case invalidValue = 2
    }
    enum ProbeKey: ObjectiveCConvertibleAttributedStringKey {
        typealias Value = Int
        typealias ObjectiveCValue = NSString
        static let name = "NashiProbeConversion"

        static func objectiveCValue(for value: Int) throws -> NSString {
            guard value >= 0 else { throw ConversionError.invalidValue }
            return NSString(string: "value:" + String(value))
        }

        static func value(for object: NSString) throws -> Int {
            let text = object as String
            guard text.hasPrefix("value:"), let number = Int(text.dropFirst(6)) else {
                throw ConversionError.invalidObject
            }
            return number
        }
    }
    struct ProbeScope: AttributeScope {
        let converted: ProbeKey
    }

    var container = AttributeContainer()
    container[ProbeKey.self] = 42
    do {
        let object = try Dictionary(container, including: ProbeScope.self)
        let converted = object[.init(ProbeKey.name)]
        r.record("objectiveCValue", converted as? String)
        r.record("present", converted != nil)
        r.record("error", nil as Int?)
    } catch {
        r.record("error", (error as? ConversionError)?.rawValue)
        if !(error is ConversionError) {
            r.record("errorDomain", (error as NSError).domain)
            r.record("errorCode", (error as NSError).code)
        }
    }
}
