// SPDX-License-Identifier: Apache-2.0
// The closure read back from the strategy is the one assigned.
import Foundation
import ProbeKit

private struct AnyKey: CodingKey {
    var stringValue: String
    var intValue: Int?
    init(_ string: String, _ int: Int? = nil) {
        stringValue = string
        intValue = int
    }
    init?(stringValue: String) { self.init(stringValue) }
    init?(intValue: Int) { self.init(String(intValue), intValue) }
}

func probe_Foundation_JSONEncoder_key_read_back_custom_closure(_ r: Recorder) {
    let e = JSONEncoder()
    e.keyEncodingStrategy = .custom { _ in AnyKey("fromClosure") }
    var result: String? = nil
    if case .custom(let f) = e.keyEncodingStrategy {
        result = f([AnyKey("x")]).stringValue
    }
    r.record("result", result)
}
