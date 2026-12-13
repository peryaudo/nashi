// SPDX-License-Identifier: Apache-2.0
// U4: whether a set of AnyCancellable can be written with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_name_Set_AnyCancellable(_ r: Recorder) {
    let cancellables = Set<AnyCancellable>()
    _ = cancellables
    r.record("compiled", true)
}
