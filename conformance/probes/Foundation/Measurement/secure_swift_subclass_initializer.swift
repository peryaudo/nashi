// SPDX-License-Identifier: Apache-2.0
// Whether a memberless Swift subclass shares its superclass's coder initializer in the
// Objective-C runtime, for a subclass of Unit and of an app's NSSecureCoding class.
import Foundation
import ObjectiveC
import ProbeKit

class MeasurementThunkBase: NSObject, NSSecureCoding {
    class var supportsSecureCoding: Bool { true }
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init() }
    func encode(with coder: NSCoder) {}
}

final class MeasurementThunkChild: MeasurementThunkBase {}

final class MeasurementThunkUnit: Unit, @unchecked Sendable {}

private func sameInitializer(_ child: AnyClass, _ parent: AnyClass) -> Bool {
    let initializer = NSSelectorFromString("initWithCoder:")
    guard let first = class_getInstanceMethod(child, initializer),
          let second = class_getInstanceMethod(parent, initializer) else { return false }
    return method_getImplementation(first) == method_getImplementation(second)
}

func probe_Foundation_Measurement_secure_swift_subclass_initializer(_ r: Recorder) {
    r.record("appSubclassSharesInitializer", sameInitializer(MeasurementThunkChild.self, MeasurementThunkBase.self))
    r.record("unitSubclassSharesInitializer", sameInitializer(MeasurementThunkUnit.self, Unit.self))
}
