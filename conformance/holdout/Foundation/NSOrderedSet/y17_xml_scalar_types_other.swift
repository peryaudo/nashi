// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func xmlArrayContents(_ value: Any) throws -> String {
    let data = try PropertyListSerialization.data(fromPropertyList: [value], format: .xml, options: 0)
    let xml = String(decoding: data, as: UTF8.self)
    guard let start = xml.range(of: "<array>"),
          let end = xml.range(of: "</array>", range: start.upperBound..<xml.endIndex) else {
        return ""
    }
    return xml[start.upperBound..<end.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
}

func probe_Foundation_NSOrderedSet_y17_xml_scalar_types_other(_ r: Recorder) {
    let values: [Any] = [
        NSNumber(value: false), NSNumber(value: true), NSNumber(value: 0),
        NSNumber(value: Int8(0)), NSNumber(value: 3.25), "z"
    ]
    let elements = values.map { value -> [String: String] in
        guard let contents = try? xmlArrayContents(value),
              let openEnd = contents.firstIndex(of: ">"), contents.hasPrefix("<") else {
            return ["element": "<unreadable>"]
        }
        let opening = contents[contents.index(after: contents.startIndex)..<openEnd]
        if opening.hasSuffix("/") {
            return ["element": String(opening.dropLast()), "text": ""]
        }
        let closing = "</" + opening + ">"
        guard contents.hasSuffix(closing) else { return ["element": "<unreadable>"] }
        let text = contents[contents.index(after: openEnd)...].dropLast(closing.count)
        return ["element": String(opening), "text": String(text)]
    }
    r.record("elements", elements)
}
