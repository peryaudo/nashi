// SPDX-License-Identifier: Apache-2.0

// The typed notification messages of UIApplication (docs/spec/UIKit/UIApplication.md).
// Declarations without behavior.
import Foundation
internal import NashiRuntime

@available(iOS 26.0, *)
extension UIApplication {
    public struct DidFinishLaunchingMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.DidFinishLaunchingMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.DidFinishLaunchingMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> DidFinishLaunchingMessage? { nashiUnimplemented("UIApplication.DidFinishLaunchingMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: DidFinishLaunchingMessage) -> Notification { nashiUnimplemented("UIApplication.DidFinishLaunchingMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct DidBecomeActiveMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.DidBecomeActiveMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.DidBecomeActiveMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> DidBecomeActiveMessage? { nashiUnimplemented("UIApplication.DidBecomeActiveMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: DidBecomeActiveMessage) -> Notification { nashiUnimplemented("UIApplication.DidBecomeActiveMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct WillResignActiveMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.WillResignActiveMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.WillResignActiveMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> WillResignActiveMessage? { nashiUnimplemented("UIApplication.WillResignActiveMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: WillResignActiveMessage) -> Notification { nashiUnimplemented("UIApplication.WillResignActiveMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct DidEnterBackgroundMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.DidEnterBackgroundMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.DidEnterBackgroundMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> DidEnterBackgroundMessage? { nashiUnimplemented("UIApplication.DidEnterBackgroundMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: DidEnterBackgroundMessage) -> Notification { nashiUnimplemented("UIApplication.DidEnterBackgroundMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct WillEnterForegroundMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.WillEnterForegroundMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.WillEnterForegroundMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> WillEnterForegroundMessage? { nashiUnimplemented("UIApplication.WillEnterForegroundMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: WillEnterForegroundMessage) -> Notification { nashiUnimplemented("UIApplication.WillEnterForegroundMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct WillTerminateMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.WillTerminateMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.WillTerminateMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> WillTerminateMessage? { nashiUnimplemented("UIApplication.WillTerminateMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: WillTerminateMessage) -> Notification { nashiUnimplemented("UIApplication.WillTerminateMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct DidReceiveMemoryWarningMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.DidReceiveMemoryWarningMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.DidReceiveMemoryWarningMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> DidReceiveMemoryWarningMessage? { nashiUnimplemented("UIApplication.DidReceiveMemoryWarningMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: DidReceiveMemoryWarningMessage) -> Notification { nashiUnimplemented("UIApplication.DidReceiveMemoryWarningMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct SignificantTimeChangeMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.SignificantTimeChangeMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.SignificantTimeChangeMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> SignificantTimeChangeMessage? { nashiUnimplemented("UIApplication.SignificantTimeChangeMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: SignificantTimeChangeMessage) -> Notification { nashiUnimplemented("UIApplication.SignificantTimeChangeMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct ProtectedDataDidBecomeAvailableMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.ProtectedDataDidBecomeAvailableMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.ProtectedDataDidBecomeAvailableMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> ProtectedDataDidBecomeAvailableMessage? { nashiUnimplemented("UIApplication.ProtectedDataDidBecomeAvailableMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: ProtectedDataDidBecomeAvailableMessage) -> Notification { nashiUnimplemented("UIApplication.ProtectedDataDidBecomeAvailableMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct ProtectedDataWillBecomeUnavailableMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.ProtectedDataWillBecomeUnavailableMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.ProtectedDataWillBecomeUnavailableMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> ProtectedDataWillBecomeUnavailableMessage? { nashiUnimplemented("UIApplication.ProtectedDataWillBecomeUnavailableMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: ProtectedDataWillBecomeUnavailableMessage) -> Notification { nashiUnimplemented("UIApplication.ProtectedDataWillBecomeUnavailableMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct UserDidTakeScreenshotMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.UserDidTakeScreenshotMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.UserDidTakeScreenshotMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> UserDidTakeScreenshotMessage? { nashiUnimplemented("UIApplication.UserDidTakeScreenshotMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: UserDidTakeScreenshotMessage) -> Notification { nashiUnimplemented("UIApplication.UserDidTakeScreenshotMessage.makeNotification(_:)") }
    }
}

@available(iOS 26.0, *)
extension UIApplication {
    public struct BackgroundRefreshStatusDidChangeMessage: NotificationCenter.MainActorMessage {
        public typealias Subject = UIApplication
        public init() { nashiUnimplemented("UIApplication.BackgroundRefreshStatusDidChangeMessage.init()") }
        public static var name: Notification.Name { nashiUnimplemented("UIApplication.BackgroundRefreshStatusDidChangeMessage.name") }
        @MainActor public static func makeMessage(_ notification: Notification) -> BackgroundRefreshStatusDidChangeMessage? { nashiUnimplemented("UIApplication.BackgroundRefreshStatusDidChangeMessage.makeMessage(_:)") }
        @MainActor public static func makeNotification(_ message: BackgroundRefreshStatusDidChangeMessage) -> Notification { nashiUnimplemented("UIApplication.BackgroundRefreshStatusDidChangeMessage.makeNotification(_:)") }
    }
}
