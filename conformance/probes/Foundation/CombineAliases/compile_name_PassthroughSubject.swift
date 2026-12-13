// SPDX-License-Identifier: Apache-2.0
// U4: the type that PassthroughSubject<Int, Never> names. The name is not in scope with only Foundation imported (memo,
// "Names that need import Combine"), so this file imports Combine too.
import Foundation
import Combine
import ProbeKit

func probe_Foundation_CombineAliases_compile_name_PassthroughSubject(_ r: Recorder) {
    r.record("type", String(reflecting: PassthroughSubject<Int, Never>.self))
}
