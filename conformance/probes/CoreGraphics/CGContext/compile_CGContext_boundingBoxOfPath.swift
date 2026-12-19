// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_boundingBoxOfPath(_ r: Recorder) {
    let _: KeyPath<CGContext, CGRect> = \CGContext.boundingBoxOfPath
    r.record("compiles", true)
}
