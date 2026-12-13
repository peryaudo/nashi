// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_isMacCatalystApp(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, Bool> = \ProcessInfo.isMacCatalystApp
    _ = path
    r.record("compiled", true)
}
