// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(dictionaryLiteral:), required: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_dictionaryLiteral(_ r: Recorder) {
    let t: NSDictionary.Type = NSDictionary.self
    let value: NSDictionary = t.init(dictionaryLiteral: (NSString(string: "a"), NSNumber(value: 1)))
    _ = value
    r.record("compiled", true)
}
