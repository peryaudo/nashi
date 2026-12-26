// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_SymbolEffectConfiguration(_ r: Recorder) {
    let _: SymbolEffectConfiguration.Type = SymbolEffectConfiguration.self
    func require0<T: Equatable>(_: T.Type) {}
    require0(SymbolEffectConfiguration.self)
    func require1<T: Hashable>(_: T.Type) {}
    require1(SymbolEffectConfiguration.self)
    func require2<T: Sendable>(_: T.Type) {}
    require2(SymbolEffectConfiguration.self)
    func require3<T: SendableMetatype>(_: T.Type) {}
    require3(SymbolEffectConfiguration.self)
    r.record("compiled", true)
}
