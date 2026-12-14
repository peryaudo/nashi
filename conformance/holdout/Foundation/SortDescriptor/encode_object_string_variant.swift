// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Entry: NSObject {
    @objc dynamic var key: Int = 0
    @objc dynamic var text: String = ""
    @objc dynamic var optionalText: String? = nil

    init(_ text: String = "", key: Int = 0) {
        self.text = text
        self.key = key
    }
}

private func encode<T: Encodable>(_ value: T) -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    do {
        return String(decoding: try encoder.encode(value), as: UTF8.self)
    } catch EncodingError.invalidValue {
        return "invalidValue"
    } catch {
        return "other error"
    }
}

func probe_Foundation_SortDescriptor_encode_object_string_variant(_ r: Recorder) {
    let values = [SortDescriptor(\Entry.text, comparator: .localizedStandard, order: .reverse)]
    r.record("json", values.map { encode($0) })
}
