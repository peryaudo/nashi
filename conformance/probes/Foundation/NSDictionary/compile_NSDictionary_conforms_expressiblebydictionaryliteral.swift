// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary:ExpressibleByDictionaryLiteral: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_conforms_expressiblebydictionaryliteral(_ r: Recorder) {
    func require<T: ExpressibleByDictionaryLiteral>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSDictionary.self))
}
