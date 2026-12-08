// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.customMirror, var customMirror: Mirror { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_customMirror(_ r: Recorder) {
    let k: KeyPath<CGFloat, Mirror> = \CGFloat.customMirror
    r.record("writable", k is WritableKeyPath<CGFloat, Mirror>)
}
