// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_compile_CATransform3D_conforms_BitwiseCopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_: T.Type) {}
    require(CATransform3D.self)
    r.record("compiled", true)
}
