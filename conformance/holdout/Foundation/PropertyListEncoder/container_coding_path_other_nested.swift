// SPDX-License-Identifier: Apache-2.0
// The coding path below a key and an array index, with the string and the integer of each element.
import Foundation
import ProbeKit

private struct OwnError: Error {}

// What the output is: "binary" when it starts with the bytes of "bplist", otherwise "text". A
// binary output is recorded as the XML that PropertyListSerialization writes for what it reads
// from it, so that the types of the values show as element names.
private func render(_ data: Data) -> (String, String?) {
    if data.starts(with: Array("bplist".utf8)) {
        guard let tree = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let xml = try? PropertyListSerialization.data(fromPropertyList: tree, format: .xml, options: 0)
        else { return ("binary", nil) }
        return ("binary", String(data: xml, encoding: .utf8))
    }
    return ("text", String(data: data, encoding: .utf8))
}

private func note(_ r: Recorder, _ prefix: String = "", _ body: () throws -> Data) {
    var format = "none"
    var text: String? = nil
    var kind = "none"
    var path: [String] = []
    do {
        let rendered = render(try body())
        format = rendered.0
        text = rendered.1
    } catch let error as EncodingError {
        switch error {
        case .invalidValue(_, let context):
            kind = "invalidValue"
            path = context.codingPath.map { $0.stringValue }
        @unknown default:
            kind = "unknownEncodingError"
        }
    } catch is OwnError {
        kind = "own"
    } catch {
        kind = "other"
    }
    r.record(prefix + "format", format)
    r.record(prefix + "text", text)
    r.record(prefix + "error", kind)
    r.record(prefix + "path", path)
}

private func make(_ format: PropertyListSerialization.PropertyListFormat) -> PropertyListEncoder {
    let e = PropertyListEncoder()
    e.outputFormat = format
    return e
}

private struct PathLeaf: Encodable {
    func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        let parts = encoder.codingPath.map { key in
            key.stringValue + "/" + (key.intValue.map { String($0) } ?? "-")
        }
        try c.encode(parts.joined(separator: ","))
    }
}
private struct PathOuter: Encodable { var rows: [PathLeaf] }

func probe_Foundation_PropertyListEncoder_container_coding_path_other_nested(_ r: Recorder) {
    let e = make(.xml)
    note(r) { try e.encode(PathOuter(rows: [PathLeaf(), PathLeaf(), PathLeaf()])) }
}
