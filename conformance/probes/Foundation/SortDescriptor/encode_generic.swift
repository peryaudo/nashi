// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct Row {
    var key: Int = 0
    var other: Int = 0
    var optional: Int? = nil
    var text: String = ""
    var optionalText: String? = nil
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

func probe_Foundation_SortDescriptor_encode_generic(_ r: Recorder) {
    let values = [SortDescriptor(\Row.key)]
    r.record("json", values.map { encode($0) })
}
