// SPDX-License-Identifier: Apache-2.0
// Compile probe: Unspecified in the documentation: whether a structure can conform to Subscription, which the overview calls class constrained and the declaration does not constrain.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Subscription_struct_conformance(_ r: Recorder) {
    struct Token: Subscription {
        var combineIdentifier: CombineIdentifier { fatalError() }
        func request(_ demand: Subscribers.Demand) {}
        func cancel() {}
    }
    func need<T: Subscription>(_: T.Type) {}
    need(Token.self)
    r.record("compiles", true)
}
