// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3D_conforms_Sendable(_ r: Recorder) {
    func require<T: Sendable>(_: T.Type) {}
    require(CATransform3D.self)
    r.record("compiled", true)
}
