// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_MarkdownParsingOptions_InterpretedSyntax_conforms_RawRepresentable(_ r: Recorder) {
    func requireIntRawRepresentable<T: RawRepresentable>(_: T.Type) where T.RawValue == Int {}
    requireIntRawRepresentable(AttributedString.MarkdownParsingOptions.InterpretedSyntax.self)
    r.record("compiled", true)
}
