// SPDX-License-Identifier: Apache-2.0
// Compile probe: description is a read-only String.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_description(_ r: Recorder) {
    let k: KeyPath<Data, String> = \Data.description
    _ = k
    r.record("compiles", true)
}
