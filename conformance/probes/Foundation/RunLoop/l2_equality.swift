// SPDX-License-Identifier: Apache-2.0
// L2: whether two modes are equal exactly when their raw strings are.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_l2_equality(_ r: Recorder) {
    r.record("init_vs_rawValue_same", RunLoop.Mode("a") == RunLoop.Mode(rawValue: "a"))
    r.record("different_strings", RunLoop.Mode("a") == RunLoop.Mode("b"))
    r.record("different_case", RunLoop.Mode("a") == RunLoop.Mode("A"))
    r.record("default_from_its_string", RunLoop.Mode(RunLoop.Mode.default.rawValue) == RunLoop.Mode.default)
}
