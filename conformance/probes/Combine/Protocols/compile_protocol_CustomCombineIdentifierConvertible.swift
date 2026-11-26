// SPDX-License-Identifier: Apache-2.0
// Compile probe: a structure conforms to CustomCombineIdentifierConvertible with the one property.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_protocol_CustomCombineIdentifierConvertible(_ r: Recorder) {
    struct Token: CustomCombineIdentifierConvertible {
        var combineIdentifier: CombineIdentifier { fatalError() }
    }
    func need<T: CustomCombineIdentifierConvertible>(_: T.Type) {}
    need(Token.self)
    r.record("compiles", true)
}
