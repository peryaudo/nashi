// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A class whose instances have a publisher that emits before the instance changes.
public protocol ObservableObject: AnyObject {
    associatedtype ObjectWillChangePublisher: Publisher = ObservableObjectPublisher where ObjectWillChangePublisher.Failure == Never

    var objectWillChange: ObjectWillChangePublisher { get }
}

extension ObservableObject where ObjectWillChangePublisher == ObservableObjectPublisher {
    /// The publisher a conforming class gets when it declares none.
    public var objectWillChange: ObservableObjectPublisher {
        nashiUnimplemented("ObservableObject.objectWillChange")
    }
}
