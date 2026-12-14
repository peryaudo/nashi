// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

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

func probe_Foundation_SortDescriptor_encode_standard_string_variant(_ r: Recorder) {
    let values = [String.StandardComparator.lexical, .localized, .localizedStandard, .init(.lexical, order: .reverse)]
    r.record("json", values.map { encode($0) })
}
