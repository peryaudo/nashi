// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_UIApplication_messages(_ r: Recorder) {
    // Never called: the references are type-checked and no value without a golden is evaluated.
    let _: @MainActor () -> Void = {
        if #available(iOS 26.0, *) {
            func requireMessage<T: NotificationCenter.MainActorMessage>(_ type: T.Type) where T.Subject == UIApplication {}
            func requireMetatype<T: SendableMetatype>(_ type: T.Type) {}
            requireMessage(UIApplication.BackgroundRefreshStatusDidChangeMessage.self)
            requireMetatype(UIApplication.BackgroundRefreshStatusDidChangeMessage.self)
            let _: UIApplication.Type = UIApplication.BackgroundRefreshStatusDidChangeMessage.Subject.self
            let _: () -> UIApplication.BackgroundRefreshStatusDidChangeMessage = { UIApplication.BackgroundRefreshStatusDidChangeMessage() }
            let _: Notification.Name = UIApplication.BackgroundRefreshStatusDidChangeMessage.name
            let _: @MainActor (Notification) -> UIApplication.BackgroundRefreshStatusDidChangeMessage? = { UIApplication.BackgroundRefreshStatusDidChangeMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.BackgroundRefreshStatusDidChangeMessage) -> Notification = { UIApplication.BackgroundRefreshStatusDidChangeMessage.makeNotification($0) }
            requireMessage(UIApplication.DidBecomeActiveMessage.self)
            requireMetatype(UIApplication.DidBecomeActiveMessage.self)
            let _: UIApplication.Type = UIApplication.DidBecomeActiveMessage.Subject.self
            let _: () -> UIApplication.DidBecomeActiveMessage = { UIApplication.DidBecomeActiveMessage() }
            let _: Notification.Name = UIApplication.DidBecomeActiveMessage.name
            let _: @MainActor (Notification) -> UIApplication.DidBecomeActiveMessage? = { UIApplication.DidBecomeActiveMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.DidBecomeActiveMessage) -> Notification = { UIApplication.DidBecomeActiveMessage.makeNotification($0) }
            requireMessage(UIApplication.DidEnterBackgroundMessage.self)
            requireMetatype(UIApplication.DidEnterBackgroundMessage.self)
            let _: UIApplication.Type = UIApplication.DidEnterBackgroundMessage.Subject.self
            let _: () -> UIApplication.DidEnterBackgroundMessage = { UIApplication.DidEnterBackgroundMessage() }
            let _: Notification.Name = UIApplication.DidEnterBackgroundMessage.name
            let _: @MainActor (Notification) -> UIApplication.DidEnterBackgroundMessage? = { UIApplication.DidEnterBackgroundMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.DidEnterBackgroundMessage) -> Notification = { UIApplication.DidEnterBackgroundMessage.makeNotification($0) }
            requireMessage(UIApplication.DidFinishLaunchingMessage.self)
            requireMetatype(UIApplication.DidFinishLaunchingMessage.self)
            let _: UIApplication.Type = UIApplication.DidFinishLaunchingMessage.Subject.self
            let _: () -> UIApplication.DidFinishLaunchingMessage = { UIApplication.DidFinishLaunchingMessage() }
            let _: Notification.Name = UIApplication.DidFinishLaunchingMessage.name
            let _: @MainActor (Notification) -> UIApplication.DidFinishLaunchingMessage? = { UIApplication.DidFinishLaunchingMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.DidFinishLaunchingMessage) -> Notification = { UIApplication.DidFinishLaunchingMessage.makeNotification($0) }
            requireMessage(UIApplication.DidReceiveMemoryWarningMessage.self)
            requireMetatype(UIApplication.DidReceiveMemoryWarningMessage.self)
            let _: UIApplication.Type = UIApplication.DidReceiveMemoryWarningMessage.Subject.self
            let _: () -> UIApplication.DidReceiveMemoryWarningMessage = { UIApplication.DidReceiveMemoryWarningMessage() }
            let _: Notification.Name = UIApplication.DidReceiveMemoryWarningMessage.name
            let _: @MainActor (Notification) -> UIApplication.DidReceiveMemoryWarningMessage? = { UIApplication.DidReceiveMemoryWarningMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.DidReceiveMemoryWarningMessage) -> Notification = { UIApplication.DidReceiveMemoryWarningMessage.makeNotification($0) }
            requireMessage(UIApplication.ProtectedDataDidBecomeAvailableMessage.self)
            requireMetatype(UIApplication.ProtectedDataDidBecomeAvailableMessage.self)
            let _: UIApplication.Type = UIApplication.ProtectedDataDidBecomeAvailableMessage.Subject.self
            let _: () -> UIApplication.ProtectedDataDidBecomeAvailableMessage = { UIApplication.ProtectedDataDidBecomeAvailableMessage() }
            let _: Notification.Name = UIApplication.ProtectedDataDidBecomeAvailableMessage.name
            let _: @MainActor (Notification) -> UIApplication.ProtectedDataDidBecomeAvailableMessage? = { UIApplication.ProtectedDataDidBecomeAvailableMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.ProtectedDataDidBecomeAvailableMessage) -> Notification = { UIApplication.ProtectedDataDidBecomeAvailableMessage.makeNotification($0) }
            requireMessage(UIApplication.ProtectedDataWillBecomeUnavailableMessage.self)
            requireMetatype(UIApplication.ProtectedDataWillBecomeUnavailableMessage.self)
            let _: UIApplication.Type = UIApplication.ProtectedDataWillBecomeUnavailableMessage.Subject.self
            let _: () -> UIApplication.ProtectedDataWillBecomeUnavailableMessage = { UIApplication.ProtectedDataWillBecomeUnavailableMessage() }
            let _: Notification.Name = UIApplication.ProtectedDataWillBecomeUnavailableMessage.name
            let _: @MainActor (Notification) -> UIApplication.ProtectedDataWillBecomeUnavailableMessage? = { UIApplication.ProtectedDataWillBecomeUnavailableMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.ProtectedDataWillBecomeUnavailableMessage) -> Notification = { UIApplication.ProtectedDataWillBecomeUnavailableMessage.makeNotification($0) }
            requireMessage(UIApplication.SignificantTimeChangeMessage.self)
            requireMetatype(UIApplication.SignificantTimeChangeMessage.self)
            let _: UIApplication.Type = UIApplication.SignificantTimeChangeMessage.Subject.self
            let _: () -> UIApplication.SignificantTimeChangeMessage = { UIApplication.SignificantTimeChangeMessage() }
            let _: Notification.Name = UIApplication.SignificantTimeChangeMessage.name
            let _: @MainActor (Notification) -> UIApplication.SignificantTimeChangeMessage? = { UIApplication.SignificantTimeChangeMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.SignificantTimeChangeMessage) -> Notification = { UIApplication.SignificantTimeChangeMessage.makeNotification($0) }
            requireMessage(UIApplication.UserDidTakeScreenshotMessage.self)
            requireMetatype(UIApplication.UserDidTakeScreenshotMessage.self)
            let _: UIApplication.Type = UIApplication.UserDidTakeScreenshotMessage.Subject.self
            let _: () -> UIApplication.UserDidTakeScreenshotMessage = { UIApplication.UserDidTakeScreenshotMessage() }
            let _: Notification.Name = UIApplication.UserDidTakeScreenshotMessage.name
            let _: @MainActor (Notification) -> UIApplication.UserDidTakeScreenshotMessage? = { UIApplication.UserDidTakeScreenshotMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.UserDidTakeScreenshotMessage) -> Notification = { UIApplication.UserDidTakeScreenshotMessage.makeNotification($0) }
            requireMessage(UIApplication.WillEnterForegroundMessage.self)
            requireMetatype(UIApplication.WillEnterForegroundMessage.self)
            let _: UIApplication.Type = UIApplication.WillEnterForegroundMessage.Subject.self
            let _: () -> UIApplication.WillEnterForegroundMessage = { UIApplication.WillEnterForegroundMessage() }
            let _: Notification.Name = UIApplication.WillEnterForegroundMessage.name
            let _: @MainActor (Notification) -> UIApplication.WillEnterForegroundMessage? = { UIApplication.WillEnterForegroundMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.WillEnterForegroundMessage) -> Notification = { UIApplication.WillEnterForegroundMessage.makeNotification($0) }
            requireMessage(UIApplication.WillResignActiveMessage.self)
            requireMetatype(UIApplication.WillResignActiveMessage.self)
            let _: UIApplication.Type = UIApplication.WillResignActiveMessage.Subject.self
            let _: () -> UIApplication.WillResignActiveMessage = { UIApplication.WillResignActiveMessage() }
            let _: Notification.Name = UIApplication.WillResignActiveMessage.name
            let _: @MainActor (Notification) -> UIApplication.WillResignActiveMessage? = { UIApplication.WillResignActiveMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.WillResignActiveMessage) -> Notification = { UIApplication.WillResignActiveMessage.makeNotification($0) }
            requireMessage(UIApplication.WillTerminateMessage.self)
            requireMetatype(UIApplication.WillTerminateMessage.self)
            let _: UIApplication.Type = UIApplication.WillTerminateMessage.Subject.self
            let _: () -> UIApplication.WillTerminateMessage = { UIApplication.WillTerminateMessage() }
            let _: Notification.Name = UIApplication.WillTerminateMessage.name
            let _: @MainActor (Notification) -> UIApplication.WillTerminateMessage? = { UIApplication.WillTerminateMessage.makeMessage($0) }
            let _: @MainActor (UIApplication.WillTerminateMessage) -> Notification = { UIApplication.WillTerminateMessage.makeNotification($0) }
        }
    }
    r.record("compiled", true)
}
