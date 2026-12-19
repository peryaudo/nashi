// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_userSpaceToDeviceSpaceTransform(_ r: Recorder) {
    let _: KeyPath<CGContext, CGAffineTransform> = \CGContext.userSpaceToDeviceSpaceTransform
    r.record("compiles", true)
}
