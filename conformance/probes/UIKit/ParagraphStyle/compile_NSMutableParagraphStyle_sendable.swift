// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_compile_NSMutableParagraphStyle_sendable(_ r: Recorder) {
    func requireSendableMetatype<T: SendableMetatype>(_ type: T.Type) {}
    requireSendableMetatype(NSMutableParagraphStyle.self)
    r.record("compiled", true)
}
