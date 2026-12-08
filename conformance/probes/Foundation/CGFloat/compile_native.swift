// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.native, var native: CGFloat.NativeType.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_native(_ r: Recorder) {
    let k: KeyPath<CGFloat, CGFloat.NativeType> = \CGFloat.native
    r.record("writable", k is WritableKeyPath<CGFloat, CGFloat.NativeType>)
}
