// SPDX-License-Identifier: Apache-2.0

public protocol ConnectablePublisher<Output, Failure>: Publisher {
    func connect() -> any Cancellable
}
