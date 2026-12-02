// SPDX-License-Identifier: Apache-2.0
// L2 with other strings: whether two modes are equal exactly when their raw strings are.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_l2_equality_other(_ r: Recorder) {
    r.record("init_vs_rawValue_same", RunLoop.Mode(rawValue: "probe.mode") == RunLoop.Mode("probe.mode"))
    r.record("trailing_space", RunLoop.Mode("x") == RunLoop.Mode("x "))
    r.record("different_case", RunLoop.Mode("Mode") == RunLoop.Mode("mode"))
    r.record("common_from_its_string", RunLoop.Mode(rawValue: RunLoop.Mode.common.rawValue) == RunLoop.Mode.common)
    r.record("default_vs_common", RunLoop.Mode.default == RunLoop.Mode.common)
}
