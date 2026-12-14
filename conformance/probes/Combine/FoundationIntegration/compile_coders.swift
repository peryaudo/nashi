// SPDX-License-Identifier: Apache-2.0
// Spec memo C1–C4.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_coders(_ r: Recorder) {
    func encoder<E: TopLevelEncoder>(_ value: E.Type) where E.Output == Data {}
    func decoder<D: TopLevelDecoder>(_ value: D.Type) where D.Input == Data {}
    encoder(JSONEncoder.self)
    encoder(PropertyListEncoder.self)
    decoder(JSONDecoder.self)
    decoder(PropertyListDecoder.self)
    r.record("compiles", true)
}
