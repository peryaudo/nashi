// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_processName_writable(_ r: Recorder) {
    let path: KeyPath<ProcessInfo, String> = \ProcessInfo.processName
    r.record("writable", (path as PartialKeyPath<ProcessInfo>) is ReferenceWritableKeyPath<ProcessInfo, String>)
    r.record("compiled", true)
}
