// SPDX-License-Identifier: Apache-2.0
// ActivityOptions.init(rawValue:) takes a UInt64 and rawValue reads it back.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_ActivityOptions_init(_ r: Recorder) {
    let f: (UInt64) -> ProcessInfo.ActivityOptions = { ProcessInfo.ActivityOptions(rawValue: $0) }
    let g: KeyPath<ProcessInfo.ActivityOptions, UInt64> = \ProcessInfo.ActivityOptions.rawValue
    _ = (f, g)
    r.record("compiled", true)
}
