// SPDX-License-Identifier: Apache-2.0
// U4: the type that ObservableObjectPublisher names. The name is not in scope with only Foundation imported (memo,
// "Names that need import Combine"), so this file imports Combine too.
import Foundation
import Combine
import ProbeKit

func probe_Foundation_CombineAliases_compile_name_ObservableObjectPublisher(_ r: Recorder) {
    r.record("type", String(reflecting: ObservableObjectPublisher.self))
}
