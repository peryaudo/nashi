// SPDX-License-Identifier: Apache-2.0
// Subprogress is not in the oracle's SDK; this probe now records the printed type name of Progress, the type it belongs to.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Subprogress(_ r: Recorder) {
    r.record("name", String(describing: Progress.self))
}
