// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit


private final class Unshared: RawRepresentable {
    var rawValue: String
    init?(rawValue: String) { self.rawValue = rawValue }
}

private func needsDynamicProperty<T: DynamicProperty>(_ type: T.Type) {}
private func needsSendable<T: Sendable>(_ type: T.Type) {}
private func needsSendableMetatype<T: SendableMetatype>(_ type: T.Type) {}

@MainActor
func probe_SwiftUI_AppStorage_compile_conformances_AppStorage(_ r: Recorder) {
    needsDynamicProperty(AppStorage<Int>.self)
    needsSendable(AppStorage<Int>.self)
    needsSendable(AppStorage<Unshared>.self)
    needsSendableMetatype(AppStorage<Int>.self)
    r.record("compiles", true)
}
