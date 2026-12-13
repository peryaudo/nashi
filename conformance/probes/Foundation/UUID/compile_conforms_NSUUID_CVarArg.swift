// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:CVarArg.
import Foundation
import ProbeKit

private func requiresNSUUIDCVarArg<T: CVarArg>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_CVarArg(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDCVarArg(NSUUID()))
}
