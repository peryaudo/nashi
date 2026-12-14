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

func probe_Foundation_SortDescriptor_encode_custom_string(_ r: Recorder) {
    let values = [String.Comparator(options: [.caseInsensitive], locale: nil)]
    r.record("json", values.map { encode($0) })
}
