// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.description, var description: String { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_description(_ r: Recorder) {
    let k: KeyPath<CGFloat, String> = \CGFloat.description
    r.record("writable", k is WritableKeyPath<CGFloat, String>)
}
